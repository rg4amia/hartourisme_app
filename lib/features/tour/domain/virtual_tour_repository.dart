import '../../../core/error/result.dart';
import 'tour.dart';

/// Visite d'un logement, sans rien supposer du moteur d'affichage.
abstract interface class VirtualTourRepository {
  Future<Result<List<TourRoom>>> rooms(String listingId);

  /// Chemin local de l'image, téléchargée ou déjà en cache.
  Future<Result<String>> image(String url);
}

/// Chaque réponse contient toute la visite à jour.
abstract interface class HostTourRepository {
  Future<Result<List<TourRoom>>> hostRooms(String listingId);

  Future<Result<List<TourRoom>>> addRoom(
    String listingId, {
    required String name,
    required DateTime capturedOn,
    required String path,
  });

  Future<Result<List<TourRoom>>> moveRoom(
    String listingId,
    String roomId, {
    required double planX,
    required double planY,
  });

  Future<Result<List<TourRoom>>> setLinks(
    String listingId,
    String roomId,
    List<TourLink> links,
  );

  Future<Result<List<TourRoom>>> deleteRoom(String listingId, String roomId);
}
