import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/network/api_client.dart';
import 'package:hartourisme_app/core/network/token_store.dart';
import 'package:hartourisme_app/core/routing/routes.dart';
import 'package:hartourisme_app/features/auth/domain/user.dart';
import 'package:hartourisme_app/features/booking/data/api_booking_repository.dart';
import 'package:hartourisme_app/features/booking/domain/booking.dart';
import 'package:hartourisme_app/features/booking/presentation/booking_controllers.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fakes.dart';

Booking booking(
  BookingStatus status, {
  bool guest = true,
  bool refund = false,
  bool canReview = false,
}) => Booking(
  canReview: canReview,
  id: 'b1',
  viewerIsGuest: guest,
  status: status,
  isPaid: status == BookingStatus.confirmed,
  checkIn: DateTime(2027, 1, 15),
  checkOut: DateTime(2027, 1, 18),
  nights: 3,
  guests: 2,
  guestFirstName: 'Awa',
  specialRequests: null,
  expiresAt: DateTime(2027, 1, 11, 14, 30),
  refundPending: refund,
  subtotal: 135000,
  cleaningFee: 5000,
  optionsTotal: 0,
  total: 140000,
  deposit: 21000,
  balance: 119000,
  listingTitle: 'Villa Cocody',
  city: 'Abidjan',
  streetAddress: null,
  photoUrl: null,
);

Quote quote({bool instant = true, int total = 140000}) => Quote(
  nights: 3,
  subtotal: total - 5000,
  cleaningFee: 5000,
  optionsTotal: 0,
  total: total,
  deposit: 21000,
  balance: 119000,
  securityDeposit: 50000,
  instantBook: instant,
  cancellationLabel: 'Modérée',
  options: const [
    QuoteOption(
      id: 'o1',
      name: 'Chauffeur',
      pricingMode: 'per_night',
      unitAmount: 20000,
      isRequired: false,
    ),
  ],
);

void main() {
  late MockBookings bookings;
  late FakeLinks links;
  final from = DateTime(2027, 1, 15);
  final to = DateTime(2027, 1, 18);

  setUpAll(
    () => registerFallbackValue(
      Stay(listingId: '', checkIn: from, checkOut: to, guests: 1),
    ),
  );

  setUp(() {
    bookings = MockBookings();
    links = FakeLinks();
    when(
      () => bookings.mine(page: any(named: 'page')),
    ).thenAnswer((_) async => const Success(BookingPage([], hasMore: false)));
  });
  tearDown(Get.reset);

  Future<void> start(WidgetTester tester, {User? user = testUser}) async {
    final auth = MockAuthRepository();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(auth.cachedUser).thenAnswer((_) async => user);
    when(auth.fetchUser).thenAnswer(
      (_) async =>
          user == null ? const Failed(NetworkFailure()) : Success(user),
    );
    tester.view.physicalSize = const Size(1200, 5000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(auth: auth, bookings: bookings, links: links),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, Booking shown) async {
    when(() => bookings.find('b1')).thenAnswer((_) async => Success(shown));
    await start(tester);
    unawaited(Get.toNamed<void>(Routes.booking, arguments: 'b1'));
    await tester.pumpAndSettle();
  }

  Future<ReserveController> reserve(WidgetTester tester) async {
    await start(tester);
    unawaited(Get.toNamed<void>(Routes.reserve, arguments: 'l1'));
    await tester.pumpAndSettle();
    return Get.find<ReserveController>();
  }

  test('un départ peut tomber le jour d’une autre arrivée', () {
    final taken = {DateTime(2027, 1, 12), DateTime(2027, 1, 13)};
    final tenth = DateTime(2027, 1, 10);

    expect(canPickDay(DateTime(2027, 1, 12), null, null, taken), isFalse);
    expect(canPickDay(DateTime(2027, 1, 12), tenth, null, taken), isTrue);
    expect(canPickDay(DateTime(2027, 1, 13), tenth, null, taken), isFalse);
    expect(nightsAreFree(tenth, DateTime(2027, 1, 14), taken), isFalse);
  });

  test('le contrat de l’API est lu, et le prix accepté est envoyé', () async {
    final server = FakeServer(
      (request) async => (
        201,
        {
          'data': {
            'id': 'b1',
            'viewer_role': 'guest',
            'status': 'pending_payment',
            'payment_status': 'pending',
            'check_in_date': '2027-01-15',
            'check_out_date': '2027-01-18',
            'nights': 3,
            'guests_count': 2,
            'guest_first_name': 'Awa',
            'special_requests': null,
            'expires_at': '2027-01-10T12:15:00+00:00',
            'refund_pending': false,
            'currency': 'XOF',
            'subtotal': 135000,
            'cleaning_fee': 5000,
            'options_total': 0,
            'total_amount': 140000,
            'deposit_amount': 21000,
            'balance_due': 119000,
            'property': {
              'id': 'l1',
              'title': 'Villa',
              'city': null,
              'street_address': null,
              'photo_url': null,
            },
          },
        },
      ),
    );
    final repository = ApiBookingRepository(
      ApiClient(
        baseUrl: 'https://api.invalid',
        tokens: TokenStore(MemoryStore()),
        adapter: server,
      ),
    );
    final result = await repository.request(
      Stay(listingId: 'l1', checkIn: from, checkOut: to, guests: 2),
      expectedTotal: 140000,
    );

    final created = (result as Success<Booking>).value;
    expect(created.canPay, isTrue);
    expect(created.expiresAt!.toUtc(), DateTime.utc(2027, 1, 10, 12, 15));
    expect(server.requests.single.data, {
      'listing_id': 'l1',
      'check_in_date': '2027-01-15',
      'check_out_date': '2027-01-18',
      'guests_count': 2,
      'option_selections': <Object>[],
      'expected_total': 140000,
    });
  });

  testWidgets('un visiteur doit se connecter pour réserver', (tester) async {
    await start(tester, user: null);
    unawaited(Get.toNamed<void>(Routes.listing, arguments: 'l1'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Réserver'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.login);
  });

  testWidgets('le prix complet s’affiche avant la demande', (tester) async {
    when(() => bookings.quote(any())).thenAnswer((_) async => Success(quote()));
    when(
      () => bookings.request(
        any(),
        expectedTotal: 140000,
        message: any(named: 'message'),
      ),
    ).thenAnswer((_) async => Success(booking(BookingStatus.pendingPayment)));
    when(
      () => bookings.find('b1'),
    ).thenAnswer((_) async => Success(booking(BookingStatus.pendingPayment)));
    final controller = await reserve(tester);
    expect(find.textContaining('Choisissez vos dates'), findsOneWidget);

    controller.pickDates(from, to);
    await tester.pumpAndSettle();
    expect(find.textContaining('Solde, à régler'), findsOneWidget);
    expect(find.textContaining('Caution, à régler'), findsOneWidget);

    await tester.tap(find.text('Chauffeur'));
    await tester.pumpAndSettle();
    final asked = verify(() => bookings.quote(captureAny())).captured;
    expect((asked.last as Stay).optionIds, {'o1'});

    await tester.tap(find.text('Continuer vers le paiement'));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.booking);
    expect(find.text('Acompte à payer'), findsOneWidget);
  });

  testWidgets('un prix qui change est montré avant tout envoi', (tester) async {
    var total = 140000;
    when(
      () => bookings.quote(any()),
    ).thenAnswer((_) async => Success(quote(total: total)));
    when(() => bookings.request(any(), expectedTotal: 140000)).thenAnswer((
      _,
    ) async {
      total = 150000;
      return const Failed(ConflictFailure(code: 'price_changed'));
    });
    final controller = await reserve(tester);
    controller.pickDates(from, to);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer vers le paiement'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Le prix vient de changer'), findsOneWidget);
    expect(find.textContaining(RegExp(r'150\s000')), findsOneWidget);
  });

  testWidgets('une réponse lente ne remplace pas un prix plus récent', (
    tester,
  ) async {
    final slow = Completer<Result<Quote>>();
    when(() => bookings.quote(any())).thenAnswer((_) => slow.future);
    final controller = await reserve(tester);
    controller.pickDates(from, to);
    when(
      () => bookings.quote(any()),
    ).thenAnswer((_) async => Success(quote(total: 200000)));
    controller.setGuests(2);
    await tester.pumpAndSettle();
    slow.complete(Success(quote()));
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'200\s000')), findsOneWidget);
  });

  testWidgets('seul le serveur confirme un paiement', (tester) async {
    when(() => bookings.startPayment('b1')).thenAnswer(
      (_) async => Success(Uri.parse('https://checkout.paystack.com/x')),
    );
    var checks = 0;
    when(() => bookings.checkPayment('b1')).thenAnswer(
      (_) async => Success(
        booking(
          ++checks < 3 ? BookingStatus.pendingPayment : BookingStatus.confirmed,
        ),
      ),
    );
    await open(tester, booking(BookingStatus.pendingPayment));
    await tester.tap(find.textContaining('Payer l’acompte de'));
    await tester.pumpAndSettle();
    expect(links.opened.single.host, 'checkout.paystack.com');
    expect(checks, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Vérification du paiement'), findsOneWidget);
    expect(find.text('Confirmée'), findsNothing);

    await tester.pump(BookingController.checkEvery);
    await tester.pump(BookingController.checkEvery);
    await tester.pumpAndSettle();
    expect(find.text('Confirmée'), findsOneWidget);
    expect(find.text('Ouvrir le reçu'), findsOneWidget);
    expect(checks, 3);
  });

  testWidgets('un paiement en panne se signale et se retente', (tester) async {
    when(
      () => bookings.startPayment('b1'),
    ).thenAnswer((_) async => const Failed(PaymentUnavailableFailure()));
    await open(tester, booking(BookingStatus.pendingPayment));
    await tester.tap(find.textContaining('Payer l’acompte de'));
    await tester.pumpAndSettle();

    expect(find.textContaining('paiement ne répond pas'), findsOneWidget);
    expect(find.textContaining('Payer l’acompte de'), findsOneWidget);
    expect(links.opened, isEmpty);
  });

  testWidgets('un paiement tardif annonce le remboursement', (tester) async {
    await open(tester, booking(BookingStatus.expired, refund: true));

    expect(find.textContaining('doit vous rembourser'), findsOneWidget);
    expect(find.textContaining('Payer'), findsNothing);
  });

  testWidgets('l’hôte accepte une demande', (tester) async {
    when(() => bookings.accept('b1')).thenAnswer(
      (_) async => Success(booking(BookingStatus.pendingPayment, guest: false)),
    );
    await open(tester, booking(BookingStatus.pendingApproval, guest: false));
    expect(find.text('Client : Awa'), findsOneWidget);
    await tester.tap(find.text('Accepter'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Le client doit payer'), findsOneWidget);
    expect(find.textContaining('Payer l’acompte de'), findsNothing);
  });

  testWidgets('les séjours suivent le compte connecté', (tester) async {
    when(() => bookings.mine(page: 1)).thenAnswer(
      (_) async => Success(
        BookingPage([booking(BookingStatus.confirmed)], hasMore: false),
      ),
    );
    await start(tester);
    await tester.tap(find.text('Séjours'));
    await tester.pumpAndSettle();
    expect(find.text('Villa Cocody'), findsOneWidget);
  });
}
