enum BookingStatus {
  pendingApproval,
  pendingPayment,

  /// Réservation du site, payée avant l'accord de l'hôte.
  paidAwaitingHost,
  confirmed,
  completed,
  cancelled,
  expired,
}

/// Séjour demandé. L'arrivée et le départ sont des jours, sans heure.
class Stay {
  const Stay({
    required this.listingId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    this.optionIds = const {},
  });

  final String listingId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final Set<String> optionIds;
}

class QuoteOption {
  const QuoteOption({
    required this.id,
    required this.name,
    required this.pricingMode,
    required this.unitAmount,
    required this.isRequired,
  });

  final String id;
  final String name;
  final String pricingMode;
  final int unitAmount;
  final bool isRequired;
}

/// Prix calculé par le serveur. L'application ne calcule aucun montant.
class Quote {
  const Quote({
    required this.nights,
    required this.subtotal,
    required this.cleaningFee,
    required this.optionsTotal,
    required this.total,
    required this.deposit,
    required this.balance,
    required this.securityDeposit,
    required this.instantBook,
    required this.cancellationLabel,
    required this.options,
  });

  final int nights;
  final int subtotal;
  final int cleaningFee;
  final int optionsTotal;
  final int total;
  final int deposit;
  final int balance;
  final int securityDeposit;
  final bool instantBook;
  final String? cancellationLabel;
  final List<QuoteOption> options;
}

class Booking {
  const Booking({
    required this.id,
    required this.viewerIsGuest,
    required this.status,
    required this.isPaid,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.guests,
    required this.guestFirstName,
    required this.specialRequests,
    required this.expiresAt,
    required this.refundPending,
    required this.subtotal,
    required this.cleaningFee,
    required this.optionsTotal,
    required this.total,
    required this.deposit,
    required this.balance,
    required this.listingTitle,
    required this.city,
    required this.streetAddress,
    required this.photoUrl,
    this.canReview = false,
  });

  final String id;
  final bool viewerIsGuest;
  final BookingStatus status;
  final bool isPaid;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int guests;
  final String? guestFirstName;
  final String? specialRequests;

  /// Limite de réponse de l'hôte, ou de paiement.
  final DateTime? expiresAt;
  final bool refundPending;
  final int subtotal;
  final int cleaningFee;
  final int optionsTotal;
  final int total;
  final int deposit;
  final int balance;
  final String listingTitle;
  final String? city;

  /// Connue après confirmation seulement.
  final String? streetAddress;
  final String? photoUrl;

  /// Décidé par le serveur : séjour passé, sans avis.
  final bool canReview;

  bool get canPay => viewerIsGuest && status == BookingStatus.pendingPayment;

  bool get canWithdraw =>
      viewerIsGuest &&
      (status == BookingStatus.pendingPayment ||
          status == BookingStatus.pendingApproval);

  bool get needsHostReply =>
      !viewerIsGuest && status == BookingStatus.pendingApproval;
}

class BookingPage {
  const BookingPage(this.items, {required this.hasMore});
  final List<Booking> items;
  final bool hasMore;
}

/// Jours que le calendrier laisse choisir. Un départ peut tomber le jour où un
/// autre client arrive.
bool canPickDay(
  DateTime day,
  DateTime? start,
  DateTime? end,
  Set<DateTime> unavailableNights,
) {
  if (!unavailableNights.contains(day)) return true;
  if (start == null || end != null || !day.isAfter(start)) return false;
  return nightsAreFree(start, day, unavailableNights);
}

bool nightsAreFree(DateTime from, DateTime to, Set<DateTime> unavailable) {
  for (
    var night = from;
    night.isBefore(to);
    night = DateTime(night.year, night.month, night.day + 1)
  ) {
    if (unavailable.contains(night)) return false;
  }
  return true;
}
