import '../datasources/remote/ar_api.dart';
import '../models/ar_session_model.dart';

class ArRepository {
  final ArApi _api;
  ArRepository(this._api);

  Future<void> logSession(CreateArSessionDto dto) => _api.logSession(dto);
  Future<List<dynamic>> getTopArProducts() => _api.getTopArProducts();
  Future<int> getSessionCount() => _api.getSessionCount();
}