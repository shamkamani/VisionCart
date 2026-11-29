import '../datasources/remote/user_api.dart';
import '../models/user_model.dart';

class UserRepository {
  final UserApi _api;
  UserRepository(this._api);

  Future<UserModel> getUserById(int id) async {
    final data = await _api.getUserById(id);
    return UserModel.fromJson(data);
  }

  Future<UserModel> updateUser(int id, Map<String, dynamic> updates) async {
    final data = await _api.updateUser(id, updates);
    return UserModel.fromJson(data);
  }

  Future<void> deleteUser(int id) => _api.deleteUser(id);
}