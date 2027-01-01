import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/features/tour/presentation/panorama_view.dart';
import 'package:integration_test/integration_test.dart';

/// Fluidité du lecteur avec l'image la plus lourde (4096 px), sans réseau.
/// À lancer en mode profile sur un Android d'entrée de gamme :
/// flutter drive --profile --driver=test_driver/integration_test.dart \
///   --target=integration_test/tour_performance_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tourner la vue pendant dix secondes', (tester) async {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    final random = Random(1);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    // Haut bleu, bas brun, bande rouge à droite du centre : une image à
    // l'envers ou en miroir se voit sur une capture d'écran.
    for (var i = 0; i < 2048; i++) {
      final color = i < 1024
          ? const Color(0xFF3B82F6)
          : const Color(0xFF92400E);
      canvas.drawRect(
        Rect.fromLTWH(i % 64 * 64.0, i ~/ 64 * 64.0, 64, 64),
        Paint()
          ..color = Color.lerp(color, Colors.white, random.nextDouble() * 0.4)!,
      );
    }
    canvas.drawRect(
      const Rect.fromLTWH(2176, 768, 128, 512),
      Paint()..color = const Color(0xFFDC2626),
    );
    final image = await recorder.endRecording().toImage(4096, 2048);
    await tester.pumpWidget(
      MaterialApp(
        home: PanoramaView(image: image, unavailable: const Text('échec')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('échec'), findsNothing);

    debugPrint('[visite] prête');
    await Future<void>.delayed(const Duration(seconds: 3));

    final frames = <double>[];
    final ends = <int>[];
    void measure(List<FrameTiming> timings) {
      for (final t in timings) {
        frames.add((t.buildDuration + t.rasterDuration).inMicroseconds / 1000);
        ends.add(t.timestampInMicroseconds(ui.FramePhase.rasterFinish));
      }
    }

    SchedulerBinding.instance.addTimingsCallback(measure);
    for (var i = 0; i < 5; i++) {
      await tester.timedDrag(
        find.byType(PanoramaView),
        Offset(i.isEven ? -250 : 250, i.isEven ? 60 : -60),
        const Duration(seconds: 2),
      );
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    SchedulerBinding.instance.removeTimingsCallback(measure);

    // Le temps de calcul ignore une partie du travail de la puce graphique :
    // l'écart entre deux trames dit ce que voit l'utilisateur.
    final gaps = [
      for (var i = 1; i < ends.length; i++) (ends[i] - ends[i - 1]) / 1000,
    ]..sort();
    final gapP95 = gaps[(gaps.length * 0.95).floor()];
    frames.sort();
    final average = frames.reduce((a, b) => a + b) / frames.length;
    final p95 = frames[(frames.length * 0.95).floor()];
    final report = {
      'trames': frames.length,
      'moyenne_ms': average.toStringAsFixed(1),
      'p95_ms': p95.toStringAsFixed(1),
      'ecart_median_ms': gaps[gaps.length ~/ 2].toStringAsFixed(1),
      'ecart_p95_ms': gapP95.toStringAsFixed(1),
      'ecarts_plus_de_33_ms': gaps.where((gap) => gap > 33.4).length,
    };
    binding.reportData = report;
    debugPrint('[visite] $report');
    expect(gapP95, lessThan(33.4), reason: 'moins de 30 images par seconde');
  });
}
