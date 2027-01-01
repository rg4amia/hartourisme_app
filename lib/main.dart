import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/media/link_opener.dart';
import 'core/media/motion_source.dart';
import 'core/media/photo_picker.dart';
import 'core/network/api_client.dart';
import 'core/network/media_cache.dart';
import 'core/network/token_store.dart';
import 'core/push/api_device_registry.dart';
import 'core/push/firebase_push.dart';
import 'core/storage/secure_store.dart';
import 'core/widgets/app_map.dart';
import 'features/auth/data/api_auth_repository.dart';
import 'features/booking/data/api_booking_repository.dart';
import 'features/favorites/data/api_favorites_repository.dart';
import 'features/messaging/data/api_messaging_repository.dart';
import 'features/reviews/data/api_review_repository.dart';
import 'features/hosting/data/api_hosting_repository.dart';
import 'features/listings/data/api_listing_repository.dart';
import 'features/tour/data/api_tour_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Inter', 'Epilogue']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });

  final config = AppConfig.fromEnvironment();
  const store = DeviceSecureStore();
  final tokens = TokenStore(store);
  final api = ApiClient(baseUrl: config.apiBaseUrl, tokens: tokens);
  final tours = ApiTourRepository(
    api,
    MediaCache(
      () async => Directory('${(await getTemporaryDirectory()).path}/visites'),
    ),
  );
  final push = await FirebasePush.start();

  runApp(
    HarTourismeApp(
      authRepository: ApiAuthRepository(
        api,
        tokens,
        store,
        deviceName: defaultTargetPlatform.name,
      ),
      listingRepository: ApiListingRepository(api),
      hostingRepository: ApiHostingRepository(api),
      tourRepository: tours,
      hostTourRepository: tours,
      bookingRepository: ApiBookingRepository(api),
      messagingRepository: ApiMessagingRepository(api),
      reviewRepository: ApiReviewRepository(api),
      favoritesRepository: ApiFavoritesRepository(api),
      deviceRegistry: ApiDeviceRegistry(api),
      pushService: push,
      photoPicker: const DevicePhotoPicker(),
      linkOpener: const DeviceLinkOpener(),
      motionSource: const DeviceMotionSource(),
      mapTiles: MapTiles(config.mapTileUrl),
    ),
  );
}
