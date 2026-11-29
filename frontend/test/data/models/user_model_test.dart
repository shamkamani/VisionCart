import 'package:flutter_test/flutter_test.dart';
import 'package:visioncart/data/models/user_model.dart';

void main() {
  const tUser = UserModel(
    id: 1,
    firstName: 'John',
    lastName: 'Doe',
    email: 'john@example.com',
    phone: '03001234567',
  );

  group('UserModel', () {
    test('fullName returns firstName + lastName', () {
      expect(tUser.fullName, 'John Doe');
    });

    test('isActive returns true for active status', () {
      expect(tUser.isActive, true);
    });

    test('isBanned returns false for active status', () {
      expect(tUser.isBanned, false);
    });

    test('isBanned returns true for banned status', () {
      const banned = UserModel(
        id: 2,
        firstName: 'Banned',
        lastName: 'User',
        email: 'banned@example.com',
        status: 'banned',
      );
      expect(banned.isBanned, true);
    });

    test('fromJson parses correctly', () {
      final json = {
        'id': 1,
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john@example.com',
        'phone': '03001234567',
        'status': 'active',
      };
      final user = UserModel.fromJson(json);
      expect(user.id, 1);
      expect(user.fullName, 'John Doe');
      expect(user.email, 'john@example.com');
    });

    test('toJson returns correct map', () {
      final json = tUser.toJson();
      expect(json['id'], 1);
      expect(json['firstName'], 'John');
      expect(json['email'], 'john@example.com');
    });

    test('toJsonString and fromJsonString roundtrip', () {
      final str  = tUser.toJsonString();
      final user = UserModel.fromJsonString(str);
      expect(user.id, tUser.id);
      expect(user.email, tUser.email);
    });

    test('copyWith overrides only specified fields', () {
      final updated = tUser.copyWith(firstName: 'Jane', phone: '0311111111');
      expect(updated.firstName, 'Jane');
      expect(updated.lastName, 'Doe');
      expect(updated.phone, '0311111111');
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'id': 1,
        'firstName': '',
        'lastName': '',
        'email': '',
      };
      final user = UserModel.fromJson(json);
      expect(user.profilePic, null);
      expect(user.phone, null);
    });
  });
}