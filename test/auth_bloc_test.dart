import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/data/repo/auth_repository.dart';
import 'package:sasacation/viewmodel/auth/auth_bloc.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({required this.loggedIn, required this.result});

  final bool loggedIn;
  final AuthProfileResult result;

  @override
  Future<bool> isLoggedIn() async => loggedIn;

  @override
  Future<AuthProfileResult> getProfile() async => result;
}

void main() {
  test('profile restore network failure keeps session (no forced logout)',
      () async {
    final bloc = AuthBloc(
      authRepository: _FakeAuthRepository(
        loggedIn: true,
        result: const AuthProfileResult.failure(
          'Koneksi bermasalah. Periksa jaringan lalu coba lagi.',
          isNetworkError: true,
        ),
      ),
    );

    final emitted = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthSessionRestoreError>(),
      ]),
    );
    bloc.add(AuthCheckStatusRequested());
    await emitted;
    await bloc.close();
  });

  test('profile restore unauthenticated emits logged-out state', () async {
    final bloc = AuthBloc(
      authRepository: _FakeAuthRepository(
        loggedIn: true,
        result: const AuthProfileResult.unauthenticated(),
      ),
    );

    final emitted = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthUnauthenticated>(),
      ]),
    );
    bloc.add(AuthCheckStatusRequested());
    await emitted;
    await bloc.close();
  });

  test('no local session emits logged-out state without API call', () async {
    final bloc = AuthBloc(
      authRepository: _FakeAuthRepository(
        loggedIn: false,
        result: const AuthProfileResult.failure('should not be used'),
      ),
    );

    final emitted = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthLoading>(),
        isA<AuthUnauthenticated>(),
      ]),
    );
    bloc.add(AuthCheckStatusRequested());
    await emitted;
    await bloc.close();
  });
}
