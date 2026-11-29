import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:visioncart/data/repositories/auth_repository.dart';
import 'package:visioncart/features/auth/providers/auth_provider.dart';
import 'package:visioncart/providers/app_providers.dart';
import 'package:visioncart/providers/repositories/auth_repository_provider.dart';
import 'package:visioncart/providers/core/dio_provider.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.getCachedUser()).thenAnswer((_) async => null);
    when(() => repo.getCachedToken()).thenAnswer((_) async => null);
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() => container.dispose());

  Future<AuthNotifier> notifier() async {
    final n = container.read(authProvider.notifier);
    await Future<void>.delayed(Duration.zero);
    return n;
  }

  test('starts idle when no user is cached', () async {
    await notifier();
    final s = container.read(authProvider);
    expect(s.status, AuthStatus.idle);
    expect(s.user, isNull);
    expect(s.error, isNull);
  });

  test('login failure sets the error state without the Exception prefix',
      () async {
    when(() => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenThrow(Exception('Wrong credentials'));

    final n = await notifier();
    final ok = await n.login('a@b.com', 'bad');

    expect(ok, isFalse);
    final s = container.read(authProvider);
    expect(s.status, AuthStatus.error);
    expect(s.error, 'Wrong credentials');
    expect(container.read(authTokenProvider), isNull);
  });

  test('verifyOtp failure returns false and sets the error state', () async {
    when(() => repo.verifyOtp(any(), any()))
        .thenThrow(Exception('Invalid OTP'));

    final n = await notifier();
    final ok = await n.verifyOtp('a@b.com', '000000');

    expect(ok, isFalse);
    expect(container.read(authProvider).status, AuthStatus.error);
    expect(container.read(authProvider).error, 'Invalid OTP');
  });

  test('logout clears the token, the user and the state', () async {
    when(() => repo.logout()).thenAnswer((_) async {});

    final n = await notifier();
    container.read(authTokenProvider.notifier).state = 'jwt-token';
    await n.logout();

    verify(() => repo.logout()).called(1);
    expect(container.read(authTokenProvider), isNull);
    expect(container.read(currentUserProvider), isNull);
    expect(container.read(authProvider).status, AuthStatus.idle);
  });
}