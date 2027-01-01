import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Parcours réel contre une API locale vide :
/// flutter test integration_test --dart-define-from-file=config/dev.json
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(finder, findsWidgets);
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
    await tester.tap(finder.last);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String key, String text) =>
      tester.enterText(find.byKey(Key(key)), text);

  testWidgets('inscription, déconnexion, reconnexion', (tester) async {
    final email = 'test-${DateTime.now().microsecondsSinceEpoch}@example.com';
    app.main();

    await tapVisible(tester, find.text('Profil'));
    await tapVisible(tester, find.text('Créer un compte'));
    await fill(tester, 'firstName', 'Awa');
    await fill(tester, 'lastName', 'Koné');
    await fill(tester, 'email', email);
    await fill(tester, 'password', 'motdepasse-solide');
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Créer un compte'),
    );

    await waitFor(tester, find.text('Confirmez votre e-mail'));
    await tapVisible(tester, find.text('Plus tard'));
    await waitFor(tester, find.text('Awa Koné'));

    await tapVisible(tester, find.text('Se déconnecter'));
    await tapVisible(tester, find.text('Se connecter'));
    await waitFor(tester, find.byKey(const Key('email')));
    await fill(tester, 'email', email);
    await fill(tester, 'password', 'motdepasse-solide');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Se connecter'));
    await waitFor(tester, find.text('Confirmez votre e-mail'));
  });
}
