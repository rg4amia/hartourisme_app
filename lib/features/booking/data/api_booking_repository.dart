import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';
import 'booking_dto.dart';

class ApiBookingRepository implements BookingRepository {
  ApiBookingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<Quote>> quote(Stay stay) => _api.send(
    'POST',
    'quotes',
    anonymous: true,
    data: stayJson(stay),
    parse: quoteFrom,
  );

  @override
  Future<Result<Booking>> request(
    Stay stay, {
    required int expectedTotal,
    String? message,
  }) => _api.send(
    'POST',
    'bookings',
    data: {
      ...stayJson(stay),
      'expected_total': expectedTotal,
      'special_requests': ?message,
    },
    parse: bookingFrom,
  );

  @override
  Future<Result<BookingPage>> mine({int page = 1}) =>
      _api.send('GET', 'bookings', query: {'page': page}, parse: bookingPage);

  @override
  Future<Result<Booking>> find(String id) =>
      _api.send('GET', 'bookings/$id', parse: bookingFrom);

  @override
  Future<Result<Booking>> withdraw(String id) =>
      _api.send('POST', 'bookings/$id/cancel', parse: bookingFrom);

  @override
  Future<Result<Uri>> startPayment(String id) => _api.send(
    'POST',
    'bookings/$id/payments',
    parse: linkFrom('authorization_url'),
  );

  @override
  Future<Result<Booking>> checkPayment(String id) =>
      _api.send('POST', 'bookings/$id/payments/refresh', parse: bookingFrom);

  @override
  Future<Result<Uri>> receipt(String id) =>
      _api.send('GET', 'bookings/$id/receipt', parse: linkFrom('url'));

  @override
  Future<Result<BookingPage>> received({int page = 1}) => _api.send(
    'GET',
    'host/bookings',
    query: {'page': page},
    parse: bookingPage,
  );

  @override
  Future<Result<Booking>> accept(String id) =>
      _api.send('POST', 'host/bookings/$id/accept', parse: bookingFrom);

  @override
  Future<Result<Booking>> reject(String id, {String? reason}) => _api.send(
    'POST',
    'host/bookings/$id/reject',
    data: {'reason': ?reason},
    parse: bookingFrom,
  );

  @override
  Future<Result<void>> report(
    String id, {
    required String reason,
    required String description,
  }) => _api.send<void>(
    'POST',
    'bookings/$id/reports',
    data: {'reason': reason, 'description': description},
    parse: (_) {},
  );
}
