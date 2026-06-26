import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  const SignUpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserProfile>> call({
    required String email,
    required String password,
    required String fullName,
  }) {
    return _repository.signUp(
        email: email, password: password, fullName: fullName);
  }
}
