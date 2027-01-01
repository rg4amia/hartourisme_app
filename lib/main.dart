import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/media/photo_picker.dart';
import 'core/network/api_client.dart';
import 'core/network/token_store.dart';
import 'core/storage/secure_store.dart';
import 'core/widgets/app_map.dart';
import 'features/auth/data/api_auth_repository.dart';
import 'features/hosting/data/api_hosting_repository.dart';
import 'features/listings/data/api_listing_repository.dart';

void main() {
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
      photoPicker: const DevicePhotoPicker(),
      mapTiles: MapTiles(config.mapTileUrl),
    ),
  );
}
