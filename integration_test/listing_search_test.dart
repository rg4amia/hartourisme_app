import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/features/listings/presentation/listing_card.dart';
import 'package:hartourisme_app/features/listings/presentation/listing_page.dart';
import 'package:hartourisme_app/main.dart' as app;
import 'package:integration_test/integration_test.dart';

/// Recherche réelle, contre une API locale avec au moins une annonce en ligne.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('chercher un logement puis ouvrir sa fiche', (tester) async {
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(finder, findsWidgets);
    }

    app.main();
    await waitFor(find.byType(ListingCard));
    await tester.tapAt(
      tester.getTopLeft(find.byType(ListingCard).first) + const Offset(40, 20),
    );
    await waitFor(find.byType(ListingDetailPage));
    await waitFor(find.textContaining('par nuit'));
  });
}
