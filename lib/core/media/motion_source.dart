import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

/// Rotation du téléphone tenu en portrait, en degrés depuis la mesure
/// précédente.
abstract interface class MotionSource {
  /// Émet une erreur si le téléphone n'a pas de gyroscope.
  Stream<({double yaw, double pitch})> turns();
}

class DeviceMotionSource implements MotionSource {
  const DeviceMotionSource();

  @override
  Stream<({double yaw, double pitch})> turns() {
    DateTime? last;
    return gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).map((event) {
      final previous = last ?? event.timestamp;
      last = event.timestamp;
      // Après une pause, un long intervalle ferait sauter la vue.
      final seconds = min(
        event.timestamp.difference(previous).inMicroseconds / 1e6,
        0.1,
      );
      final scale = seconds * 180 / pi;
      return (yaw: -event.y * scale, pitch: event.x * scale);
    });
  }
}
