import '../../../core/error/result.dart';
import '../../listings/domain/listing.dart';

abstract interface class FavoritesRepository {
  Future<Result<List<ListingSummary>>> all();
  Future<Result<void>> add(String listingId);
  Future<Result<void>> remove(String listingId);
}
