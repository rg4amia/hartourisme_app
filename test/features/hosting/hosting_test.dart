import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/features/auth/domain/user.dart';
import 'package:hartourisme_app/features/hosting/data/host_listing_dto.dart'
    show sectionJson;
import 'package:hartourisme_app/features/hosting/domain/host_listing.dart';
import 'package:hartourisme_app/features/hosting/presentation/hosting_controllers.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fakes.dart';

const _pendingHost = User(
  id: 'u1',
  firstName: 'Awa',
  lastName: 'Koné',
  email: 'awa@example.com',
  emailVerified: true,
  isHost: true,
  hostVerification: 'pending',
);

void main() {
  late MockAuthRepository auth;
  late MockHosting hosting;
  late FakePicker picker;

  setUp(() {
    auth = MockAuthRepository();
    hosting = MockHosting();
    picker = FakePicker();
    when(() => auth.sessionExpired).thenAnswer((_) => const Stream.empty());
    when(auth.cachedUser).thenAnswer((_) async => testUser);
    when(auth.fetchUser).thenAnswer((_) async => const Success(testUser));
  });
  tearDown(Get.reset);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(auth: auth, hosting: hosting, picker: picker),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Profil'));
  }

  testWidgets('créer un brouillon puis être guidé vers la vérification', (
    tester,
  ) async {
    when(hosting.listings).thenAnswer((_) async => const Success([]));
    when(
      () => hosting.create(
        title: 'Villa Lagune',
        propertyType: 'villa',
        roomType: 'entire_place',
      ),
    ).thenAnswer((_) async => Success(hostListing()));
    when(() => hosting.submit('l1')).thenAnswer(
      (_) async => const Failed(ConflictFailure(code: 'verification_required')),
    );
    when(
      () => auth.sendHostDocuments(
        idNumber: 'CI001',
        idDocumentPath: 'cni.jpg',
        proofOfAddressPath: 'cni.jpg',
      ),
    ).thenAnswer((_) async => const Success(_pendingHost));
    picker.photos = const ['cni.jpg'];

    await start(tester);
    await tap(tester, find.text('Proposer un logement'));
    await tap(tester, find.text('Ajouter un logement'));
    await tester.enterText(find.byKey(const Key('title')), 'Villa Lagune');
    await tap(tester, find.byKey(const Key('property_type')));
    await tap(tester, find.text('Villa').last);
    await tap(tester, find.byKey(const Key('room_type')));
    await tap(tester, find.text('Logement entier').last);
    await tap(tester, find.text('Enregistrer'));

    expect(find.text('Brouillon'), findsOneWidget);
    await tap(tester, find.text('Envoyer en validation'));
    await tap(tester, find.text('Vérifier mon identité'));

    await tester.enterText(
      find.byKey(const Key('government_id_number')),
      'CI001',
    );
    await tap(tester, find.text('Envoyer mes documents'));
    expect(find.text('Ajoutez les deux documents.'), findsOneWidget);
    await tap(tester, find.text('Choisir une photo').first);
    await tap(tester, find.text('Choisir une photo').last);
    await tap(tester, find.text('Envoyer mes documents'));
    expect(find.text('Villa Lagune'), findsOneWidget);
  });

  testWidgets('une annonce incomplète ne peut pas être envoyée', (
    tester,
  ) async {
    final draft = hostListing(missing: {MissingItem.photos});
    when(hosting.listings).thenAnswer((_) async => Success([draft]));
    when(() => hosting.find('l1')).thenAnswer((_) async => Success(draft));

    await start(tester);
    await tap(tester, find.text('Proposer un logement'));
    await tap(tester, find.text('Villa Lagune'));

    expect(find.text('3 photos au minimum'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer en validation'),
    );
    expect(button.onPressed, isNull);
  });

  test('après une coupure, seules les photos restantes repartent', () async {
    when(
      () => hosting.find('l1'),
    ).thenAnswer((_) async => Success(hostListing()));
    final sent = <String>[];
    var failOnce = true;
    when(() => hosting.addPhoto('l1', any())).thenAnswer((call) async {
      final path = call.positionalArguments[1] as String;
      if (path == 'b' && failOnce) {
        failOnce = false;
        return const Failed(NetworkFailure());
      }
      sent.add(path);
      return Success(hostListing());
    });
    picker.photos = const ['a', 'b', 'c'];
    final controller = HostListingController(
      hosting,
      FakeListings(),
      picker,
      'l1',
    );
    await controller.load();

    await controller.pickPhotos(camera: false);
    expect(controller.waitingPhotos, ['b', 'c']);
    expect(controller.failure.value, isA<NetworkFailure>());

    await controller.sendPhotos();
    expect(sent, ['a', 'b', 'c']);
    expect(controller.waitingPhotos, isEmpty);
  });

  test('une position absente n’est pas envoyée', () {
    final json = sectionJson(hostListing().place)['address'] as Map;
    expect(json.containsKey('latitude'), isFalse);
    expect(json['commune'], isNull);
  });
}
