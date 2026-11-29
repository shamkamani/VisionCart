import 'package:flutter_test/flutter_test.dart';
import 'package:visioncart/data/models/product_model.dart';

void main() {
  const tProduct = ProductModel(
    id: 1, title: 'Test Product', description: 'A test product',
    price: 1000, discountPrice: 800, discount: 20, stock: 10,
  );

  group('ProductModel', () {
    test('hasDiscount returns true when discount > 0', () {
      expect(tProduct.hasDiscount, true);
    });

    test('hasDiscount returns false when discount is 0', () {
      const p = ProductModel(
        id: 2, title: '', description: '',
        price: 500, discountPrice: 0, discount: 0, stock: 5,
      );
      expect(p.hasDiscount, false);
    });

    test('effectivePrice returns discountPrice when has discount', () {
      expect(tProduct.effectivePrice, 800);
    });

    test('effectivePrice returns price when no discount', () {
      const p = ProductModel(
        id: 2, title: '', description: '',
        price: 500, discountPrice: 0, discount: 0, stock: 5,
      );
      expect(p.effectivePrice, 500);
    });

    test('isInStock returns true when stock > 0', () {
      expect(tProduct.isInStock, true);
    });

    test('isInStock returns false when stock is 0', () {
      const p = ProductModel(
        id: 2, title: '', description: '',
        price: 500, discountPrice: 0, discount: 0, stock: 0,
      );
      expect(p.isInStock, false);
    });

    test('hasAr returns false when modelPath is null', () {
      expect(tProduct.hasAr, false);
    });

    test('hasAr returns true when modelPath is set', () {
      const p = ProductModel(
        id: 2, title: '', description: '',
        price: 500, discountPrice: 0, discount: 0, stock: 5,
        modelPath: 'model.glb',
      );
      expect(p.hasAr, true);
    });

    test('fromJson parses correctly', () {
      final json = {
        'id': 1, 'title': 'Test', 'description': 'Desc',
        'price': 1000, 'discountPrice': 800, 'discount': 20, 'stock': 10,
      };
      final product = ProductModel.fromJson(json);
      expect(product.id, 1);
      expect(product.price, 1000);
      expect(product.discount, 20);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'id': 1, 'title': '', 'description': '',
        'price': 0, 'discountPrice': 0, 'discount': 0, 'stock': 0,
      };
      final product = ProductModel.fromJson(json);
      expect(product.modelPath, null);
      expect(product.category, null);
      expect(product.imageBytes, null);
    });
  });
}