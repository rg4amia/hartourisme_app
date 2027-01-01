import '../../../core/error/result.dart';
import 'auth_repository.dart';
import 'user.dart';

class LogIn {
  const LogIn(this._repository);
  final AuthRepository _repository;

  Future<Result<User>> call({
    required String email,
    required String password,
  }) => _repository.login(email: email.trim(), password: password);
}

class Register {
  const Register(this._repository);
  final AuthRepository _repository;

  Future<Result<User>> call({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) => _repository.register(
    firstName: firstName.trim(),
    lastName: lastName.trim(),
    email: email.trim(),
    password: password,
  );
}

class VerifyEmail {
  const VerifyEmail(this._repository);
  final AuthRepository _repository;

  Future<Result<User>> call(String code) =>
      _repository.verifyEmail(code.trim());
}

class ResendEmailCode {
  const ResendEmailCode(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.resendEmailCode();
}

class RequestPasswordReset {
  const RequestPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.requestPasswordReset(email.trim());
}

class LogOut {
  const LogOut(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}

/// Rouvre la session au démarrage : le profil enregistré d'abord, pour rester
/// utilisable hors ligne, puis celui du serveur s'il répond.
class RestoreSession {
  const RestoreSession(this._repository);
  final AuthRepository _repository;

  Stream<User> call() async* {
    final cached = await _repository.cachedUser();
    if (cached == null) return;
    yield cached;
    if (await _repository.fetchUser() case Success(:final value)) yield value;
  }
}
