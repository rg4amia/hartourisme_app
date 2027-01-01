import '../domain/booking.dart';

String dayText(DateTime day) =>
    '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';

Map<String, dynamic> stayJson(Stay stay) => {
  'listing_id': stay.listingId,
  'check_in_date': dayText(stay.checkIn),
  'check_out_date': dayText(stay.checkOut),
  'guests_count': stay.guests,
  'option_selections': [
    for (final id in stay.optionIds) {'option_id': id, 'quantity': 1},
  ],
};

Quote quoteFrom(Map<String, dynamic> body) {
  final json = body['data'] as Map<String, dynamic>;
  return Quote(
    nights: json['nights'] as int,
    subtotal: json['subtotal'] as int,
    cleaningFee: json['cleaning_fee'] as int,
    optionsTotal: json['options_total'] as int,
    total: json['total_amount'] as int,
    deposit: json['deposit_amount'] as int,
    balance: json['balance_due'] as int,
    securityDeposit: json['security_deposit'] as int,
    instantBook: json['instant_book'] as bool,
    cancellationLabel: json['cancellation_policy_label'] as String?,
    options: [
      for (final option in json['options'] as List)
        QuoteOption(
          id: option['id'] as String,
          name: option['name'] as String,
          pricingMode: option['pricing_mode'] as String,
          unitAmount: option['unit_amount'] as int,
          isRequired: option['is_required'] as bool,
        ),
    ],
  );
}

Booking bookingFrom(Map<String, dynamic> body) =>
    _booking(body['data'] as Map<String, dynamic>);

BookingPage bookingPage(Map<String, dynamic> body) {
  final meta = body['meta'] as Map<String, dynamic>;
  return BookingPage([
    for (final item in body['data'] as List)
      _booking(item as Map<String, dynamic>),
  ], hasMore: (meta['current_page'] as int) < (meta['last_page'] as int));
}

Uri Function(Map<String, dynamic> body) linkFrom(String field) =>
    (body) => Uri.parse((body['data'] as Map)[field] as String);

Booking _booking(Map<String, dynamic> json) {
  final listing = json['property'] as Map<String, dynamic>;
  final deadline = json['expires_at'] as String?;
  return Booking(
    id: json['id'] as String,
    viewerIsGuest: json['viewer_role'] == 'guest',
    status: switch (json['status'] as String) {
      'pending_approval' => BookingStatus.pendingApproval,
      'pending_payment' => BookingStatus.pendingPayment,
      'pending' => BookingStatus.paidAwaitingHost,
      'confirmed' => BookingStatus.confirmed,
      'completed' => BookingStatus.completed,
      'expired' => BookingStatus.expired,
      _ => BookingStatus.cancelled,
    },
    isPaid: json['payment_status'] == 'paid',
    checkIn: DateTime.parse(json['check_in_date'] as String),
    checkOut: DateTime.parse(json['check_out_date'] as String),
    nights: json['nights'] as int,
    guests: json['guests_count'] as int,
    guestFirstName: json['guest_first_name'] as String?,
    specialRequests: json['special_requests'] as String?,
    expiresAt: deadline == null ? null : DateTime.parse(deadline).toLocal(),
    refundPending: json['refund_pending'] as bool,
    subtotal: json['subtotal'] as int,
    cleaningFee: json['cleaning_fee'] as int,
    optionsTotal: json['options_total'] as int,
    total: json['total_amount'] as int,
    deposit: json['deposit_amount'] as int,
    balance: json['balance_due'] as int,
    listingTitle: listing['title'] as String? ?? '',
    city: listing['city'] as String?,
    streetAddress: listing['street_address'] as String?,
    photoUrl: listing['photo_url'] as String?,
    canReview: json['can_review'] as bool? ?? false,
  );
}
