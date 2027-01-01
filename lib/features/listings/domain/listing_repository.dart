import '../../../core/error/result.dart';
import 'listing.dart';
import 'search_filters.dart';

abstract interface class ListingRepository {
  Future<Result<ListingPage>> search(SearchFilters filters, {int page = 1});

  Future<Result<Listing>> find(String id);

  Future<Result<Availability>> availability(String id);

  Future<Result<ListingOptions>> options();
}
