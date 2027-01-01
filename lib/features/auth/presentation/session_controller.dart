import 'dart:async';

import 'package:get/get.dart';

import '../domain/auth_repository.dart';
import '../domain/use_cases.dart';
import '../domain/user.dart';

/// Compte connecté, partagé par toute l'application. `null` : visiteur.
class SessionController extends GetxController {
  SessionController(AuthRepository repository)
    : _restore = RestoreSession(repository),
      _logOut = LogOut(repository),
      _sessionExpired = repository.sessionExpired;

  final RestoreSession _restore;
  final LogOut _logOut;
  final Stream<void> _sessionExpired;
  StreamSubscription<void>? _expirySubscription;
  StreamSubscription<User>? _restoreSubscription;

  final user = Rxn<User>();
  final loggingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    _expirySubscription = _sessionExpired.listen((_) => user.value = null);
    _restoreSubscription = _restore().listen((value) => user.value = value);
  }

  void open(User value) {
    // Une restauration encore en cours ne doit pas écraser ce compte.
    _restoreSubscription?.cancel();
    user.value = value;
  }

  /// Ce qui doit partir tant que la session est encore ouverte.
  Future<void> Function()? beforeLogOut;

  Future<void> logOut() async {
    loggingOut.value = true;
    _restoreSubscription?.cancel();
    await beforeLogOut?.call();
    await _logOut();
    user.value = null;
    loggingOut.value = false;
  }

  @override
  void onClose() {
    _expirySubscription?.cancel();
    _restoreSubscription?.cancel();
    super.onClose();
  }
}
