import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/widgets/load_state.dart';
import '../domain/tour.dart';
import '../domain/virtual_tour_repository.dart';

/// Affiche une pièce : l'aperçu tout de suite, puis des images plus nettes tant
/// que le réseau et le téléphone suivent.
class RoomImageController extends GetxController {
  RoomImageController(this.repository);

  /// Au-delà, on propose les photos.
  static const slowAfter = Duration(seconds: 8);

  /// 500 Ko en moins de 3 s : la version 4096 px arrivera en moins de 10 s.
  static const fastEnough = Duration(seconds: 3);

  final VirtualTourRepository repository;

  final room = Rxn<TourRoom>();
  final image = Rxn<ui.Image>();
  final failure = Rxn<Failure>();

  /// Connexion lente, ou téléphone qui peine à afficher la visite.
  final slow = false.obs;
  bool _deviceIsSlow = false;
  Timer? _timer;
  int _opening = 0;

  Future<void> open(TourRoom value) async {
    final current = ++_opening;
    _replaceImage(null);
    room.value = value;
    failure.value = null;
    slow.value = _deviceIsSlow;
    _timer?.cancel();
    _timer = Timer(slowAfter, () => slow.value = true);

    final shown = await _show(value.previewUrl, current);
    if (current != _opening) return;
    _timer?.cancel();
    if (!shown) return;

    final watch = Stopwatch()..start();
    if (!await _show(value.standardUrl, current)) return;
    if (watch.elapsed > fastEnough || _deviceIsSlow) return;
    await _show(value.highUrl, current);
  }

  void retry() {
    if (room.value case final value?) open(value);
  }

  void reportSlowDevice() {
    _deviceIsSlow = true;
    slow.value = true;
  }

  Future<bool> _show(String url, int current) async {
    final result = await repository.image(url);
    if (current != _opening) return false;
    switch (result) {
      case Failed(failure: final reason):
        // Une version plus nette qui manque ne gêne pas la visite.
        if (image.value == null) failure.value = reason;
        return false;
      case Success(value: final path):
        final ui.Image decoded;
        try {
          decoded = await decode(path);
        } on Exception {
          if (image.value == null) failure.value = const ServerFailure();
          return false;
        }
        if (current != _opening) {
          decoded.dispose();
          return false;
        }
        _replaceImage(decoded);
        return true;
    }
  }

  Future<ui.Image> decode(String path) async {
    final codec = await ui.instantiateImageCodecFromBuffer(
      await ui.ImmutableBuffer.fromFilePath(path),
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  void _replaceImage(ui.Image? next) {
    final previous = image.value;
    image.value = next;
    // L'ancienne image sert encore à la trame en cours.
    if (previous != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void onClose() {
    _opening++;
    _timer?.cancel();
    _replaceImage(null);
    super.onClose();
  }
}

class TourController extends RoomImageController {
  TourController(super.repository, this.listingId);

  final String listingId;
  final rooms = Rx<LoadState<List<TourRoom>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    rooms.value = const Loading();
    switch (await repository.rooms(listingId)) {
      case Success(:final value) when value.isEmpty:
        rooms.value = const LoadFailed(NotFoundFailure());
      case Success(:final value):
        rooms.value = Loaded(value);
        await enter(value.first);
      case Failed(:final failure):
        rooms.value = LoadFailed(failure);
    }
  }

  TourRoom? byId(String id) => switch (rooms.value) {
    Loaded(:final value) => value.firstWhereOrNull((room) => room.id == id),
    _ => null,
  };

  Future<void> enter(TourRoom value) async {
    await open(value);
    if (room.value?.id != value.id || image.value == null) return;
    // Les pièces voisines s'ouvriront sans attente.
    for (final link in value.links) {
      if (byId(link.roomId) case final next?) {
        unawaited(repository.image(next.previewUrl));
      }
    }
  }
}
