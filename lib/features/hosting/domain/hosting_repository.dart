import '../../../core/error/result.dart';
import 'host_listing.dart';

abstract interface class HostingRepository {
  Future<Result<List<HostListing>>> listings();

  Future<Result<HostListing>> find(String id);

  Future<Result<HostListing>> create({
    required String title,
    required String propertyType,
    required String roomType,
  });

  Future<Result<HostListing>> save(String id, ListingSection section);

  Future<Result<HostListing>> setActive(String id, {required bool active});

  Future<Result<HostListing>> submit(String id);

  Future<Result<void>> delete(String id);

  Future<Result<HostListing>> addPhoto(String id, String path);

  Future<Result<HostListing>> orderPhotos(String id, List<String> photoIds);

  Future<Result<HostListing>> deletePhoto(String id, String photoId);
}
