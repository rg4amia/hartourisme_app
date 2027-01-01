import '../../../core/error/result.dart';
import 'review.dart';

abstract interface class ReviewRepository {
  Future<Result<List<Review>>> forListing(String listingId);

  Future<Result<void>> publish(
    String bookingId, {
    required int rating,
    required String comment,
  });
}
