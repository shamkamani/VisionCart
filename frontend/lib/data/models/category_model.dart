import 'dart:typed_data';
import '../../core/utils/helpers.dart';

class CategoryModel {
  final int id;
  final String name;
  final Uint8List? imageBytes;

  const CategoryModel({required this.id, required this.name, this.imageBytes});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String? ?? '',
        imageBytes: Helpers.parseImageBuffer(j['image']),
      );

  @override
  bool operator ==(Object other) => other is CategoryModel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}