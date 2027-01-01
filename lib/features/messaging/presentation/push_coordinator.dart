import 'dart:async';

import 'package:get/get.dart';

import '../../../core/push/push_service.dart';
import '../../../core/routing/routes.dart';
import '../../auth/presentation/session_controller.dart';
import 'messaging_controllers.dart';

/// Inscrit le téléphone, et ouvre ce que désigne une notification.
class PushCoordinator extends GetxService {
  PushCoordinator(this._push, this._devices, this._session);

  final PushService _push;
  final DeviceRegistry _devices;
  final SessionController _session;
  final _subscriptions = <StreamSubscription<void>>[];
  late final Worker _worker;
  String? _token;

  @override
  void onInit() {
    super.onInit();
    _session.beforeLogOut = _forget;
    _worker = ever(_session.user, (_) => _register());
    _subscriptions.addAll([
      _push.tokenChanges().listen((token) => _save(token)),
      _push.opened().listen(open),
      _push.received().listen(_show),
    ]);
  }

  Future<void> _register() async {
    if (!(_session.user.value?.emailVerified ?? false)) return;
    final token = await _push.token();
    if (token != null) await _save(token);
  }

  Future<void> _save(String token) async {
    if (!(_session.user.value?.emailVerified ?? false)) return;
    _token = token;
    await _devices.register(token, _push.platform);
  }

  Future<void> _forget() async {
    if (_token case final token?) await _devices.unregister(token);
    _token = null;
  }

  void open(PushTarget target) {
    if (target.type == 'booking') {
      Get.toNamed<void>(Routes.booking, arguments: target.id);
    } else if (target.type == 'message') {
      Get.toNamed<void>(
        Routes.conversation,
        arguments: (id: target.id, title: null, unlocked: null),
      );
    }
  }

  void _show(PushNotice notice) {
    Get.find<ConversationListController>().reload();
    // La conversation ouverte s'actualise déjà toute seule.
    if (notice.target?.type == 'message' &&
        Get.currentRoute == Routes.conversation) {
      return;
    }
    Get.snackbar(
      notice.title,
      notice.body,
      onTap: (_) {
        if (notice.target case final target?) open(target);
      },
    );
  }

  @override
  void onClose() {
    _worker.dispose();
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.onClose();
  }
}
