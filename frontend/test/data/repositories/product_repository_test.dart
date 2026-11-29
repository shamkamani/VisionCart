import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/data/datasources/remote/product_api.dart';
import 'package:visioncart/data/repositories/product_repository.dart';

class MockProductApi extends Mock implements ProductApi {}

void main() {
  late MockProductApi mockApi;
  late ProductRepository repo;

  final tProductJson = {
    'id': 1, 'title': 'Shoes', 'description': 'Nice shoes',
    'price': 2000, 'discountPrice': 1500, 'discount': 25, 'stock': 5,
  };

  setUp(() {
    mockApi = MockProductApi();
    repo = ProductRepository(mockApi);
  });

  group('ProductRepository', () {
    test('getAllProducts returns list of ProductModel', () async {
      when(() => mockApi.getAllProducts())
          .thenAnswer((_) async => [tProductJson]);

      final result = await repo.getAllProducts();
      expect(result.length, 1);
      expect(result.first.title, 'Shoes');
    });

    test('getProductById returns single ProductModel', () async {
      when(() => mockApi.getProductById(1))
          .thenAnswer((_) async => tProductJson);

      final result = await repo.getProductById(1);
      expect(result.id, 1);
      expect(result.price, 2000);
    });

    test('searchProducts returns filtered list', () async {
      when(() => mockApi.searchProducts('shoes', 1, 20))
          .thenAnswer((_) async => [tProductJson]);

      final result = await repo.searchProducts('shoes', 1, 20);
      expect(result.first.title, 'Shoes');
    });

    test('getProductsByCategory returns list', () async {
      when(() => mockApi.getProductsByCategory(1))
          .thenAnswer((_) async => [tProductJson]);

      final result = await repo.getProductsByCategory(1);
      expect(result.length, 1);
    });

    test('getAllProducts returns empty list when api returns empty', () async {
      when(() => mockApi.getAllProducts()).thenAnswer((_) async => []);
      final result = await repo.getAllProducts();
      expect(result, isEmpty);
    });
  });
}