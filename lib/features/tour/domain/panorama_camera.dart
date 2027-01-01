import 'dart:math';

/// Direction dans la photo, en degrés depuis son centre : droite et haut
/// positifs.
typedef Direction = ({double yaw, double pitch});

/// Regard du visiteur. Le shader `panorama.frag` fait le même calcul.
class PanoramaCamera {
  const PanoramaCamera({this.yaw = 0, this.pitch = 0, this.fov = 75});

  static const double minFov = 35;
  static const double maxFov = 95;

  final double yaw;
  final double pitch;

  /// Angle de vue vertical.
  final double fov;

  double get tangent => tan(_radians(fov) / 2);

  PanoramaCamera turned(double yawDelta, double pitchDelta) => PanoramaCamera(
    yaw: _wrap(yaw + yawDelta),
    pitch: (pitch + pitchDelta).clamp(-85.0, 85.0),
    fov: fov,
  );

  PanoramaCamera zoomed(double value) =>
      PanoramaCamera(yaw: yaw, pitch: pitch, fov: value.clamp(minFov, maxFov));

  /// Place d'une direction à l'écran, ou `null` si elle est derrière.
  Point<double>? project(Direction target, double width, double height) {
    final lon = _radians(target.yaw - yaw);
    final lat = _radians(target.pitch);
    final x = cos(lat) * sin(lon);
    final forward = cos(lat) * cos(lon);
    final p = _radians(pitch);
    final y = sin(lat) * cos(p) - forward * sin(p);
    final z = sin(lat) * sin(p) + forward * cos(p);
    if (z < 0.05) return null;
    final half = height / 2 / tangent;
    return Point(width / 2 + x / z * half, height / 2 - y / z * half);
  }

  /// Direction visée par un point de l'écran.
  Direction directionAt(Point<double> point, double width, double height) {
    final half = height / 2 / tangent;
    final rayX = (point.x - width / 2) / half;
    final rayY = (height / 2 - point.y) / half;
    final length = sqrt(rayX * rayX + rayY * rayY + 1);
    final p = _radians(pitch);
    final y = rayY * cos(p) + sin(p);
    final z = cos(p) - rayY * sin(p);
    return (
      yaw: _wrap(yaw + _degrees(atan2(rayX, z))),
      pitch: _degrees(asin((y / length).clamp(-1.0, 1.0))),
    );
  }

  static double _radians(double degrees) => degrees * pi / 180;
  static double _degrees(double radians) => radians * 180 / pi;
  static double _wrap(double degrees) => (degrees + 180) % 360 - 180;
}
