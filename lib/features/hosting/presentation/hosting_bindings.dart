import 'package:get/get.dart';

import 'hosting_controllers.dart';

class HostListingsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => HostListingsController(Get.find()));
}

class HostListingBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.arguments as String?;
    Get.lazyPut(
      () => HostListingController(Get.find(), Get.find(), Get.find(), id),
    );
  }
}

class HostVerificationBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => HostVerificationController(Get.find(), Get.find(), Get.find()),
  );
}
