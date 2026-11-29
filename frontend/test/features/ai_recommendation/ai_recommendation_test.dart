import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:visioncart/data/models/ai_recommendation_model.dart';
import 'package:visioncart/data/models/product_model.dart';
import 'package:visioncart/data/models/user_model.dart';
import 'package:visioncart/data/repositories/ai_repository.dart';
import 'package:visioncart/features/ai_recommendation/providers/ai_provider.dart';
import 'package:visioncart/providers/app_providers.dart';
import 'package:visioncart/providers/repositories/ai_repository_provider.dart';

class MockAiRepository extends Mock implements AiRepository {}

const _product = ProductModel(
  id: 3,
  title: 'Floor Lamp',
  description: '',
  price: 4500,
  discountPrice: 0,
  discount: 0,
  stock: 8,
);

const _user = UserModel(
  id: 1,
  firstName: 'Ahmed',
  lastName: 'Ali',
  email: 'ahmed@example.com',
);

void main() {
  late MockAiRepository mockRepo;

  ProviderContainer makeContainer({UserModel? user}) {
    final container = ProviderContainer(
      overrides: [
        aiRepositoryProvider.overrideWithValue(mockRepo),
        currentUserProvider.overrideWith((ref) => user),
      ],
    );

    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    mockRepo = MockAiRepository();
  });

  group('buildRuleLabel', () {
    test('returns fallback label when no rules are reported', () {
      expect(
        buildRuleLabel([]),
        'Rule information not available',
      );
    });

    test('returns new-user label when R4 is present', () {
      expect(
        buildRuleLabel(['R4']),
        'R4 – New user: showing latest in-stock items',
      );
    });

    test('joins known rule names in order', () {
      expect(
        buildRuleLabel(['R1', 'R2']),
        'Rules applied: R1 order history + R2 wishlist',
      );
    });

    test('falls back to raw code for unknown rule', () {
      expect(
        buildRuleLabel(['R5']),
        'Rules applied: R5',
      );
    });
  });

  group('AiNotifier', () {
    test('resets to default state when no user is logged in', () async {
      final container = makeContainer(user: null);

      container.read(aiProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(aiProvider);

      expect(state.products, isEmpty);
      expect(state.loading, false);
    });

    test('loads products, preferences and rule label', () async {
      when(() => mockRepo.getPreferences()).thenAnswer(
        (_) async => const [
          UserPreferenceModel(category: 'Furniture', count: 3),
        ],
      );

      when(() => mockRepo.getRecommendations(
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [_product]);

      when(() => mockRepo.getRules(
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => ['R1', 'R2']);

      final container = makeContainer(user: _user);

      container.read(aiProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(aiProvider);

      expect(state.products, [_product]);
      expect(state.preferences.single.category, 'Furniture');
      expect(state.rules, ['R1', 'R2']);
      expect(
        state.ruleLabel,
        'Rules applied: R1 order history + R2 wishlist',
      );
      expect(state.loading, false);
      expect(state.error, null);
    });

    test('shows recommendations when rules request fails', () async {
      when(() => mockRepo.getPreferences())
          .thenAnswer((_) async => const []);

      when(() => mockRepo.getRecommendations(
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [_product]);

      when(() => mockRepo.getRules(
            limit: any(named: 'limit'),
          )).thenThrow(Exception('network error'));

      final container = makeContainer(user: _user);

      container.read(aiProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(aiProvider);

      expect(state.products, [_product]);
      expect(state.rules, isEmpty);
      expect(state.ruleLabel, 'Rule information not available');
    });

    test('sets error when recommendations fail', () async {
      when(() => mockRepo.getPreferences())
          .thenAnswer((_) async => const []);

      when(() => mockRepo.getRecommendations(
            limit: any(named: 'limit'),
          )).thenThrow(Exception('network error'));

      final container = makeContainer(user: _user);

      container.read(aiProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(aiProvider);

      expect(state.loading, false);
      expect(state.error, isNotNull);
    });

    test('refresh reloads recommendations', () async {
      when(() => mockRepo.getPreferences())
          .thenAnswer((_) async => const []);

      when(() => mockRepo.getRecommendations(
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [_product]);

      when(() => mockRepo.getRules(
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => ['R1']);

      final container = makeContainer(user: _user);

      container.read(aiProvider);
      await Future.delayed(Duration.zero);

      await container.read(aiProvider.notifier).refresh();

      verify(
        () => mockRepo.getRecommendations(
          limit: any(named: 'limit'),
        ),
      ).called(2);
    });
  });
}