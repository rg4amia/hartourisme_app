import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/features/listings/domain/listing.dart';
import 'package:hartourisme_app/features/tour/domain/tour.dart';
import 'package:hartourisme_app/features/tour/presentation/host_tour_page.dart';
import 'package:hartourisme_app/features/tour/presentation/panorama_view.dart';
import 'package:hartourisme_app/features/tour/presentation/tour_controller.dart';
import 'package:hartourisme_app/features/tour/presentation/tour_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeTours tours;
  late MockAuthRepository auth;
  late Directory directory;
  late String photo;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('visite');
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
    final image = await recorder.endRecording().toImage(64, 32);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    photo = '${directory.path}/p.png';
    await File(photo).writeAsBytes(bytes!.buffer.asUint8List());
  });
  tearDownAll(() => directory.delete(recursive: true));

  setUp(() {
    tours = FakeTours()
      ..onImage = ((_) async => Success(photo))
      ..current = [
        tourRoom('a', links: [const TourLink('b', (yaw: 0, pitch: 0))]),
        tourRoom('b'),
      ];
    auth = MockAuthRepository();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(auth.cachedUser).thenAnswer((_) async => testUser);
    when(auth.fetchUser).thenAnswer((_) async => const Success(testUser));
  });
  tearDown(Get.reset);

  /// Le décodage des images demande du vrai temps.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('netteté', () {
    test('de l’aperçu à la version la plus nette', () async {
      final controller = RoomImageController(tours);
      await controller.open(tourRoom('a'));
      expect(tours.images, ['a-preview', 'a-standard', 'a-high']);
      controller.onClose();
    });

    test('un téléphone lent ne reçoit pas la version la plus lourde', () async {
      final controller = RoomImageController(tours)..reportSlowDevice();
      await controller.open(tourRoom('a'));
      expect(tours.images, ['a-preview', 'a-standard']);
      expect(controller.slow.value, isTrue);
      controller.onClose();
    });

    test('sans version nette, l’aperçu reste affiché', () async {
      tours.onImage = (url) async => url.endsWith('preview')
          ? Success(photo)
          : const Failed(NetworkFailure());
      final controller = RoomImageController(tours);
      await controller.open(tourRoom('a'));
      expect(controller.image.value, isNotNull);
      expect(controller.failure.value, isNull);
      controller.onClose();
    });

    test('une pièce lente ne remplace pas la suivante', () async {
      final late = Completer<Result<String>>();
      tours.onImage = (url) async =>
          url == 'a-preview' ? late.future : Success(photo);
      final controller = RoomImageController(tours);
      final first = controller.open(tourRoom('a'));
      await controller.open(tourRoom('b'));
      late.complete(const Failed(NetworkFailure()));
      await first;
      expect(controller.room.value!.id, 'b');
      expect(controller.failure.value, isNull);
      expect(tours.images, isNot(contains('a-standard')));
      controller.onClose();
    });
  });

  Future<void> openTour(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2700);
    addTearDown(tester.view.reset);
    final listings = FakeListings()
      ..answer = (_, _) async => Success(
        ListingPage([summary('l1', hasTour: true)], total: 1, hasMore: false),
      );
    await tester.pumpWidget(
      testApp(auth: auth, listings: listings, tours: tours),
    );
    await settle(tester);
    expect(find.text('360°'), findsOneWidget);
    await tester.tap(find.text('Studio Riviera'));
    await settle(tester);
    await tester.tap(find.text('Visiter en 360°'));
    await settle(tester);
  }

  testWidgets('passer d’une pièce à l’autre, puis revenir aux photos', (
    tester,
  ) async {
    await openTour(tester);
    expect(find.text('Pièce a'), findsOneWidget);
    expect(find.text('Prise le 04/12/2026'), findsOneWidget);
    expect(find.byType(PanoramaView), findsOneWidget);
    expect(tours.images, contains('b-preview'));

    await tester.tap(find.widgetWithText(FilledButton, 'Pièce b'));
    await settle(tester);
    expect(find.text('Pièce b'), findsOneWidget);
    expect(find.text('Pièce a'), findsNothing);

    await tester.tap(find.byKey(const Key('plan')));
    await settle(tester);
    await tester.tap(find.text('Pièce a'));
    await settle(tester);
    expect(find.widgetWithText(FilledButton, 'Pièce b'), findsOneWidget);

    await tester.tap(find.text('Voir les photos'));
    await settle(tester);
    expect(find.byType(TourPage), findsNothing);
    expect(find.text('Visiter en 360°'), findsOneWidget);
  });

  testWidgets('en réseau lent, les photos sont proposées', (tester) async {
    final never = Completer<Result<String>>();
    tours.onImage = (_) => never.future;
    await openTour(tester);
    expect(find.textContaining('La visite est lente'), findsNothing);
    await tester.pump(const Duration(seconds: 8));
    await tester.pump();
    expect(find.textContaining('La visite est lente'), findsOneWidget);
    expect(find.text('Voir les photos'), findsOneWidget);
    await tester.tap(find.text('Voir les photos'));
    await settle(tester);
    expect(find.byType(TourPage), findsNothing);
  });

  testWidgets('commandes lisibles, petit écran et texte doublé', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(testApp(auth: auth, tours: tours));
    await settle(tester);
    unawaited(Get.toNamed<void>('/logement/visite', arguments: 'l1'));
    await settle(tester);
    expect(find.byType(PanoramaView), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('un hôte ajoute une pièce, la relie et la place', (tester) async {
    tours.current = [tourRoom('a')];
    final picker = FakePicker();
    await tester.pumpWidget(testApp(auth: auth, tours: tours, picker: picker));
    await settle(tester);
    unawaited(Get.toNamed<void>('/mes-annonces/visite', arguments: 'l1'));
    await settle(tester);

    await tester.tap(find.text('Ajouter une pièce'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('name')), 'Chambre');
    await tester.tap(find.text('Envoyer la pièce'));
    await settle(tester);
    expect(find.text('Choisissez une photo 360°.'), findsOneWidget);
    picker.photos = const ['360.jpg'];
    await tester.tap(find.text('Choisir la photo 360°'));
    await settle(tester);
    await tester.tap(find.text('Envoyer la pièce'));
    await settle(tester);
    expect(tours.calls, ['ajout Chambre 360.jpg']);

    await tester.tap(find.text('Pièce a'));
    await settle(tester);
    await tester.tapAt(tester.getCenter(find.byType(PanoramaView)));
    await settle(tester);
    await tester.tap(find.text('Pièce 2'));
    await settle(tester);
    expect(tours.calls.last, 'passages a 2');
    Get.back<void>();
    await settle(tester);

    await tester.tap(find.text('Organiser le mini-plan'));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pièce 2'));
    await settle(tester);
    await tester.tapAt(tester.getCenter(find.byKey(const Key('planEditor'))));
    await settle(tester);
    expect(tours.calls.last, 'place 2 0.50 0.50');
    expect(find.byType(PlanEditorPage), findsOneWidget);
  });
}
