import 'dart:typed_data';
import '../../core/utils/helpers.dart';
import 'category_model.dart';

class ProductModel {
  final int id, discount, stock;
  final String title, description;
  final double price, discountPrice;
  final Uint8List? imageBytes;
  final String? modelPath, fileName;
  final CategoryModel? category;
  final DateTime? createdAt;
  final bool isActive;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPrice,
    required this.discount,
    required this.stock,
    this.imageBytes,
    this.modelPath,
    this.fileName,
    this.category,
    this.createdAt,
    this.isActive = true,
  });

  bool get hasAr       => modelPath != null && modelPath!.isNotEmpty;
  bool get isInStock   => stock > 0;
  bool get hasDiscount => discount > 0 && discountPrice > 0;
  double get effectivePrice => hasDiscount ? discountPrice : price;

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
        // Order response products use 'productId' not 'id'.
        id:            ((j['id'] ?? j['productId']) as num?)?.toInt() ?? 0,
        title:         j['title']         as String? ?? '',
        description:   j['description']   as String? ?? '',
        price:         (j['price']         as num?)?.toDouble() ?? 0,
        discountPrice: (j['discountPrice'] as num?)?.toDouble() ?? 0,
        discount:      (j['discount']      as num?)?.toInt() ?? 0,
        stock:         (j['stock']         as num?)?.toInt() ?? 0,
        imageBytes:    Helpers.parseImageBuffer(j['image']),
        modelPath:     j['modelPath'] as String?,
        fileName:      j['fileName']  as String?,
        category: j['category'] != null
            ? CategoryModel.fromJson(j['category'] as Map<String, dynamic>)
            : null,
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString())
            : null,
        isActive: j['isActive'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'title':         title,
        'description':   description,
        'price':         price,
        'discountPrice': discountPrice,
        'discount':      discount,
        'stock':         stock,
        'modelPath':     modelPath,
        'isActive':      isActive,
        if (category != null) 'categoryId': category!.id,
      };

  ProductModel copyWith({
    String? title,
    String? description,
    double? price,
    double? discountPrice,
    int? discount,
    int? stock,
    bool? isActive,
    CategoryModel? category,
    Uint8List? imageBytes,
    String? modelPath,
    String? fileName,
  }) =>
      ProductModel(
        id:            id,
        title:         title         ?? this.title,
        description:   description   ?? this.description,
        price:         price         ?? this.price,
        discountPrice: discountPrice ?? this.discountPrice,
        discount:      discount      ?? this.discount,
        stock:         stock         ?? this.stock,
        imageBytes:    imageBytes    ?? this.imageBytes,
        modelPath:     modelPath     ?? this.modelPath,
        fileName:      fileName      ?? this.fileName,
        category:      category      ?? this.category,
        createdAt:     createdAt,
        isActive:      isActive      ?? this.isActive,
      );
}