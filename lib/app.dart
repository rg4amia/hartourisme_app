import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/routing/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_bindings.dart';
import 'features/auth/presentation/forgot_password_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/auth/presentation/session_controller.dart';
import 'features/auth/presentation/verify_email_page.dart';
import 'features/home/home_page.dart';
import 'l10n/app_localizations.dart';

class HarTourismeApp extends StatelessWidget {
  const HarTourismeApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    initialBinding: BindingsBuilder(() {
      Get.put<AuthRepository>(authRepository, permanent: true);
      Get.put(SessionController(authRepository), permanent: true);
    }),
    initialRoute: Routes.home,
    getPages: [
      GetPage(name: Routes.home, page: () => const HomePage()),
      GetPage(
        name: Routes.login,
        page: () => const LoginPage(),
        binding: LoginBinding(),
      ),
      GetPage(
        name: Routes.register,
        page: () => const RegisterPage(),
        binding: RegisterBinding(),
      ),
      GetPage(
        name: Routes.forgotPassword,
        page: () => const ForgotPasswordPage(),
        binding: ForgotPasswordBinding(),
      ),
      GetPage(
        name: Routes.verifyEmail,
        page: () => const VerifyEmailPage(),
        binding: VerifyEmailBinding(),
      ),
    ],
  );
}
