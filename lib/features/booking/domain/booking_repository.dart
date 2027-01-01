import '../../../core/error/result.dart';
import 'booking.dart';

abstract interface class BookingRepository {
  Future<Result<Quote>> quote(Stay stay);

  /// `expectedTotal` : le prix accepté. Le serveur refuse s'il a changé.
  Future<Result<Booking>> request(
    Stay stay, {
    required int expectedTotal,
    String? message,
  });

  Future<Result<BookingPage>> mine({int page = 1});

  Future<Result<Booking>> find(String id);

  Future<Result<Booking>> withdraw(String id);

  /// Adresse de la page de paiement du prestataire.
  Future<Result<Uri>> startPayment(String id);

  /// Demande au serveur de vérifier le paiement auprès du prestataire.
  Future<Result<Booking>> checkPayment(String id);

  Future<Result<Uri>> receipt(String id);

  /// Litige, suivi par l'équipe au back-office.
  Future<Result<void>> report(
    String id, {
    required String reason,
    required String description,
  });

  Future<Result<BookingPage>> received({int page = 1});

  Future<Result<Booking>> accept(String id);

  Future<Result<Booking>> reject(String id, {String? reason});
}
