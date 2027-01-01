import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/widgets/load_state.dart';
import '../../auth/presentation/session_controller.dart';
import '../../listings/domain/listing.dart';
import '../domain/favorites_repository.dart';

/// Favoris du compte connecté, partagés par les fiches et la liste.
class FavoritesController extends GetxController {
  FavoritesController(this._repository, this._session);

  final FavoritesRepository _repository;
  final SessionController _session;
  late final Worker _worker;

  final ids = <String>{}.obs;
  final items = Rx<LoadState<List<ListingSummary>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    _worker = ever(_session.user, (_) {
      ids.clear();
      items.value = const Loading();
      load();
    });
  }

  Future<void> load() async {
    if (!(_session.user.value?.emailVerified ?? false)) return;
    switch (await _repository.all()) {
      case Success(:final value):
        ids.assignAll(value.map((listing) => listing.id));
        items.value = Loaded(value);
      case Failed(:final failure):
        if (items.value is! Loaded) items.value = LoadFailed(failure);
    }
  }

  /// Le cœur change tout de suite, et revient si le serveur refuse.
  Future<bool> toggle(String listingId) async {
    final add = !ids.contains(listingId);
    add ? ids.add(listingId) : ids.remove(listingId);
    final result = add
        ? await _repository.add(listingId)
        : await _repository.remove(listingId);
    if (result is Failed) {
      add ? ids.remove(listingId) : ids.add(listingId);
      return false;
    }
    await load();
    return true;
  }

  @override
  void onClose() {
    _worker.dispose();
    super.onClose();
  }
}
