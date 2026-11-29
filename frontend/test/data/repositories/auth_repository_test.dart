import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/data/datasources/remote/auth_api.dart';
import 'package:visioncart/data/repositories/auth_repository.dart';
import 'package:visioncart/core/services/secure_storage_service.dart';

class MockAuthApi extends Mock implements AuthApi {}
class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockAuthApi mockAuthApi;
  late MockSecureStorageService mockStorage;
  late AuthRepository repo;

  setUp(() {
    mockAuthApi = MockAuthApi();
    mockStorage = MockSecureStorageService();
    repo = AuthRepository(mockAuthApi, mockStorage);
  });

  group('AuthRepository.login', () {
    test('returns user and token on success', () async {
      when(() => mockAuthApi.login(
            email: 'a@b.com',
            password: '1234',
          )).thenAnswer((_) async => {
                'code': 200,
                'object': 'token123',
                'user': {
                  'id': 1,
                  'firstName': 'John',
                  'lastName': 'Doe',
                  'email': 'a@b.com',
                  'phone': '0300',
                  'status': 'active',
                },
              });
      when(() => mockStorage.saveToken(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveUserId(any())).thenAnswer((_) async {});
      when(() => mockStorage.saveString(any(), any()))
          .thenAnswer((_) async {});

      final result =
          await repo.login(email: 'a@b.com', password: '1234');
      expect(result.token, 'token123');
      expect(result.user.email, 'a@b.com');
    });

    test('throws on non-200 code', () async {
      when(() => mockAuthApi.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async =>
          {'code': 401, 'message': 'Invalid credentials'});

      expect(
        () => repo.login(email: 'a@b.com', password: 'wrong'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('AuthRepository.logout', () {
    test('calls storage clearAll', () async {
      when(() => mockStorage.clearAll()).thenAnswer((_) async {});
      await repo.logout();
      verify(() => mockStorage.clearAll()).called(1);
    });
  });

  group('AuthRepository.isLoggedIn', () {
    test('returns true when token exists', () async {
      when(() => mockStorage.hasToken()).thenAnswer((_) async => true);
      expect(await repo.isLoggedIn(), true);
    });

    test('returns false when no token', () async {
      when(() => mockStorage.hasToken()).thenAnswer((_) async => false);
      expect(await repo.isLoggedIn(), false);
    });
  });

  group('AuthRepository.getCachedUser', () {
    test('returns null when no cached json', () async {
      when(() => mockStorage.getString('user_json'))
          .thenAnswer((_) async => null);
      expect(await repo.getCachedUser(), null);
    });
  });
}