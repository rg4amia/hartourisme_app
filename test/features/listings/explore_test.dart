import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/widgets/load_state.dart';
import 'package:hartourisme_app/features/listings/domain/listing.dart';
import 'package:hartourisme_app/features/listings/domain/search_filters.dart';
import 'package:hartourisme_app/features/listings/presentation/listing_card.dart';
import 'package:hartourisme_app/features/listings/presentation/listing_page.dart';
import 'package:hartourisme_app/features/listings/presentation/listing_search_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fakes.dart';

Success<ListingPage> page(List<ListingSummary> items, {bool more = false}) =>
    Success(ListingPage(items, total: items.length, hasMore: more));

List<String> ids(ListingSearchController controller) => [
  for (final item
      in (controller.results.value as Loaded<ListingPage>).value.items)
    item.id,
];

void main() {
  late FakeListings listings;
  late MockAuthRepository auth;

  setUp(() {
    listings = FakeListings();
    auth = MockAuthRepository();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(auth.cachedUser).thenAnswer((_) async => null);
  });
  tearDown(Get.reset);

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(auth: auth, listings: listings));
    await tester.pumpAndSettle();
  }

  testWidgets('un visiteur cherche puis ouvre une fiche', (tester) async {
    listings.answer = (_, _) async => page([summary('l1')]);
    await start(tester);

    await tester.enterText(find.byKey(const Key('destination')), 'Cocody');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(listings.searches.last.$1.destination, 'Cocody');

    await tester.tap(find.text('Studio Riviera'));
    await tester.pumpAndSettle();
    final details = find
        .descendant(
          of: find.byType(ListingDetailPage),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final text in [
      'Un studio calme et lumineux.',
      'Les jours grisés sont déjà pris.',
      'Identité vérifiée',
    ]) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: details,
      );
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('petit écran et texte doublé ($brightness)', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      listings.answer = (_, _) async => page([summary('l1')]);
      await tester.pumpWidget(testApp(auth: auth, listings: listings));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.byTooltip('Filtres'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voir les logements'));
      await tester.pumpAndSettle();
      // Le centre de la carte est sous la barre de navigation.
      await tester.tapAt(
        tester.getTopLeft(find.byType(ListingCard)) + const Offset(40, 20),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Identité vérifiée'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListingDetailPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    });
  }

  testWidgets('hors ligne, on peut réessayer', (tester) async {
    listings.answer = (_, _) async => const Failed(NetworkFailure());
    await start(tester);
    expect(find.text('Pas de connexion'), findsOneWidget);

    listings.answer = (_, _) async => page([summary('l1')]);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Riviera'), findsOneWidget);
  });

  testWidgets('sans résultat, les filtres peuvent être effacés', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip('Filtres'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Augmenter : Voyageurs'));
    await tester.enterText(find.byKey(const Key('maxPrice')), '50000');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir les logements'));
    await tester.pumpAndSettle();
    expect(listings.searches.last.$1.guests, 2);
    expect(listings.searches.last.$1.maxPrice, 50000);

    await tester.tap(find.text('Tout effacer'));
    await tester.pumpAndSettle();
    expect(listings.searches.last.$1.activeCount, 0);
  });

  test('une réponse lente ne remplace pas une recherche récente', () async {
    final slow = Completer<Result<ListingPage>>();
    listings.answer = (filters, _) => filters.destination == 'lent'
        ? slow.future
        : Future.value(page([summary('recent')]));
    final controller = ListingSearchController(listings);

    final first = controller.search(const SearchFilters(destination: 'lent'));
    await controller.search(const SearchFilters(destination: 'vite'));
    slow.complete(page([summary('ancien')]));
    await first;

    expect(ids(controller), ['recent']);
  });

  test('la page suivante s’ajoute sans doublon, une fois à la fois', () async {
    listings.answer = (_, number) async => number == 1
        ? page([summary('a')], more: true)
        : page([summary('a'), summary('b')]);
    final controller = ListingSearchController(listings);
    await controller.search(const SearchFilters());
    await Future.wait([controller.loadMore(), controller.loadMore()]);
    await controller.loadMore();

    expect(ids(controller), ['a', 'b']);
    expect(listings.searches.length, 2);
  });
}
