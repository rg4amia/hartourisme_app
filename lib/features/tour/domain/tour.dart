import 'panorama_camera.dart';

class TourLink {
  const TourLink(this.roomId, this.direction);
  final String roomId;
  final Direction direction;
}

class TourRoom {
  const TourRoom({
    required this.id,
    required this.name,
    required this.capturedOn,
    required this.planX,
    required this.planY,
    required this.previewUrl,
    required this.standardUrl,
    required this.highUrl,
    required this.links,
  });

  static const maxCount = 12;

  final String id;
  final String name;
  final DateTime capturedOn;

  /// Position sur le mini-plan, de 0 à 1.
  final double planX;
  final double planY;

  /// 1024, 2048 et 4096 px de large.
  final String previewUrl;
  final String standardUrl;
  final String highUrl;
  final List<TourLink> links;
}
