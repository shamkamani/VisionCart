import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/data/models/product_model.dart';
import 'package:visioncart/data/repositories/ar_repository.dart';
import 'package:visioncart/features/ar_view/providers/ar_providers.dart';
import 'package:visioncart/providers/repositories/ar_repository_provider.dart';
import 'package:visioncart/data/models/ar_session_model.dart';

class MockArRepository extends Mock implements ArRepository {}

class _FakeCreateArSessionDto extends Fake implements CreateArSessionDto {}

void main() {
  late MockArRepository mockRepo;
  late ProviderContainer container;

  const tProduct = ProductModel(
    id: 1, title: 'AR Product', description: 'desc',
    price: 1000, discountPrice: 800, discount: 20, stock: 5,
    modelPath: 'model.glb',
  );

  setUpAll(() {
    registerFallbackValue(_FakeCreateArSessionDto());
  });

  setUp(() {
    mockRepo = MockArRepository();
    container = ProviderContainer(overrides: [
      arRepositoryProvider.overrideWithValue(mockRepo),
    ]);
  });

  tearDown(() => container.dispose());

  group('ArNotifier', () {
    test('initial state is inactive', () {
      final state = container.read(arProvider);
      expect(state.active, false);
      expect(state.product, null);
    });

    test('startSession sets active true and product', () {
      container.read(arProvider.notifier).startSession(tProduct);
      final state = container.read(arProvider);
      expect(state.active, true);
      expect(state.product?.id, 1);
      expect(state.sessionStart, isNotNull);
    });

    test('endSession resets state', () async {
      when(() => mockRepo.logSession(any())).thenAnswer((_) async {});
      container.read(arProvider.notifier).startSession(tProduct);
      await container.read(arProvider.notifier).endSession();
      final state = container.read(arProvider);
      expect(state.active, false);
      expect(state.product, null);
    });
  });
}