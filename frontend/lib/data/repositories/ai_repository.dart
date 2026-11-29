import '../datasources/remote/ai_api.dart';
import '../models/product_model.dart';
import '../models/ai_recommendation_model.dart';

class AiRepository {
  final AiApi _api;
  AiRepository(this._api);

  Future<List<ProductModel>> getRecommendations({int limit = 10}) async {
    final list = await _api.getRecommendations(limit: limit);
    return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<UserPreferenceModel>> getPreferences() async {
    final list = await _api.getPreferences();
    return list.map((e) => UserPreferenceModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Rule codes the backend applied: R1, R2, R3, TOPUP or R4 (GET /ai/rules).
  Future<List<String>> getRules({int limit = 10}) async {
    final list = await _api.getRules(limit: limit);
    return list.map((e) => e.toString()).toList();
  }
}