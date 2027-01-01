import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hartourisme_app/app.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/features/auth/domain/user.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fakes.dart';

void main() {
  late MockAuthRepository repository;
  late StreamController<void> expired;

  setUp(() {
    repository = MockAuthRepository();
    expired = StreamController<void>.broadcast();
    when(() => repository.sessionExpired).thenAnswer((_) => expired.stream);
    when(repository.cachedUser).thenAnswer((_) async => null);
    when(repository.logout).thenAnswer((_) async {});
  });

  tearDown(() async {
    Get.reset();
    await expired.close();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(HarTourismeApp(authRepository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
  }

  void answerLogin(Future<Result<User>> Function() answer) => when(
    () => repository.login(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer());

  Future<void> logIn(WidgetTester tester) async {
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'awa@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret-123');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();
  }

  testWidgets('connexion puis déconnexion', (tester) async {
    answerLogin(() async => const Success(testUser));
    await start(tester);
    await logIn(tester);

    expect(find.text('Awa Koné'), findsOneWidget);
    expect(find.text('Adresse e-mail confirmée'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Connectez-vous pour réserver'), findsOneWidget);
  });

  testWidgets('une session refusée par le serveur rend visiteur', (
    tester,
  ) async {
    answerLogin(() async => const Success(testUser));
    await start(tester);
    await logIn(tester);

    expired.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Connectez-vous pour réserver'), findsOneWidget);
  });

  testWidgets('un formulaire invalide n’appelle pas le serveur', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'awa');
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Vérifiez cette adresse e-mail.'), findsOneWidget);
    expect(find.text('Ce champ est obligatoire.'), findsOneWidget);
    verifyNever(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('erreurs du serveur et du réseau, puis nouvel essai', (
    tester,
  ) async {
    answerLogin(
      () async =>
          const Failed(ValidationFailure({'email': 'Identifiants incorrects'})),
    );
    await start(tester);
    await logIn(tester);
    expect(find.text('Identifiants incorrects'), findsOneWidget);

    answerLogin(() async => const Failed(NetworkFailure()));
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Identifiants incorrects'), findsNothing);
    expect(find.textContaining('Pas de connexion'), findsOneWidget);

    answerLogin(() async => const Success(testUser));
    await tester.tap(find.widgetWithText(FilledButton, 'Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Awa Koné'), findsOneWidget);
  });

  testWidgets('un double appui n’envoie qu’une demande', (tester) async {
    final answer = Completer<Result<User>>();
    answerLogin(() => answer.future);
    await start(tester);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'awa@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret-123');
    final button = find.byType(FilledButton);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    answer.complete(const Success(testUser));
    await tester.pumpAndSettle();

    verify(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).called(1);
  });

  testWidgets('inscription, renvoi du code et confirmation', (tester) async {
    when(
      () => repository.register(
        firstName: 'Awa',
        lastName: 'Koné',
        email: 'awa@example.com',
        password: 'secret-123',
      ),
    ).thenAnswer((_) async => const Success(unverifiedUser));
    when(
      repository.resendEmailCode,
    ).thenAnswer((_) async => const Success(null));
    when(
      () => repository.verifyEmail('123456'),
    ).thenAnswer((_) async => const Success(testUser));

    await start(tester);
    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('firstName')), 'Awa');
    await tester.enterText(find.byKey(const Key('lastName')), 'Koné');
    await tester.enterText(find.byKey(const Key('email')), 'awa@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret-123');
    final submit = find.widgetWithText(FilledButton, 'Créer un compte');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('awa@example.com'), findsOneWidget);

    await tester.tap(find.text('Renvoyer le code'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nouveau code envoyé.'), findsOneWidget);
    expect(find.textContaining('Renvoyer le code dans'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(find.text('Adresse e-mail confirmée'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('accessible, petit écran et texte doublé ($brightness)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final semantics = tester.ensureSemantics();

      await start(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.ensureVisible(find.text('Se connecter'));
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
