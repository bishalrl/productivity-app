import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mydays/core/errors/exceptions.dart';
import 'package:mydays/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mydays/features/auth/data/models/app_user_model.dart';
import 'package:mydays/features/auth/data/repositories/auth_repository_impl.dart';

class _MockAuthRemote extends Mock implements AuthRemoteDataSource {}

void main() {
  late _MockAuthRemote remote;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = _MockAuthRemote();
    repository = AuthRepositoryImpl(remote);
  });

  test('signIn returns Success on remote success', () async {
    when(
      () => remote.signIn(email: any(named: 'email'), password: any(named: 'password')),
    ).thenAnswer(
      (_) async => const AppUserModel(id: 'u1', email: 'a@b.com'),
    );

    final result = await repository.signIn(email: 'a@b.com', password: 'secret');

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.id, 'u1');
  });

  test('signIn maps AuthException to ResultFailure', () async {
    when(
      () => remote.signIn(email: any(named: 'email'), password: any(named: 'password')),
    ).thenThrow(AuthException('Incorrect email or password.'));

    final result = await repository.signIn(email: 'a@b.com', password: 'bad');

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, 'Incorrect email or password.');
  });

  test('signOut returns Success', () async {
    when(() => remote.signOut()).thenAnswer((_) async {});

    final result = await repository.signOut();

    expect(result.isSuccess, isTrue);
  });
}
