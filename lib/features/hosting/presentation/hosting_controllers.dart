import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/media/photo_picker.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/submit_controller.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';
import '../../listings/domain/listing.dart';
import '../../listings/domain/listing_repository.dart';
import '../domain/host_listing.dart';
import '../domain/hosting_repository.dart';

class HostListingsController extends GetxController {
  HostListingsController(this._repository);

  final HostingRepository _repository;
  final listings = Rx<LoadState<List<HostListing>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    listings.value = switch (await _repository.listings()) {
      Success(:final value) => Loaded(value),
      Failed(:final failure) => LoadFailed(failure),
    };
  }

  Future<void> retry() {
    listings.value = const Loading();
    return load();
  }
}

/// Crée puis modifie une annonce. Chaque section est enregistrée à part : une
/// coupure ne fait perdre que la section ouverte.
class HostListingController extends SubmitController {
  HostListingController(
    this._repository,
    this._catalog,
    this._picker,
    this._id,
  );

  final HostingRepository _repository;
  final ListingRepository _catalog;
  final PhotoPicker _picker;
  String? _id;

  /// `null` tant que l'annonce n'est pas créée.
  final listing = Rxn<HostListing>();
  final options = Rxn<ListingOptions>();
  final loadFailure = Rxn<Failure>();

  /// Photos choisies que le serveur n'a pas encore reçues.
  final waitingPhotos = <String>[].obs;

  bool get isReady => options.value != null && (_id == null || _hasListing);
  bool get _hasListing => listing.value != null;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loadFailure.value = null;
    final id = _id;
    await Future.wait([
      if (options.value == null)
        _catalog.options().then((result) => _keep(result, options.call)),
      if (id != null && !_hasListing)
        _repository.find(id).then((result) => _keep(result, listing.call)),
    ]);
  }

  void _keep<T>(Result<T> result, void Function(T value) store) {
    switch (result) {
      case Success<T>(:final value):
        store(value);
      case Failed<T>(:final failure):
        loadFailure.value = failure;
    }
  }

  Future<bool> create({
    required String title,
    required String propertyType,
    required String roomType,
  }) async {
    final created = await _update(
      () => _repository.create(
        title: title,
        propertyType: propertyType,
        roomType: roomType,
      ),
    );
    if (created) _id = listing.value!.id;
    return created;
  }

  /// Modifier la visite peut renvoyer l'annonce en validation.
  Future<void> refreshListing() => _update(() => _repository.find(_id!));

  Future<bool> save(ListingSection section) =>
      _update(() => _repository.save(_id!, section));

  Future<bool> setActive({required bool active}) =>
      _update(() => _repository.setActive(_id!, active: active));

  Future<bool> submit() => _update(() => _repository.submit(_id!));

  Future<bool> delete() async =>
      await run(() => _repository.delete(_id!)) != null;

  Future<bool> makeMain(ListingPhoto photo) => _update(
    () => _repository.orderPhotos(_id!, [
      photo.id,
      for (final other in listing.value!.photos)
        if (other.id != photo.id) other.id,
    ]),
  );

  Future<bool> deletePhoto(ListingPhoto photo) =>
      _update(() => _repository.deletePhoto(_id!, photo.id));

  Future<void> pickPhotos({required bool camera}) async {
    if (busy.value) return;
    final room =
        HostListing.maxPhotos -
        listing.value!.photos.length -
        waitingPhotos.length;
    if (room <= 0) return;
    waitingPhotos.addAll(
      camera
          ? [?await _picker.fromCamera()]
          : await _picker.fromGallery(limit: room),
    );
    await sendPhotos();
  }

  /// S'arrête au premier échec ; les photos restantes peuvent être relancées.
  Future<void> sendPhotos() async {
    while (waitingPhotos.isNotEmpty) {
      final path = waitingPhotos.first;
      if (!await _update(() => _repository.addPhoto(_id!, path))) return;
      waitingPhotos.remove(path);
    }
  }

  void dropWaitingPhotos() {
    waitingPhotos.clear();
    failure.value = null;
  }

  Future<bool> _update(Future<Result<HostListing>> Function() request) async {
    final value = (await run(request))?.value;
    if (value != null) listing.value = value;
    return value != null;
  }
}

class HostVerificationController extends SubmitController {
  HostVerificationController(this._repository, this._session, this._picker);

  final AuthRepository _repository;
  final SessionController _session;
  final PhotoPicker _picker;

  final idDocument = RxnString();
  final proofOfAddress = RxnString();

  String? get status => _session.user.value?.hostVerification;

  Future<void> pick(RxnString target, {required bool camera}) async {
    final path = camera
        ? await _picker.fromCamera()
        : (await _picker.fromGallery(limit: 1)).firstOrNull;
    if (path == null) return;
    target.value = path;
    failure.value = null;
  }

  Future<bool> submit(String idNumber) async {
    final user = (await run(
      () => _repository.sendHostDocuments(
        idNumber: idNumber.trim(),
        idDocumentPath: idDocument.value!,
        proofOfAddressPath: proofOfAddress.value!,
      ),
    ))?.value;
    if (user != null) _session.open(user);
    return user != null;
  }
}
