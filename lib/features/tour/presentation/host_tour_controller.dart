import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/media/photo_picker.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/submit_controller.dart';
import '../domain/tour.dart';
import '../domain/virtual_tour_repository.dart';

class HostTourController extends SubmitController {
  HostTourController(
    this._repository,
    this.viewer,
    this._picker,
    this.listingId,
  );

  final HostTourRepository _repository;
  final VirtualTourRepository viewer;
  final PhotoPicker _picker;
  final String listingId;

  final rooms = Rx<LoadState<List<TourRoom>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  List<TourRoom> get current => switch (rooms.value) {
    Loaded(:final value) => value,
    _ => const [],
  };

  Future<void> load() async {
    rooms.value = const Loading();
    rooms.value = switch (await _repository.hostRooms(listingId)) {
      Success(:final value) => Loaded(value),
      Failed(:final failure) => LoadFailed(failure),
    };
  }

  Future<String?> pickPanorama() => _picker.panorama();

  Future<bool> add({
    required String name,
    required DateTime capturedOn,
    required String path,
  }) => _update(
    () => _repository.addRoom(
      listingId,
      name: name,
      capturedOn: capturedOn,
      path: path,
    ),
  );

  Future<bool> move(TourRoom room, double x, double y) => _update(
    () => _repository.moveRoom(listingId, room.id, planX: x, planY: y),
  );

  Future<bool> setLinks(TourRoom room, List<TourLink> links) =>
      _update(() => _repository.setLinks(listingId, room.id, links));

  Future<bool> delete(TourRoom room) =>
      _update(() => _repository.deleteRoom(listingId, room.id));

  Future<bool> _update(
    Future<Result<List<TourRoom>>> Function() request,
  ) async {
    final value = (await run(request))?.value;
    if (value != null) rooms.value = Loaded(value);
    return value != null;
  }
}
