import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/category_model.dart';
import '../../categories/providers/admin_categories_provider.dart';
import '../providers/admin_products_provider.dart';

class AdminProductFormScreen extends ConsumerStatefulWidget {
  final int? productId;
  const AdminProductFormScreen({super.key, this.productId});

  @override
  ConsumerState<AdminProductFormScreen> createState() =>
      _AdminProductFormScreenState();
}

class _AdminProductFormScreenState
    extends ConsumerState<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title, _desc, _price, _stock, _discount;
  bool _isActive = true;
  bool _saving   = false;
  CategoryModel? _selectedCategory;

  // ── Image state ──────────────────────────────────────────────────
  Uint8List? _imageBytes;
  String?    _imageFileName;
  Uint8List? _existingImageBytes;

  // ── Model state ──────────────────────────────────────────────────
  Uint8List? _modelBytes;
  String?    _modelFileName;
  String?    _existingModelPath;

  bool get isEdit => widget.productId != null;

  @override
  void initState() {
    super.initState();
    _title    = TextEditingController();
    _desc     = TextEditingController();
    _price    = TextEditingController();
    _stock    = TextEditingController();
    _discount = TextEditingController();
    if (isEdit) _prefill();
  }

  void _prefill() {
    final products = ref.read(adminProductsProvider).asData?.value ?? [];
    if (products.isEmpty) return;
    final p = products.firstWhere(
      (p) => p.id == widget.productId,
      orElse: () => products.first,
    );
    _title.text    = p.title;
    _desc.text     = p.description;
    _price.text    = p.price.toString();
    _stock.text    = p.stock.toString();
    _discount.text = p.discount.toString();
    _isActive      = p.isActive;
    _existingImageBytes = p.imageBytes;
    _existingModelPath  = p.modelPath;
    if (p.category != null) _selectedCategory = p.category;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    _stock.dispose();
    _discount.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes    = bytes;
      _imageFileName = picked.name;
    });
  }

  Future<void> _pickModel() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['glb', 'gltf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    setState(() {
      _modelBytes    = file.bytes;
      _modelFileName = file.name;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    setState(() => _saving = true);

    final data = <String, dynamic>{
      'title':       _title.text.trim(),
      'description': _desc.text.trim(),
      'price':       double.tryParse(_price.text) ?? 0.0,
      'stock':       int.tryParse(_stock.text) ?? 0,
      'discount':    int.tryParse(_discount.text) ?? 0,
      'isActive':    _isActive,
      'categoryId':  _selectedCategory!.id,
      if (_imageBytes != null) 'imageBytes':    _imageBytes,
      if (_imageBytes != null) 'imageFileName': _imageFileName,
      if (_modelBytes != null) 'modelBytes':    _modelBytes,
      if (_modelBytes != null) 'modelFileName': _modelFileName,
    };

    try {
      if (isEdit) {
        await ref
            .read(adminProductsProvider.notifier)
            .updateProduct(widget.productId!, data);
      } else {
        await ref
            .read(adminProductsProvider.notifier)
            .createProduct(data);
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(adminCategoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add Product',
            style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Image picker ─────────────────────────────────────────
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _pickImage,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _imageBytes != null
                          ? AppColors.border
                          : AppColors.border,
                      width: _imageBytes != null ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 12,
                          offset: const Offset(0, 4))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _buildImagePreview(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── 3D Model picker ──────────────────────────────────────
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _pickModel,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _modelBytes != null
                          ? AppColors.secondary
                          : AppColors.border,
                      width: _modelBytes != null ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8)
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _modelBytes != null
                              ? AppColors.secondary.withValues(alpha: 0.15)
                              : AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.view_in_ar_rounded,
                          color: _modelBytes != null
                              ? AppColors.secondary
                              : AppColors.textHint,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '3D Model (AR)',
                              style: AppTextStyles.labelLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _modelBytes != null
                                  ? _modelFileName ?? 'Model selected'
                                  : _existingModelPath != null
                                      ? 'Current: $_existingModelPath'
                                      : 'Tap to upload .glb or .gltf file',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: _modelBytes != null
                                    ? AppColors.secondary
                                    : AppColors.textHint,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (_modelBytes != null)
                        Icon(Icons.check_circle,
                            color: AppColors.secondary, size: 20),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Product info card ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 12,
                      offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('Product Info'),
                  const SizedBox(height: 12),
                  _field(_title, 'Title', required: true),
                  _field(_desc, 'Description', maxLines: 4, required: true),

                  _sectionLabel('Category'),
                  const SizedBox(height: 12),
                  categoriesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: LinearProgressIndicator(),
                    ),
                    error: (e, _) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text('Failed to load categories',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.error)),
                    ),
                    data: (categories) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: DropdownButtonFormField<CategoryModel>(
                        value: _selectedCategory,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Select Category',
                          labelStyle: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.textSecondary),
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: AppColors.border)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppColors.border, width: 1.5),
                          ),
                        ),
                        items: categories
                            .map((cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat.name,
                                      style: AppTextStyles.bodyMedium),
                                ))
                            .toList(),
                        onChanged: (cat) =>
                            setState(() => _selectedCategory = cat),
                        validator: (_) => _selectedCategory == null
                            ? 'Please select a category'
                            : null,
                      ),
                    ),
                  ),

                  _sectionLabel('Pricing & Stock'),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: _field(_price, 'Price',
                          keyboardType: TextInputType.number,
                          required: true),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(_stock, 'Stock',
                          keyboardType: TextInputType.number,
                          required: true),
                    ),
                  ]),
                  _field(_discount, 'Discount %',
                      keyboardType: TextInputType.number),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Visibility toggle ────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(color: AppColors.shadow, blurRadius: 8)
                ],
              ),
              child: SwitchListTile(
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
                title: Text('Visible to customers',
                    style: AppTextStyles.labelLarge),
                subtitle: Text(
                  _isActive ? 'Product is live' : 'Product is hidden',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: _isActive
                          ? AppColors.success
                          : AppColors.textHint),
                ),
                activeColor: AppColors.secondary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),

            const SizedBox(height: 24),

            // ── Save button ──────────────────────────────────────────
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: _saving ? null : _save,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: _saving ? null : AppColors.primaryGradient,
                    color: _saving ? AppColors.border : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: _saving
                        ? []
                        : [
                            BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 12,
                                offset: const Offset(0, 4))
                          ],
                  ),
                  child: Center(
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary))
                        : Text(
                            isEdit ? 'Save Changes' : 'Create Product',
                            style: AppTextStyles.button),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_imageBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(_imageBytes!, fit: BoxFit.cover),
          Positioned(
            bottom: 8, right: 8,
            child: _imageChip(Icons.check_circle, 'Image selected'),
          ),
        ],
      );
    }
    if (_existingImageBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(_existingImageBytes!, fit: BoxFit.cover),
          Positioned(
            bottom: 8, right: 8,
            child: _imageChip(Icons.edit, 'Tap to change'),
          ),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 48, color: AppColors.textHint),
        const SizedBox(height: 8),
        Text('Tap to add product image',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textHint)),
      ],
    );
  }

  Widget _imageChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      );

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label,
            style: AppTextStyles.labelLarge
                .copyWith(color: AppColors.primary)),
      );

  Widget _field(
    TextEditingController ctrl,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: AppColors.border, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.error)),
          ),
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
              : null,
        ),
      );
}