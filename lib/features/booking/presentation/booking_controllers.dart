import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/error/result.dart';
import '../../../core/media/link_opener.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/submit_controller.dart';
import '../../auth/presentation/session_controller.dart';
import '../../listings/domain/listing.dart';
import '../../listings/domain/listing_repository.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';

/// Choix des dates et prix, jusqu'à l'envoi de la demande.
class ReserveController extends SubmitController {
  ReserveController(this._bookings, this._listings, this.listingId);

  final BookingRepository _bookings;
  final ListingRepository _listings;
  final String listingId;

  final data = Rx<LoadState<(Listing, Availability)>>(const Loading());
  final dates = Rxn<(DateTime, DateTime)>();
  final guests = 1.obs;
  final optionIds = <String>{}.obs;
  final quote = Rxn<LoadState<Quote>>();
  int _quoting = 0;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    data.value = const Loading();
    final (listing, availability) = await (
      _listings.find(listingId),
      _listings.availability(listingId),
    ).wait;
    data.value = switch ((listing, availability)) {
      (Success(value: final l), Success(value: final a)) => Loaded((l, a)),
      (Failed(:final failure), _) ||
      (_, Failed(:final failure)) => LoadFailed(failure),
    };
  }

  void pickDates(DateTime from, DateTime to) {
    dates.value = (from, to);
    refreshQuote();
  }

  void setGuests(int count) {
    guests.value = count;
    refreshQuote();
  }

  void toggleOption(String id, bool chosen) {
    chosen ? optionIds.add(id) : optionIds.remove(id);
    refreshQuote();
  }

  Stay? get _stay => switch (dates.value) {
    (final from, final to) => Stay(
      listingId: listingId,
      checkIn: from,
      checkOut: to,
      guests: guests.value,
      optionIds: {...optionIds},
    ),
    null => null,
  };

  Future<void> refreshQuote() async {
    final stay = _stay;
    if (stay == null) return;
    final current = ++_quoting;
    failure.value = null;
    quote.value = const Loading();
    final result = await _bookings.quote(stay);
    // Une réponse lente ne remplace pas le prix d'un choix plus récent.
    if (current != _quoting) return;
    quote.value = switch (result) {
      Success(:final value) => Loaded(value),
      Failed(:final failure) => LoadFailed(failure),
    };
  }

  Future<Booking?> submit(String message) async {
    final stay = _stay;
    final price = quote.value;
    if (stay == null || price is! Loaded<Quote>) return null;
    final text = message.trim();
    final sent = await run(
      () => _bookings.request(
        stay,
        expectedTotal: price.value.total,
        message: text.isEmpty ? null : text,
      ),
    );
    return sent?.value;
  }
}

/// Une réservation, vue par le client ou par l'hôte.
class BookingController extends SubmitController with WidgetsBindingObserver {
  BookingController(this._bookings, this._links, this.id);

  /// Un paiement mobile se valide sur le téléphone, parfois après le retour.
  static const checkEvery = Duration(seconds: 5);
  static const maxChecks = 12;

  final BookingRepository _bookings;
  final LinkOpener _links;
  final String id;

  final booking = Rx<LoadState<Booking>>(const Loading());

  /// Le client est revenu de la page de paiement ; le serveur vérifie.
  final checking = false.obs;
  final linkFailed = false.obs;
  bool _paying = false;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  Future<void> load() async {
    booking.value = const Loading();
    _show(await _bookings.find(id));
  }

  /// Sans effacer l'écran si le réseau manque.
  Future<void> reload() async {
    final result = await _bookings.find(id);
    if (result is Success<Booking>) _show(result);
  }

  Future<void> pay() async {
    linkFailed.value = false;
    final page = await run(() => _bookings.startPayment(id));
    if (page == null) return reload();
    _paying = await _links.openPayment(page.value);
    linkFailed.value = !_paying;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _paying) {
      _paying = false;
      checkPayment();
    }
  }

  Future<void> checkPayment() async {
    _timer?.cancel();
    checking.value = true;
    await _check(1);
  }

  Future<void> _check(int attempt) async {
    final result = await _bookings.checkPayment(id);
    if (isClosed) return;
    if (result is Success<Booking>) _show(result);
    final waiting = result is! Success<Booking> || result.value.canPay;
    if (waiting && attempt < maxChecks) {
      _timer = Timer(checkEvery, () => _check(attempt + 1));
    } else {
      checking.value = false;
    }
  }

  Future<void> withdraw() => _act(() => _bookings.withdraw(id));

  Future<void> accept() => _act(() => _bookings.accept(id));

  Future<void> reject(String reason) =>
      _act(() => _bookings.reject(id, reason: reason.isEmpty ? null : reason));

  /// Rend `true` si le signalement est parti.
  Future<bool> report(String reason, String description) async =>
      await run(
        () => _bookings.report(id, reason: reason, description: description),
      ) !=
      null;

  Future<void> openReceipt() async {
    linkFailed.value = false;
    final file = await run(() => _bookings.receipt(id));
    if (file != null) linkFailed.value = !await _links.openDocument(file.value);
  }

  Future<void> _act(Future<Result<Booking>> Function() request) async {
    final done = await run(request);
    done == null ? await reload() : _show(done);
  }

  void _show(Result<Booking> result) => booking.value = switch (result) {
    Success(:final value) => Loaded(value),
    Failed(:final failure) => LoadFailed(failure),
  };

  @override
  void onClose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}

/// Liste de séjours, page par page.
abstract class BookingListController extends GetxController {
  final bookings = Rx<LoadState<BookingPage>>(const Loading());
  final loadingMore = false.obs;
  int _page = 1;
  int _request = 0;

  Future<Result<BookingPage>> fetch(int page);

  Future<void> load() async {
    final current = ++_request;
    final result = await fetch(1);
    if (current != _request) return;
    _page = 1;
    bookings.value = switch (result) {
      Success(:final value) => Loaded(value),
      Failed(:final failure) => LoadFailed(failure),
    };
  }

  Future<void> retry() {
    bookings.value = const Loading();
    return load();
  }

  Future<void> loadMore() async {
    final shown = bookings.value;
    if (shown is! Loaded<BookingPage> || loadingMore.value) return;
    final current = _request;
    loadingMore.value = true;
    final result = await fetch(_page + 1);
    loadingMore.value = false;
    if (current != _request) return;
    if (result case Success(:final value)) {
      _page++;
      bookings.value = Loaded(
        BookingPage([
          ...shown.value.items,
          ...value.items,
        ], hasMore: value.hasMore),
      );
    }
  }
}

/// Séjours du client ; suit la connexion et la déconnexion.
class TripsController extends BookingListController {
  TripsController(this._repository, this._session);

  final BookingRepository _repository;
  final SessionController _session;
  late final Worker _worker;

  /// L'onglet a été ouvert au moins une fois.
  final opened = false.obs;

  @override
  void onInit() {
    super.onInit();
    _worker = ever(_session.user, (_) {
      bookings.value = const Loading();
      if (opened.value) show();
    });
  }

  /// Rien n'est demandé au serveur tant que l'onglet n'a pas été ouvert.
  void show() {
    opened.value = true;
    if (_session.user.value?.emailVerified ?? false) load();
  }

  @override
  Future<Result<BookingPage>> fetch(int page) => _repository.mine(page: page);

  @override
  void onClose() {
    _worker.dispose();
    super.onClose();
  }
}

class HostBookingsController extends BookingListController {
  HostBookingsController(this._repository);

  final BookingRepository _repository;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  Future<Result<BookingPage>> fetch(int page) =>
      _repository.received(page: page);
}
