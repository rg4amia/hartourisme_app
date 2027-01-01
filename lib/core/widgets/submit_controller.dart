import 'package:get/get.dart';

import '../error/failure.dart';
import '../error/result.dart';

abstract class SubmitController extends GetxController {
  final busy = false.obs;
  final failure = Rxn<Failure>();

  String? serverError(String field) => switch (failure.value) {
    ValidationFailure(:final fields) => fields[field],
    _ => null,
  };

  /// Exécute une seule demande à la fois et renvoie `null` en cas d'échec.
  Future<Success<T>?> run<T>(Future<Result<T>> Function() request) async {
    if (busy.value) return null;
    busy.value = true;
    failure.value = null;
    final result = await request();
    busy.value = false;
    switch (result) {
      case Success<T>():
        return result;
      case Failed<T>(failure: final reason):
        failure.value = reason;
        return null;
    }
  }
}
