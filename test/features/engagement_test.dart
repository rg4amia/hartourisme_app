import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/routing/routes.dart';
import 'package:hartourisme_app/features/auth/presentation/session_controller.dart';
import 'package:hartourisme_app/features/booking/domain/booking.dart';
import 'package:hartourisme_app/features/reviews/domain/review.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fakes.dart';
import 'booking/booking_test.dart' show booking;

void main() {
  late FakeMessaging messaging;
  late FakeReviews reviews;
  late FakeFavorites favorites;
  late FakeDevices devices;
  late MockBookings bookings;

  setUp(() {
    messaging = FakeMessaging();
    reviews = FakeReviews();
    favorites = FakeFavorites();
    devices = FakeDevices();
    bookings = MockBookings();
  });
  tearDown(Get.reset);

  Future<void> start(WidgetTester tester) async {
    final auth = MockAuthRepository();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(auth.cachedUser).thenAnswer((_) async => testUser);
    when(auth.fetchUser).thenAnswer((_) async => const Success(testUser));
    when(auth.logout).thenAnswer((_) async {});
    tester.view.physicalSize = const Size(1200, 5000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        auth: auth,
        bookings: bookings,
        messaging: messaging,
        reviews: reviews,
        favorites: favorites,
        devices: devices,
        push: const FakePush(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String route, Object argument) async {
    unawaited(Get.toNamed<void>(route, arguments: argument));
    await tester.pumpAndSettle();
  }

  testWidgets('écrire à l’hôte ouvre le fil et envoie', (tester) async {
    await start(tester);
    await go(tester, Routes.listing, 'l1');
    await tester.ensureVisible(find.text('Écrire à l’hôte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Écrire à l’hôte'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sont masqués'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bonjour');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour'), findsOneWidget);
    Get.back<void>();
    await tester.pumpAndSettle();
  });

  testWidgets('un message non envoyé reste dans la saisie', (tester) async {
    messaging.sendFailure = const NetworkFailure();
    await start(tester);
    await go(tester, Routes.conversation, (
      id: 'c1',
      title: 'Yao',
      unlocked: true,
    ));
    await tester.enterText(find.byType(TextField), 'Bonsoir');
    await tester.tap(find.byTooltip('Envoyer'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Bonsoir'), findsOneWidget);
    expect(messaging.thread, isEmpty);
    Get.back<void>();
    await tester.pumpAndSettle();
  });

  testWidgets('le cœur ajoute aux favoris, et revient si le serveur refuse', (
    tester,
  ) async {
    await start(tester);
    await go(tester, Routes.listing, 'l1');
    await tester.tap(find.byTooltip('Ajouter aux favoris'));
    await tester.pumpAndSettle();
    expect(favorites.ids, {'l1'});

    favorites.works = false;
    await tester.tap(find.byTooltip('Retirer des favoris'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
  });

  testWidgets('les avis s’affichent sur la fiche', (tester) async {
    reviews.items = [
      Review(
        authorName: 'Koffi',
        rating: 4,
        comment: 'Très calme.',
        publishedOn: DateTime(2026, 12, 20),
      ),
    ];
    await start(tester);
    await go(tester, Routes.listing, 'l1');
    expect(find.text('Très calme.'), findsOneWidget);
  });

  testWidgets('un avis demande une note et un commentaire', (tester) async {
    final done = booking(BookingStatus.completed, canReview: true);
    when(() => bookings.find('b1')).thenAnswer((_) async => Success(done));
    await start(tester);
    await go(tester, Routes.booking, 'b1');
    await tester.tap(find.text('Donner mon avis'));
    await tester.pumpAndSettle();
    final publish = find.widgetWithText(FilledButton, 'Publier');
    expect(tester.widget<FilledButton>(publish).onPressed, isNull);

    await tester.tap(find.byTooltip('5 étoiles'));
    await tester.enterText(find.byType(TextField), 'Séjour parfait, merci.');
    await tester.pump();
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(reviews.published, [('b1', 5, 'Séjour parfait, merci.')]);
  });

  testWidgets('le téléphone est inscrit puis oublié à la déconnexion', (
    tester,
  ) async {
    await start(tester);
    await Get.find<SessionController>().logOut();
    await tester.pumpAndSettle();
    expect(devices.calls, ['register jeton android', 'unregister jeton']);
  });
}
