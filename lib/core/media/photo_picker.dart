import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Choix de photos sur le téléphone. Renvoie des chemins de fichiers.
abstract interface class PhotoPicker {
  Future<List<String>> fromGallery({required int limit});

  Future<String?> fromCamera();

  /// Photo 360° déjà assemblée, réduite à 4096 px de large.
  Future<String?> panorama();
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  // Réduite avant l'envoi : moins de données, et jamais plus de 8 Mo.
  static const double _maxSide = 2048;
  static const _quality = 85;

  @override
  Future<List<String>> fromGallery({required int limit}) async {
    try {
      // `limit` n'accepte pas 1, et Android peut l'ignorer.
      final photos = await ImagePicker().pickMultiImage(
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        limit: limit < 2 ? null : limit,
        requestFullMetadata: false,
      );
      return photos.take(limit).map((photo) => photo.path).toList();
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<String?> fromCamera() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        requestFullMetadata: false,
      );
      return photo?.path;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<String?> panorama() async {
    try {
      // Seule la largeur est bornée : la hauteur suit, et reste à la moitié.
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 4096,
        imageQuality: 90,
        requestFullMetadata: false,
      );
      return photo?.path;
    } on PlatformException {
      return null;
    }
  }
}
