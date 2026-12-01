import 'package:mydays/core/errors/exceptions.dart';
import 'package:mydays/core/result/result.dart';
import 'package:mydays/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mydays/features/auth/domain/entities/app_user.dart';
import 'package:mydays/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> watchAuthState() => _remote.watchAuthState();

  @override
  AppUser? get currentUser => _remote.currentUser;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remote.signIn(email: email, password: password);
      return Success(user);
    } on AuthException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Unexpected sign-in error: $e');
    }
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remote.signUp(email: email, password: password);
      return Success(user);
    } on AuthException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Unexpected sign-up error: $e');
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remote.signOut();
      return const Success(null);
    } on AuthException catch (e) {
      return ResultFailure(e.message);
    } catch (e) {
      return ResultFailure('Unexpected sign-out error: $e');
    }
  }
}
