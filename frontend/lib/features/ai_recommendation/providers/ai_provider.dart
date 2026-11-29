import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/ai_recommendation_model.dart';
import '../../../data/repositories/ai_repository.dart';
import '../../../providers/repositories/ai_repository_provider.dart';
import '../../../providers/app_providers.dart';

// Rule-based recommender. The backend reports which rules it applied
// (GET /ai/rules), and the label below is built from that report:
// R1: categories of the user's orders
// R2: categories of the user's wishlist
// R3: ordered and wishlisted products are excluded
// TOPUP: newest in-stock items of other categories fill the list
// R4: new user fallback, latest in-stock products

class AiState {
  final bool loading;
  final List<ProductModel> products;
  final List<UserPreferenceModel> preferences;
  final List<String> rules;
  final String ruleLabel;
  final String? error;

  const AiState({
    this.loading     = false,
    this.products    = const [],
    this.preferences = const [],
    this.rules       = const [],
    this.ruleLabel   = '',
    this.error,
  });

  AiState copyWith({
    bool? loading,
    List<ProductModel>? products,
    List<UserPreferenceModel>? preferences,
    List<String>? rules,
    String? ruleLabel,
    String? error,
  }) =>
      AiState(
        loading:     loading     ?? this.loading,
        products:    products    ?? this.products,
        preferences: preferences ?? this.preferences,
        rules:       rules       ?? this.rules,
        ruleLabel:   ruleLabel   ?? this.ruleLabel,
        error:       error,
      );
}

String buildRuleLabel(List<String> rules) {
  if (rules.isEmpty) return 'Rule information not available';
  if (rules.contains('R4')) {
    return 'R4 – New user: showing latest in-stock items';
  }
  const names = {
    'R1': 'R1 order history',
    'R2': 'R2 wishlist',
    'R3': 'R3 bought items excluded',
    'TOPUP': 'Top-up from other categories',
  };
  return 'Rules applied: ${rules.map((r) => names[r] ?? r).join(' + ')}';
}

class AiNotifier extends StateNotifier<AiState> {
  final AiRepository _repo;
  final Ref _ref;

  AiNotifier(this._repo, this._ref) : super(const AiState()) {
    load();
  }

  Future<void> load() async {
    final uid = _ref.read(currentUserIdProvider);
    if (uid == null) { state = const AiState(); return; }
    state = state.copyWith(loading: true);
    try {
      final prefs    = await _repo.getPreferences();
      final products = await _repo.getRecommendations(limit: 10);

      // If the rules request fails, the list is still shown without a label.
      List<String> rules = const [];
      try {
        rules = await _repo.getRules(limit: 10);
      } catch (_) {}

      state = AiState(
        products:    products,
        preferences: prefs,
        rules:       rules,
        ruleLabel:   buildRuleLabel(rules),
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> refresh() => load();
}

final aiProvider =
    StateNotifierProvider<AiNotifier, AiState>(
        (ref) => AiNotifier(ref.watch(aiRepositoryProvider), ref));