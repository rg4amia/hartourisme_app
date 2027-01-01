import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/review.dart';
import '../domain/review_repository.dart';

class ApiReviewRepository implements ReviewRepository {
  ApiReviewRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<Review>>> forListing(String listingId) => _api.send(
    'GET',
    'listings/$listingId/reviews',
    parse: (body) => [
      for (final item in body['data'] as List)
        Review(
          authorName: (item as Map)['author_first_name'] as String? ?? '',
          rating: item['rating'] as int,
          comment: item['comment'] as String? ?? '',
          publishedOn: DateTime.tryParse(item['published_on'] as String? ?? ''),
        ),
    ],
  );

  @override
  Future<Result<void>> publish(
    String bookingId, {
    required int rating,
    required String comment,
  }) => _api.send<void>(
    'POST',
    'bookings/$bookingId/review',
    data: {'overall_rating': rating, 'comment': comment},
    parse: (_) {},
  );
}
