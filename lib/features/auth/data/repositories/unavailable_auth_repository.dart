import 'package:mydays/core/result/result.dart';
import 'package:mydays/features/auth/domain/entities/app_user.dart';
import 'package:mydays/features/auth/domain/repositories/auth_repository.dart';

class UnavailableAuthRepository implements AuthRepository {
  UnavailableAuthRepository([
    this.message =
        'Firebase is not configured. Run flutterfire configure, then rebuild.',
  ]);

  final String message;

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> watchAuthState() => Stream.value(null);

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    return ResultFailure(message);
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
  }) async {
    return ResultFailure(message);
  }

  @override
  Future<Result<void>> signOut() async => const Success(null);
}
