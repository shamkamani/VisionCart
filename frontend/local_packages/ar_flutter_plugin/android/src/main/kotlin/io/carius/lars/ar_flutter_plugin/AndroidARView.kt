package io.carius.lars.ar_flutter_plugin

import android.app.Activity
import android.app.Application
import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.util.Log
import android.view.MotionEvent
import android.view.PixelCopy
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.Toast
import com.google.ar.core.*
import com.google.ar.core.exceptions.*
import com.google.ar.sceneform.*
import com.google.ar.sceneform.math.Vector3
import com.google.ar.sceneform.ux.*
import io.carius.lars.ar_flutter_plugin.Serialization.deserializeMatrix4
import io.carius.lars.ar_flutter_plugin.Serialization.serializeAnchor
import io.carius.lars.ar_flutter_plugin.Serialization.serializeHitResult
import io.carius.lars.ar_flutter_plugin.Serialization.serializePose
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.loader.FlutterLoader
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.nio.FloatBuffer
import java.util.concurrent.CompletableFuture

import android.R
import com.google.ar.sceneform.rendering.*
import android.view.ViewGroup
import com.google.ar.core.TrackingState

internal class AndroidARView(
    val activity: Activity,
    context: Context,
    messenger: BinaryMessenger,
    id: Int,
    creationParams: Map<String?, Any?>?
) : PlatformView {

    private val TAG: String = AndroidARView::class.java.name
    private var mUserRequestedInstall = true
    lateinit var activityLifecycleCallbacks: Application.ActivityLifecycleCallbacks
    private val viewContext: Context

    private val sessionManagerChannel: MethodChannel = MethodChannel(messenger, "arsession_$id")
    private val objectManagerChannel: MethodChannel = MethodChannel(messenger, "arobjects_$id")
    private val anchorManagerChannel: MethodChannel = MethodChannel(messenger, "aranchors_$id")

    private lateinit var arSceneView: ArSceneView
    private lateinit var transformationSystem: TransformationSystem
    private var showFeaturePoints = false
    private var showAnimatedGuide = false
    private lateinit var animatedGuide: FrameLayout
    private var pointCloudNode = Node()
    private var worldOriginNode = Node()

    private var enableRotation = false
    private var enablePans = false
    private var keepNodeSelected = true
    private var footprintSelectionVisualizer = FootprintSelectionVisualizer()
    private var modelBuilder = ArModelBuilder()
    private lateinit var cloudAnchorHandler: CloudAnchorHandler

    private lateinit var sceneUpdateListener: com.google.ar.sceneform.Scene.OnUpdateListener
    private lateinit var onNodeTapListener: com.google.ar.sceneform.Scene.OnPeekTouchListener

    private val onSessionMethodCall = object : MethodChannel.MethodCallHandler {
        override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
            Log.d(TAG, "AndroidARView onsessionmethodcall reveived a call!")
            when (call.method) {
                "init" -> initializeARView(call, result)
                "getAnchorPose" -> {
                    val anchorNode = arSceneView.scene.findByName(call.argument("anchorId")) as AnchorNode?
                    if (anchorNode != null) {
                        result.success(serializePose(anchorNode.anchor!!.pose))
                    } else {
                        result.error("Error", "could not get anchor pose", null)
                    }
                }
                "getCameraPose" -> {
                    val cameraPose = arSceneView.arFrame?.camera?.displayOrientedPose
                    if (cameraPose != null) {
                        result.success(serializePose(cameraPose))
                    } else {
                        result.error("Error", "could not get camera pose", null)
                    }
                }
                "snapshot" -> {
                    val bitmap = Bitmap.createBitmap(arSceneView.width, arSceneView.height, Bitmap.Config.ARGB_8888)
                    val handlerThread = HandlerThread("PixelCopier")
                    handlerThread.start()
                    PixelCopy.request(arSceneView, bitmap, { copyResult: Int ->
                        if (copyResult == PixelCopy.SUCCESS) {
                            try {
                                val mainHandler = Handler(context.mainLooper)
                                mainHandler.post {
                                    val stream = ByteArrayOutputStream()
                                    bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
                                    result.success(stream.toByteArray())
                                }
                            } catch (e: IOException) {
                                result.error("e", e.message, e.stackTrace)
                            }
                        } else {
                            result.error("e", "failed to take screenshot", null)
                        }
                        handlerThread.quitSafely()
                    }, Handler(handlerThread.looper))
                }
                "dispose" -> dispose()
                else -> {}
            }
        }
    }

    private val onObjectMethodCall = object : MethodChannel.MethodCallHandler {
        override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
            Log.d(TAG, "AndroidARView onobjectmethodcall reveived a call!")
            when (call.method) {
                "init" -> {}
                "addNode" -> {
                    val dict_node: HashMap<String, Any>? = call.arguments as? HashMap<String, Any>
                    dict_node?.let {
                        addNode(it).thenAccept { status: Boolean ->
                            result.success(status)
                        }.exceptionally { throwable ->
                            result.error("e", throwable.message, throwable.stackTrace)
                            null
                        }
                    }
                }
                "addNodeToPlaneAnchor" -> {
                    val dict_node: HashMap<String, Any>? = call.argument("node")
                    val dict_anchor: HashMap<String, Any>? = call.argument("anchor")
                    if (dict_node != null && dict_anchor != null) {
                        addNode(dict_node, dict_anchor).thenAccept { status: Boolean ->
                            result.success(status)
                        }.exceptionally { throwable ->
                            result.error("e", throwable.message, throwable.stackTrace)
                            null
                        }
                    } else {
                        result.success(false)
                    }
                }
                "removeNode" -> {
                    val nodeName: String? = call.argument("name")
                    nodeName?.let {
                        if (transformationSystem.selectedNode?.name == nodeName) {
                            transformationSystem.selectNode(null)
                            keepNodeSelected = true
                        }
                        val node = arSceneView.scene.findByName(nodeName)
                        node?.let {
                            arSceneView.scene.removeChild(node)
                            result.success(null)
                        }
                    }
                }
                "transformationChanged" -> {
                    val nodeName: String? = call.argument("name")
                    val newTransformation: ArrayList<Double>? = call.argument("transformation")
                    nodeName?.let { name ->
                        newTransformation?.let { transform ->
                            transformNode(name, transform)
                            result.success(null)
                        }
                    }
                }
                else -> {}
            }
        }
    }

    private val onAnchorMethodCall = object : MethodChannel.MethodCallHandler {
        override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
            when (call.method) {
                "addAnchor" -> {
                    val anchorType: Int? = call.argument("type")
                    if (anchorType != null) {
                        when (anchorType) {
                            0 -> {
                                val transform: ArrayList<Double>? = call.argument("transformation")
                                val name: String? = call.argument("name")
                                if (name != null && transform != null) {
                                    result.success(addPlaneAnchor(transform, name))
                                } else {
                                    result.success(false)
                                }
                            }
                            else -> result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "removeAnchor" -> {
                    val anchorName: String? = call.argument("name")
                    anchorName?.let { name -> removeAnchor(name) }
                }
                "initGoogleCloudAnchorMode" -> {
                    if (arSceneView.session != null) {
                        val config = Config(arSceneView.session)
                        config.cloudAnchorMode = Config.CloudAnchorMode.ENABLED
                        config.updateMode = Config.UpdateMode.LATEST_CAMERA_IMAGE
                        config.focusMode = Config.FocusMode.AUTO
                        arSceneView.session?.configure(config)
                        cloudAnchorHandler = CloudAnchorHandler(arSceneView.session!!)
                    } else {
                        sessionManagerChannel.invokeMethod("onError", listOf("Error initializing cloud anchor mode: Session is null"))
                    }
                }
                "uploadAnchor" -> {
                    val anchorName: String? = call.argument("name")
                    val ttl: Int? = call.argument("ttl")
                    anchorName?.let {
                        val anchorNode = arSceneView.scene.findByName(anchorName) as AnchorNode?
                        if (ttl != null) {
                            cloudAnchorHandler.hostCloudAnchorWithTtl(anchorName, anchorNode!!.anchor, cloudAnchorUploadedListener(), ttl)
                        } else {
                            cloudAnchorHandler.hostCloudAnchor(anchorName, anchorNode!!.anchor, cloudAnchorUploadedListener())
                        }
                        result.success(true)
                    }
                }
                "downloadAnchor" -> {
                    val anchorId: String? = call.argument("cloudanchorid")
                    anchorId?.let {
                        cloudAnchorHandler.resolveCloudAnchor(anchorId, cloudAnchorDownloadedListener())
                    }
                }
                else -> {}
            }
        }
    }

    override fun getView(): View = arSceneView

    override fun dispose() {
        Log.d(TAG, "dispose called")
        try {
            onPause()
            onDestroy()
            ArSceneView.destroyAllResources()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    init {
        Log.d(TAG, "Initializing AndroidARView")
        viewContext = context
        arSceneView = ArSceneView(context)
        setupLifeCycle(context)

        sessionManagerChannel.setMethodCallHandler(onSessionMethodCall)
        objectManagerChannel.setMethodCallHandler(onObjectMethodCall)
        anchorManagerChannel.setMethodCallHandler(onAnchorMethodCall)

        MaterialFactory.makeTransparentWithColor(context, Color(255f, 255f, 255f, 0.3f))
            .thenAccept { mat ->
                footprintSelectionVisualizer.footprintRenderable =
                    ShapeFactory.makeCylinder(0.7f, 0.05f, Vector3(0f, 0f, 0f), mat)
            }

        transformationSystem = TransformationSystem(
            activity.resources.displayMetrics,
            footprintSelectionVisualizer
        )

        onResume()
    }

    private fun setupLifeCycle(context: Context) {
        activityLifecycleCallbacks = object : Application.ActivityLifecycleCallbacks {
            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityResumed(activity: Activity) { onResume() }
            override fun onActivityPaused(activity: Activity) { onPause() }
            override fun onActivityStopped(activity: Activity) { onPause() }
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        }
        activity.application.registerActivityLifecycleCallbacks(this.activityLifecycleCallbacks)
    }

    fun onResume() {
        if (arSceneView.session == null) {
            Log.d(TAG, "ARSceneView session is null. Trying to initialize")
            try {
                // ✅ FIX: use var not val — session needs to be reassigned
                var session: Session?
                if (ArCoreApk.getInstance().requestInstall(activity, mUserRequestedInstall) ==
                    ArCoreApk.InstallStatus.INSTALL_REQUESTED) {
                    session = null
                } else {
                    session = Session(activity)
                }

                if (session == null) {
                    mUserRequestedInstall = false
                    return
                } else {
                    val config = Config(session)
                    config.updateMode = Config.UpdateMode.LATEST_CAMERA_IMAGE
                    config.focusMode = Config.FocusMode.AUTO
                    session.configure(config)
                    arSceneView.session = session
                }
            } catch (ex: UnavailableUserDeclinedInstallationException) {
                Toast.makeText(activity, "TODO: handle exception " + ex.localizedMessage, Toast.LENGTH_LONG).show()
                return
            } catch (ex: UnavailableArcoreNotInstalledException) {
                Toast.makeText(activity, "Please install ARCore", Toast.LENGTH_LONG).show()
                return
            } catch (ex: UnavailableApkTooOldException) {
                Toast.makeText(activity, "Please update ARCore", Toast.LENGTH_LONG).show()
                return
            } catch (ex: UnavailableSdkTooOldException) {
                Toast.makeText(activity, "Please update this app", Toast.LENGTH_LONG).show()
                return
            } catch (ex: UnavailableDeviceNotCompatibleException) {
                Toast.makeText(activity, "This device does not support AR", Toast.LENGTH_LONG).show()
                return
            } catch (e: Exception) {
                Toast.makeText(activity, "Failed to create AR session", Toast.LENGTH_LONG).show()
                return
            }
        }

        try {
            arSceneView.resume()
        } catch (ex: CameraNotAvailableException) {
            Log.d(TAG, "Unable to get camera $ex")
            activity.finish()
        } catch (e: Exception) {
            return
        }
    }

    fun onPause() {
        if (showAnimatedGuide) {
            val view = activity.findViewById(R.id.content) as ViewGroup
            view.removeView(animatedGuide)
            showAnimatedGuide = false
        }
        arSceneView.pause()
    }

    fun onDestroy() {
        try {
            arSceneView.session?.close()
            arSceneView.destroy()
            arSceneView.scene?.removeOnUpdateListener(sceneUpdateListener)
            arSceneView.scene?.removeOnPeekTouchListener(onNodeTapListener)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    private fun initializeARView(call: MethodCall, result: MethodChannel.Result) {
        val argShowFeaturePoints: Boolean? = call.argument("showFeaturePoints")
        val argPlaneDetectionConfig: Int? = call.argument("planeDetectionConfig")
        val argShowPlanes: Boolean? = call.argument("showPlanes")
        val argCustomPlaneTexturePath: String? = call.argument("customPlaneTexturePath")
        val argShowWorldOrigin: Boolean? = call.argument("showWorldOrigin")
        val argHandleTaps: Boolean? = call.argument("handleTaps")
        val argHandleRotation: Boolean? = call.argument("handleRotation")
        val argHandlePans: Boolean? = call.argument("handlePans")
        val argShowAnimatedGuide: Boolean? = call.argument("showAnimatedGuide")

        sceneUpdateListener = com.google.ar.sceneform.Scene.OnUpdateListener { frameTime: FrameTime ->
            onFrame(frameTime)
        }
        onNodeTapListener = com.google.ar.sceneform.Scene.OnPeekTouchListener { hitTestResult, motionEvent ->
            if (hitTestResult.node != null && motionEvent?.action == MotionEvent.ACTION_DOWN) {
                objectManagerChannel.invokeMethod("onNodeTap", listOf(hitTestResult.node?.name))
            }
            transformationSystem.onTouch(hitTestResult, motionEvent)
        }

        arSceneView.scene?.addOnUpdateListener(sceneUpdateListener)
        arSceneView.scene?.addOnPeekTouchListener(onNodeTapListener)

        if (argShowAnimatedGuide == true) {
            showAnimatedGuide = true
            val view = activity.findViewById(R.id.content) as ViewGroup
            animatedGuide = FrameLayout(activity).apply {
                layoutParams = ViewGroup.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.MATCH_PARENT
                )
                setBackgroundColor(android.graphics.Color.argb(30, 255, 255, 255))
            }
            view.addView(animatedGuide)
        }

        if (argShowFeaturePoints == true) {
            arSceneView.scene.addChild(pointCloudNode)
            showFeaturePoints = true
        } else {
            showFeaturePoints = false
            while ((pointCloudNode.children?.size ?: 0) > 0) {
                pointCloudNode.children?.first()?.setParent(null)
            }
            pointCloudNode.setParent(null)
        }

        val config = arSceneView.session?.config
        if (config == null) {
            sessionManagerChannel.invokeMethod("onError", listOf("session is null"))
        }
        when (argPlaneDetectionConfig) {
            1 -> config?.planeFindingMode = Config.PlaneFindingMode.HORIZONTAL
            2 -> config?.planeFindingMode = Config.PlaneFindingMode.VERTICAL
            3 -> config?.planeFindingMode = Config.PlaneFindingMode.HORIZONTAL_AND_VERTICAL
            else -> config?.planeFindingMode = Config.PlaneFindingMode.DISABLED
        }
        arSceneView.session?.configure(config)

        arSceneView.planeRenderer.isVisible = argShowPlanes == true

        argCustomPlaneTexturePath?.let {
            val loader: FlutterLoader = FlutterInjector.instance().flutterLoader()
            val key: String = loader.getLookupKeyForAsset(it)
            val sampler = Texture.Sampler.builder()
                .setMinFilter(Texture.Sampler.MinFilter.LINEAR)
                .setWrapMode(Texture.Sampler.WrapMode.REPEAT)
                .build()
            Texture.builder()
                .setSource(viewContext, Uri.parse(key))
                .setSampler(sampler)
                .build()
                .thenAccept { texture: Texture? ->
                    arSceneView.planeRenderer.material.thenAccept { material: Material ->
                        material.setTexture(PlaneRenderer.MATERIAL_TEXTURE, texture)
                        material.setFloat(PlaneRenderer.MATERIAL_SPOTLIGHT_RADIUS, 10f)
                    }
                }
            arSceneView.scene.addOnUpdateListener { _: FrameTime? ->
                arSceneView.planeRenderer.material.thenAccept { material: Material ->
                    material.setFloat(PlaneRenderer.MATERIAL_SPOTLIGHT_RADIUS, 10f)
                }
            }
        }

        if (argShowWorldOrigin == true) {
            worldOriginNode = modelBuilder.makeWorldOriginNode(viewContext)
            arSceneView.scene.addChild(worldOriginNode)
        } else {
            worldOriginNode.setParent(null)
        }

        if (argHandleTaps == true) {
            arSceneView.scene.setOnTouchListener { hitTestResult: HitTestResult, motionEvent: MotionEvent? ->
                onTap(hitTestResult, motionEvent)
            }
        }

        enableRotation = argHandleRotation == true
        enablePans = argHandlePans == true

        result.success(null)
    }

    private fun onFrame(frameTime: FrameTime) {
        if (showAnimatedGuide && arSceneView.arFrame != null) {
            for (plane in arSceneView.arFrame!!.getUpdatedTrackables(Plane::class.java)) {
                if (plane.trackingState === TrackingState.TRACKING) {
                    val view = activity.findViewById(R.id.content) as ViewGroup
                    view.removeView(animatedGuide)
                    showAnimatedGuide = false
                    break
                }
            }
        }

        if (showFeaturePoints) {
            while ((pointCloudNode.children?.size ?: 0) > 0) {
                pointCloudNode.children?.first()?.setParent(null)
            }
            val pointCloud = arSceneView.arFrame?.acquirePointCloud()
            val points = pointCloud?.getPoints() ?: FloatBuffer.allocate(0)
            if (points.limit() / 4 >= 1) {
                for (index in 0 until points.limit() / 4) {
                    val featurePoint = modelBuilder.makeFeaturePointNode(
                        viewContext,
                        points.get(4 * index),
                        points.get(4 * index + 1),
                        points.get(4 * index + 2)
                    )
                    featurePoint.setParent(pointCloudNode)
                }
            }
            pointCloud?.release()
        }

        val updatedAnchors = arSceneView.arFrame!!.updatedAnchors
        if (this::cloudAnchorHandler.isInitialized) {
            cloudAnchorHandler.onUpdate(updatedAnchors)
        }

        if (keepNodeSelected && transformationSystem.selectedNode != null && transformationSystem.selectedNode!!.isTransforming) {
            keepNodeSelected = false
        }
        if (!keepNodeSelected && transformationSystem.selectedNode != null && !transformationSystem.selectedNode!!.isTransforming) {
            transformationSystem.selectNode(null)
            keepNodeSelected = true
        }
        if (!enablePans && !enableRotation) {
            transformationSystem.selectNode(null)
        }
    }

    private fun addNode(dict_node: HashMap<String, Any>, dict_anchor: HashMap<String, Any>? = null): CompletableFuture<Boolean> {
        val completableFutureSuccess: CompletableFuture<Boolean> = CompletableFuture()

        try {
            when (dict_node["type"] as Int) {
                0 -> {
                    val loader: FlutterLoader = FlutterInjector.instance().flutterLoader()
                    val key: String = loader.getLookupKeyForAsset(dict_node["uri"] as String)
                    modelBuilder.makeNodeFromGltf(viewContext, transformationSystem, objectManagerChannel, enablePans, enableRotation, dict_node["name"] as String, key, dict_node["transformation"] as ArrayList<Double>)
                        .thenAccept { node ->
                            attachNodeToAnchorOrScene(node, dict_anchor, completableFutureSuccess)
                        }
                        .exceptionally { throwable ->
                            Handler(viewContext.mainLooper).post {
                                sessionManagerChannel.invokeMethod("onError", listOf("Unable to load renderable ${dict_node["uri"]}"))
                            }
                            completableFutureSuccess.completeExceptionally(throwable)
                            null
                        }
                }
                1 -> {
                    modelBuilder.makeNodeFromGlb(viewContext, transformationSystem, objectManagerChannel, enablePans, enableRotation, dict_node["name"] as String, dict_node["uri"] as String, dict_node["transformation"] as ArrayList<Double>)
                        .thenAccept { node ->
                            attachNodeToAnchorOrScene(node, dict_anchor, completableFutureSuccess)
                        }
                        .exceptionally { throwable ->
                            Handler(viewContext.mainLooper).post {
                                sessionManagerChannel.invokeMethod("onError", listOf("Unable to load renderable ${dict_node["uri"]}"))
                            }
                            completableFutureSuccess.completeExceptionally(throwable)
                            null
                        }
                }
                2 -> {
                    val assetPath = viewContext.applicationInfo.dataDir + "/app_flutter/" + dict_node["uri"] as String
                    modelBuilder.makeNodeFromGlb(viewContext, transformationSystem, objectManagerChannel, enablePans, enableRotation, dict_node["name"] as String, assetPath, dict_node["transformation"] as ArrayList<Double>)
                        .thenAccept { node ->
                            attachNodeToAnchorOrScene(node, dict_anchor, completableFutureSuccess)
                        }
                        .exceptionally { throwable ->
                            Handler(viewContext.mainLooper).post {
                                sessionManagerChannel.invokeMethod("onError", listOf("Unable to load renderable ${dict_node["uri"]}"))
                            }
                            completableFutureSuccess.completeExceptionally(throwable)
                            null
                        }
                }
                3 -> {
                    val assetPath = viewContext.applicationInfo.dataDir + "/app_flutter/" + dict_node["uri"] as String
                    modelBuilder.makeNodeFromGltf(viewContext, transformationSystem, objectManagerChannel, enablePans, enableRotation, dict_node["name"] as String, assetPath, dict_node["transformation"] as ArrayList<Double>)
                        .thenAccept { node ->
                            attachNodeToAnchorOrScene(node, dict_anchor, completableFutureSuccess)
                        }
                        .exceptionally { throwable ->
                            Handler(viewContext.mainLooper).post {
                                sessionManagerChannel.invokeMethod("onError", listOf("Unable to load renderable ${dict_node["uri"]}"))
                            }
                            completableFutureSuccess.completeExceptionally(throwable)
                            null
                        }
                }
                else -> completableFutureSuccess.complete(false)
            }
        } catch (e: Exception) {
            completableFutureSuccess.completeExceptionally(e)
        }

        return completableFutureSuccess
    }

    private fun attachNodeToAnchorOrScene(
        node: CustomTransformableNode,
        dict_anchor: HashMap<String, Any>?,
        future: CompletableFuture<Boolean>
    ) {
        val anchorName = dict_anchor?.get("name") as? String
        val anchorType = dict_anchor?.get("type") as? Int
        if (anchorName != null && anchorType != null) {
            val anchorNode = arSceneView.scene.findByName(anchorName) as AnchorNode?
            if (anchorNode != null) {
                anchorNode.addChild(node)
                future.complete(true)
            } else {
                future.complete(false)
            }
        } else {
            arSceneView.scene.addChild(node)
            future.complete(true)
        }
    }

    private fun transformNode(name: String, transform: ArrayList<Double>) {
        val node = arSceneView.scene.findByName(name)
        node?.let {
            val transformTriple = deserializeMatrix4(transform)
            it.localScale = transformTriple.first
            it.localPosition = transformTriple.second
            it.localRotation = transformTriple.third
        }
    }

    private fun onTap(hitTestResult: HitTestResult, motionEvent: MotionEvent?): Boolean {
        val frame = arSceneView.arFrame
        if (hitTestResult.node != null && motionEvent?.action == MotionEvent.ACTION_DOWN) {
            objectManagerChannel.invokeMethod("onNodeTap", listOf(hitTestResult.node?.name))
            return true
        }
        if (motionEvent != null && motionEvent.action == MotionEvent.ACTION_DOWN) {
            if (transformationSystem.selectedNode == null || (!enablePans && !enableRotation)) {
                val allHitResults = frame?.hitTest(motionEvent) ?: listOf()
                val planeAndPointHitResults = allHitResults.filter { (it.trackable is Plane) || (it.trackable is Point) }
                val serializedResults: ArrayList<HashMap<String, Any>> = ArrayList(planeAndPointHitResults.map { serializeHitResult(it) })
                sessionManagerChannel.invokeMethod("onPlaneOrPointTap", serializedResults)
                return true
            } else {
                return false
            }
        }
        return false
    }

    private fun addPlaneAnchor(transform: ArrayList<Double>, name: String): Boolean {
        return try {
            val position = floatArrayOf(
                deserializeMatrix4(transform).second.x,
                deserializeMatrix4(transform).second.y,
                deserializeMatrix4(transform).second.z
            )
            val rotation = floatArrayOf(
                deserializeMatrix4(transform).third.x,
                deserializeMatrix4(transform).third.y,
                deserializeMatrix4(transform).third.z,
                deserializeMatrix4(transform).third.w
            )
            val anchor = arSceneView.session!!.createAnchor(Pose(position, rotation))
            val anchorNode = AnchorNode(anchor)
            anchorNode.name = name
            anchorNode.setParent(arSceneView.scene)
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun removeAnchor(name: String) {
        val anchorNode = arSceneView.scene.findByName(name) as AnchorNode?
        anchorNode?.let {
            anchorNode.anchor?.detach()
            for (node in anchorNode.children) {
                if (transformationSystem.selectedNode?.name == node.name) {
                    transformationSystem.selectNode(null)
                    keepNodeSelected = true
                }
                node.setParent(null)
            }
            anchorNode.setParent(null)
        }
    }

    private inner class cloudAnchorUploadedListener : CloudAnchorHandler.CloudAnchorListener {
        override fun onCloudTaskComplete(anchorName: String?, anchor: Anchor?) {
            val cloudState = anchor!!.cloudAnchorState
            if (cloudState.isError) {
                sessionManagerChannel.invokeMethod("onError", listOf("Error uploading anchor, state $cloudState"))
                return
            }
            val anchorNode = arSceneView.scene.findByName(anchorName) as AnchorNode?
            val oldAnchor = anchorNode?.anchor
            anchorNode?.anchor = anchor
            oldAnchor?.detach()
            val args = HashMap<String, String?>()
            args["name"] = anchorName
            args["cloudanchorid"] = anchor.cloudAnchorId
            anchorManagerChannel.invokeMethod("onCloudAnchorUploaded", args)
        }
    }

    private inner class cloudAnchorDownloadedListener : CloudAnchorHandler.CloudAnchorListener {
        override fun onCloudTaskComplete(anchorName: String?, anchor: Anchor?) {
            val cloudState = anchor!!.cloudAnchorState
            if (cloudState.isError) {
                sessionManagerChannel.invokeMethod("onError", listOf("Error downloading anchor, state $cloudState"))
                return
            }
            val newAnchorNode = AnchorNode(anchor)
            anchorManagerChannel.invokeMethod(
                "onAnchorDownloadSuccess",
                serializeAnchor(newAnchorNode, anchor),
                object : MethodChannel.Result {
                    override fun success(result: Any?) {
                        newAnchorNode.name = result.toString()
                        newAnchorNode.setParent(arSceneView.scene)
                    }
                    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                        sessionManagerChannel.invokeMethod("onError", listOf("Error registering downloaded anchor: $errorMessage"))
                    }
                    override fun notImplemented() {
                        sessionManagerChannel.invokeMethod("onError", listOf("Error registering downloaded anchor"))
                    }
                }
            )
        }
    }
}
