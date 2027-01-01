import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/network/token_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/data/api_auth_repository.dart';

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
  runApp(
    HarTourismeApp(
      authRepository: ApiAuthRepository(
        ApiClient(baseUrl: config.apiBaseUrl, tokens: tokens),
        tokens,
        store,
        deviceName: defaultTargetPlatform.name,
      ),
    ),
  );
}
