import 'dart:async';

import 'package:get/get.dart';

import '../../../core/widgets/submit_controller.dart';
import '../domain/use_cases.dart';
import '../domain/user.dart';
import 'session_controller.dart';

class LoginController extends SubmitController {
  LoginController(this._logIn, this._session);
  final LogIn _logIn;
  final SessionController _session;

  Future<User?> submit({
    required String email,
    required String password,
  }) async {
    final user = (await run(
      () => _logIn(email: email, password: password),
    ))?.value;
    if (user != null) _session.open(user);
    return user;
  }
}

class RegisterController extends SubmitController {
  RegisterController(this._register, this._session);
  final Register _register;
  final SessionController _session;

  Future<User?> submit({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final user = (await run(
      () => _register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    ))?.value;
    if (user != null) _session.open(user);
    return user;
  }
}

class ForgotPasswordController extends SubmitController {
  ForgotPasswordController(this._request);
  final RequestPasswordReset _request;
  final sent = false.obs;

  Future<void> submit(String email) async {
    sent.value = await run(() => _request(email)) != null;
  }
}

class VerifyEmailController extends SubmitController {
  VerifyEmailController(this._verify, this._resend, this._session);

  /// Le serveur accepte un envoi par minute.
  static const cooldown = 60;

  final VerifyEmail _verify;
  final ResendEmailCode _resend;
  final SessionController _session;
  final secondsLeft = 0.obs;
  final resent = false.obs;
  Timer? _timer;

  String get email => _session.user.value?.email ?? '';

  Future<bool> submit(String code) async {
    resent.value = false;
    final user = (await run(() => _verify(code)))?.value;
    if (user != null) _session.open(user);
    return user != null;
  }

  Future<void> resend() async {
    if (secondsLeft.value > 0) return;
    resent.value = await run(_resend.call) != null;
    if (resent.value) _startCooldown();
  }

  void _startCooldown() {
    secondsLeft.value = cooldown;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (--secondsLeft.value <= 0) timer.cancel();
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
