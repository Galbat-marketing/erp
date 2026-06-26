import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<UserProfile?> watchCurrentUser() => _remote.watchCurrentUser();

  @override
  Future<Result<UserProfile>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserProfile profile = await _remote.signIn(
        email: email,
        password: password,
      );
      return Success<UserProfile>(profile);
    } on AppAuthException  catch (e) {
      return Error<UserProfile>(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Error<UserProfile>(ServerFailure(e.message));
    } catch (_) {
      return const Error<UserProfile>(UnknownFailure());
    }
  }

  @override
  Future<Result<UserProfile>> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final UserProfile profile = await _remote.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      return Success<UserProfile>(profile);
    } on AppAuthException  catch (e) {
      return Error<UserProfile>(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Error<UserProfile>(ServerFailure(e.message));
    } catch (_) {
      return const Error<UserProfile>(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _remote.signOut();
      return const Success<void>(null);
    } on AppAuthException  catch (e) {
      return Error<void>(AuthFailure(e.message));
    } catch (_) {
      return const Error<void>(UnknownFailure());
    }
  }

  @override
  Future<Result<UserProfile?>> getCurrentUser() async {
    try {
      final UserProfile? profile = await _remote.getCurrentUser();
      return Success<UserProfile?>(profile);
    } on ServerException catch (e) {
      return Error<UserProfile?>(ServerFailure(e.message));
    } catch (_) {
      return const Error<UserProfile?>(UnknownFailure());
    }
  }
}
