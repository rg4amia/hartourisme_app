import 'package:get/get.dart';

import '../domain/auth_repository.dart';
import '../domain/use_cases.dart';
import 'form_controllers.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => LoginController(LogIn(Get.find<AuthRepository>()), Get.find()),
  );
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => RegisterController(Register(Get.find<AuthRepository>()), Get.find()),
  );
}

class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => ForgotPasswordController(
      RequestPasswordReset(Get.find<AuthRepository>()),
    ),
  );
}

class VerifyEmailBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() {
    final repository = Get.find<AuthRepository>();
    return VerifyEmailController(
      VerifyEmail(repository),
      ResendEmailCode(repository),
      Get.find(),
    );
  });
}
