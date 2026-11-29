import 'package:flutter_test/flutter_test.dart';
// Replace "visioncart" with the name: line in pubspec.yaml, and adjust the paths if needed.
import 'package:visioncart/data/models/product_model.dart';
import 'package:visioncart/data/models/cart_model.dart';
import 'package:visioncart/data/models/order_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    final full = {
      'id': 42,
      'title': 'Sofa',
      'description': '3-seater fabric sofa',
      'price': 54999,
      'discount': 1,
      'discountPrice': 0,
      'stock': 5,
      'createdAt': '2026-06-16T07:59:07.745Z',
      'isActive': true,
      'category': {'id': 10, 'name': 'Bathroom Accessories', 'image': null},
    };

    test('parses a complete product', () {
      final p = ProductModel.fromJson(full);
      expect(p.id, 42);
      expect(p.title, 'Sofa');
      expect(p.price, 54999.0);
      expect(p.stock, 5);
      expect(p.isActive, isTrue);
      expect(p.category, isNotNull);
      expect(p.category!.id, 10);
      expect(p.createdAt, isNotNull);
    });

    test('uses the full price when the discount price is 0', () {
      final p = ProductModel.fromJson(full);
      expect(p.hasDiscount, isFalse);
      expect(p.effectivePrice, 54999.0);
    });

    test('uses the discount price when it is set', () {
      final p = ProductModel.fromJson({...full, 'discount': 10, 'discountPrice': 900});
      expect(p.hasDiscount, isTrue);
      expect(p.effectivePrice, 900.0);
    });

    test('handles missing and null fields with defaults', () {
      final p = ProductModel.fromJson({'id': 1});
      expect(p.title, '');
      expect(p.price, 0.0);
      expect(p.stock, 0);
      expect(p.isInStock, isFalse);
      expect(p.category, isNull);
      expect(p.createdAt, isNull);
      expect(p.isActive, isTrue);
      expect(p.hasAr, isFalse);
    });

    test('reads productId when id is missing (order responses)', () {
      expect(ProductModel.fromJson({'productId': 7}).id, 7);
    });

    test('reports AR support only when a model path exists', () {
      expect(ProductModel.fromJson({'id': 1, 'modelPath': 'sofa.glb'}).hasAr, isTrue);
      expect(ProductModel.fromJson({'id': 1, 'modelPath': ''}).hasAr, isFalse);
    });
  });

  group('CartModel.fromJson', () {
    test('parses totals and the nested product', () {
      final c = CartModel.fromJson({
        'id': 15,
        'quantity': 3,
        'totalPrice': 164997,
        'totalOrderPrice': 164997,
        'product': {'id': 42, 'title': 'Sofa', 'price': 54999},
      });
      expect(c.id, 15);
      expect(c.quantity, 3);
      expect(c.totalPrice, 164997.0);
      expect(c.product, isNotNull);
      expect(c.product!.id, 42);
    });

    test('defaults quantity to 1 and totals to 0 when missing', () {
      final c = CartModel.fromJson({'id': 1});
      expect(c.quantity, 1);
      expect(c.totalPrice, 0.0);
      expect(c.totalOrderPrice, 0.0);
      expect(c.product, isNull);
    });

    test('throws when the id is missing', () {
      expect(() => CartModel.fromJson({}), throwsA(isA<TypeError>()));
    });
  });

  group('OrderModel.fromJson', () {
    final json = {
      'id': 16,
      'firstName': 'Test',
      'lastName': 'User',
      'email': 'testuser@example.com',
      'mobileNo': '03001234567',
      'address': '123 Sample Street',
      'city': 'Karachi',
      'state': '',
      'paymentType': 'COD',
      'status': 'pending',
      'paymentStatus': 'unpaid',
      'total': 54999,
      'createdAt': '2026-11-08T06:26:54.571Z',
      'items': [
        {'productId': 42, 'quantity': 1, 'title': 'Sofa', 'unitPrice': 54999},
      ],
    };

    test('parses an order response', () {
      final o = OrderModel.fromJson(json);
      expect(o.id, 16);
      expect(o.fullName, 'Test User');
      expect(o.totalAmount, 54999.0);
      expect(o.items.length, 1);
      expect(o.items.first.lineTotal, 54999.0);
      expect(o.statusLabel, 'Pending');
      expect(o.isPaid, isFalse);
      expect(o.canCancel, isTrue);
    });

    test('applies defaults when fields are missing', () {
      final o = OrderModel.fromJson({'id': 1});
      expect(o.paymentType, 'COD');
      expect(o.status, 'pending');
      expect(o.paymentStatus, 'unpaid');
      expect(o.totalAmount, 0.0);
      expect(o.items, isEmpty);
      expect(o.products, isEmpty);
    });

    test('reads the total from totalAmount or from a string', () {
      expect(OrderModel.fromJson({'id': 1, 'totalAmount': 10}).totalAmount, 10.0);
      expect(OrderModel.fromJson({'id': 1, 'total': '54999'}).totalAmount, 54999.0);
    });

    test('ignores a malformed products list instead of throwing', () {
      final o = OrderModel.fromJson({'id': 1, 'products': ['not a map']});
      expect(o.products, isEmpty);
    });

    test('only pending orders can be cancelled, whatever the letter case', () {
      expect(OrderModel.fromJson({...json, 'status': 'PENDING'}).canCancel, isTrue);
      expect(OrderModel.fromJson({...json, 'status': 'delivered'}).canCancel, isFalse);
      expect(OrderModel.fromJson({...json, 'status': 'cancelled'}).canCancel, isFalse);
    });

    test('copyWith changes only the given fields', () {
      final o = OrderModel.fromJson(json).copyWith(status: 'cancelled');
      expect(o.status, 'cancelled');
      expect(o.paymentStatus, 'unpaid');
      expect(o.id, 16);
    });
  });
}