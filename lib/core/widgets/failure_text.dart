import '../../l10n/app_localizations.dart';
import '../error/failure.dart';

String failureText(AppLocalizations l10n, Failure failure) => switch (failure) {
  NetworkFailure() => l10n.errorNetwork,
  SessionExpiredFailure() => l10n.errorSession,
  ForbiddenFailure(code: 'account_suspended') => l10n.errorSuspended,
  ForbiddenFailure(code: 'email_not_verified') => l10n.errorEmailNotVerified,
  PaymentUnavailableFailure() => l10n.errorPayment,
  StorageFailure() => l10n.errorStorage,
  NotFoundFailure() => l10n.errorNotFound,
  ConflictFailure(:final code) => switch (code) {
    'listing_has_bookings' => l10n.errorListingHasBookings,
    'own_listing' => l10n.errorOwnListing,
    'too_many_requests_pending' => l10n.errorTooManyPending,
    'price_changed' => l10n.errorPriceChanged,
    'booking_state_changed' => l10n.errorBookingChanged,
    'listing_incomplete' => l10n.errorListingIncomplete,
    'verification_required' => l10n.errorVerificationRequired,
    _ => l10n.errorConflict,
  },
  TooManyRequestsFailure() => l10n.errorTooMany,
  ValidationFailure(:final fields) when fields.isNotEmpty =>
    fields.values.first,
  ForbiddenFailure() ||
  ValidationFailure() ||
  ServerFailure() => l10n.errorServer,
};
