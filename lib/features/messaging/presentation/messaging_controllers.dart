import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/submit_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/conversation.dart';
import '../domain/messaging_repository.dart';

class ConversationListController extends GetxController {
  ConversationListController(this._repository, this._session);

  final MessagingRepository _repository;
  final SessionController _session;
  late final Worker _worker;

  final items = Rx<LoadState<List<Conversation>>>(const Loading());

  /// Rien n'est demandé au serveur tant que l'onglet n'a pas été ouvert.
  final opened = false.obs;

  @override
  void onInit() {
    super.onInit();
    _worker = ever(_session.user, (_) {
      items.value = const Loading();
      if (opened.value) show();
    });
  }

  Future<void> show() async {
    opened.value = true;
    if (!(_session.user.value?.emailVerified ?? false)) return;
    final result = await _repository.conversations();
    switch (result) {
      case Success(:final value):
        items.value = Loaded(value);
      case Failed(:final failure):
        // La liste déjà affichée reste visible sans réseau.
        if (items.value is! Loaded) items.value = LoadFailed(failure);
    }
  }

  Future<void> retry() {
    items.value = const Loading();
    return show();
  }

  Future<void> reload() async {
    if (opened.value) await show();
  }

  @override
  void onClose() {
    _worker.dispose();
    super.onClose();
  }
}

/// Un fil ouvert, actualisé tant qu'il est à l'écran.
class ConversationController extends SubmitController
    with WidgetsBindingObserver {
  ConversationController(this._repository, this.id);

  static const refreshEvery = Duration(seconds: 10);

  final MessagingRepository _repository;
  final String id;
  final messages = Rx<LoadState<List<Message>>>(const Loading());
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    refreshMessages();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(refreshEvery, (_) => refreshMessages());
  }

  Future<void> refreshMessages() async {
    final result = await _repository.messages(id);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        messages.value = Loaded(value);
      case Failed(:final failure):
        if (messages.value is! Loaded) messages.value = LoadFailed(failure);
    }
  }

  Future<bool> send(String body) async {
    final text = body.trim();
    if (text.isEmpty) return false;
    final sent = await run(() => _repository.send(id, text));
    if (sent == null) return false;
    await refreshMessages();
    return true;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshMessages();
      _start();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
