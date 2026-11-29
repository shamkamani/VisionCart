import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings:initSettings);
  }

  static Future<void> showOrderNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'orders_channel',
      'Order Updates',
      channelDescription: 'Notifications for order status updates',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _plugin.show(
  id: 0,
  title: title,
  body: body,
  notificationDetails: details,
);
  }

  static Future<void> showCartNotification(String body) async {
    const androidDetails = AndroidNotificationDetails(
      'cart_channel',
      'Cart Notifications',
      importance: Importance.defaultImportance,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
  id: 1,
  title: 'Cart Updated',
  body: body,
  notificationDetails: details,
);
  }
}