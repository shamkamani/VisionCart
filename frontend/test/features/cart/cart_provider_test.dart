import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/data/repositories/cart_repository.dart';
import 'package:visioncart/features/cart/providers/cart_provider.dart';
import 'package:visioncart/providers/app_providers.dart';
import 'package:visioncart/providers/repositories/cart_repository_provider.dart';

class MockCartRepository extends Mock implements CartRepository {}

void main() {
  late MockCartRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockCartRepository();
    container = ProviderContainer(overrides: [
      cartRepositoryProvider.overrideWithValue(mockRepo),
      currentUserProvider.overrideWith((ref) => null),
    ]);
  });

  tearDown(() => container.dispose());

  group('CartNotifier', () {
    test('loads empty cart when user is null', () async {
      await Future.delayed(Duration.zero);
      final state = container.read(cartProvider);
      expect(state.value, isEmpty);
    });

    test('cartItemCountProvider returns 0 when cart is empty', () async {
      await Future.delayed(Duration.zero);
      expect(container.read(cartItemCountProvider), 0);
    });

    test('cartTotalProvider returns 0.0 when cart is empty', () async {
      await Future.delayed(Duration.zero);
      expect(container.read(cartTotalProvider), 0.0);
    });

    test('addItem returns false when user is null', () async {
      final result =
          await container.read(cartProvider.notifier).addItem(1, 1);
      expect(result, false);
    });

    test('clear sets cart to empty list', () async {
      await container.read(cartProvider.notifier).clear();
      expect(container.read(cartProvider).value, isEmpty);
    });
  });
}