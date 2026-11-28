import 'dart:developer' as developer;
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ShowToastDialog {
  static void showLoader(String message) {
    try {
      EasyLoading.show(status: message);
    } catch (e) {
      developer.log("Error in showLoader: $e");
    }
  }

  static void closeLoader() {
    try {
      EasyLoading.dismiss();
    } catch (e) {
      developer.log("Error in closeLoader: $e");
    }
  }

  static void showToast(
    String? value, {
    EasyLoadingToastPosition position = EasyLoadingToastPosition.top,
    Duration duration = const Duration(seconds: 2),
    bool log = false,
  }) {
    try {
      if (value != null && value.isNotEmpty) {
        EasyLoading.showToast(
          value,
          toastPosition: position,
          duration: duration,
        );

        if (log) {
          developer.log("Toast logged: $value");
        }
      }
    } catch (e) {
      developer.log("Error in toast: $e");
    }
  }
}
