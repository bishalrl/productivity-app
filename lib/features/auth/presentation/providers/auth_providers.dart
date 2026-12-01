import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/core/providers/core_providers.dart';
import 'package:mydays/features/auth/domain/entities/app_user.dart';

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await _ref.read(authRepositoryProvider).signIn(
          email: email,
          password: password,
        );
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return null;
      },
      failure: (message) {
        state = AsyncError(message, StackTrace.current);
        return message;
      },
    );
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await _ref.read(authRepositoryProvider).signUp(
          email: email,
          password: password,
        );
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return null;
      },
      failure: (message) {
        state = AsyncError(message, StackTrace.current);
        return message;
      },
    );
  }

  Future<String?> signOut() async {
    state = const AsyncLoading();
    final result = await _ref.read(authRepositoryProvider).signOut();
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return null;
      },
      failure: (message) {
        state = AsyncError(message, StackTrace.current);
        return message;
      },
    );
  }
}
