import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/features/tour/domain/panorama_camera.dart';
import 'package:hartourisme_app/features/tour/presentation/panorama_view.dart';

void main() {
  const cameras = [
    PanoramaCamera(),
    PanoramaCamera(yaw: 100, pitch: -30),
    PanoramaCamera(yaw: -170, pitch: 40, fov: 50),
  ];

  test('toucher un repère redonne sa direction', () {
    for (final camera in cameras) {
      for (final (x, y) in [(20.0, 30.0), (150.0, 300.0), (290.0, 580.0)]) {
        final direction = camera.directionAt(Point(x, y), 300, 600);
        final back = camera.project(direction, 300, 600)!;
        expect(back.x, closeTo(x, 0.01));
        expect(back.y, closeTo(y, 0.01));
      }
    }
    expect(
      const PanoramaCamera().project((yaw: 180, pitch: 0), 300, 600),
      isNull,
    );
  });

  test('le regard fait le tour mais ne se retourne pas', () {
    final camera = const PanoramaCamera(yaw: 170).turned(20, 200);
    expect(camera.yaw, closeTo(-170, 0.001));
    expect(camera.pitch, 85);
    expect(camera.zoomed(5).fov, PanoramaCamera.minFov);
  });

  // Si les deux calculs divergent, les passages ne tombent plus sur les portes.
  testWidgets('le shader et les repères visent le même endroit', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final targets = <Direction, Color>{
        (yaw: 100, pitch: -30): const Color(0xFFFF0000),
        (yaw: 112, pitch: -12): const Color(0xFF00FF00),
        (yaw: 90, pitch: -50): const Color(0xFF0000FF),
        (yaw: -170, pitch: 40): const Color(0xFFFFFF00),
        (yaw: 178, pitch: 55): const Color(0xFFFF00FF),
        (yaw: 0, pitch: 0): const Color(0xFF00FFFF),
        (yaw: -10, pitch: 25): const Color(0xFFFFFFFF),
      };
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..drawColor(Colors.black, BlendMode.src);
      for (final MapEntry(key: target, value: color) in targets.entries) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(
              (target.yaw / 360 + 0.5) * 2048,
              (0.5 - target.pitch / 180) * 1024,
            ),
            width: 24,
            height: 24,
          ),
          Paint()..color = color,
        );
      }
      final panorama = await recorder.endRecording().toImage(2048, 1024);
      final program = await ui.FragmentProgram.fromAsset(
        'shaders/panorama.frag',
      );

      var checked = 0;
      for (final camera in cameras) {
        final output = ui.PictureRecorder();
        PanoramaPainter(
          program.fragmentShader(),
          panorama,
          ValueNotifier(camera),
        ).paint(Canvas(output), const Size(300, 600));
        final view = await output.endRecording().toImage(300, 600);
        final pixels = (await view.toByteData())!;
        for (final MapEntry(key: target, value: color) in targets.entries) {
          final place = camera.project(target, 300, 600);
          if (place == null ||
              !const Rect.fromLTRB(
                5,
                5,
                295,
                595,
              ).contains(Offset(place.x, place.y))) {
            continue;
          }
          final offset = (place.y.round() * 300 + place.x.round()) * 4;
          expect(
            [for (var i = 0; i < 3; i++) pixels.getUint8(offset + i) > 127],
            [color.r > 0.5, color.g > 0.5, color.b > 0.5],
            reason: 'repère $target, regard ${camera.yaw}/${camera.pitch}',
          );
          checked++;
        }
      }
      expect(checked, 7);
    });
  });
}
