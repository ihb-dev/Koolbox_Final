import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/services/admin_session_guard.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

class SplashScreenController extends GetxController {
  RxBool isLoading = true.obs;

  @override
  Future<void> onInit() async {
    await getData();
    Constant.getLanguageData();
    super.onInit();
  }

  Future<void> getData() async {
    isLoading.value = true;
    // await FireStoreUtils.getSettings();
    final hasAccount = await FireStoreUtils.isLogin();
    final employee = Constant.employeeModel;
    final role = Constant.currentUserRole;
    final isLogin = canRestoreAdminSession(
      hasAccount: hasAccount,
      isActive: employee?.isActive,
      accountRoleId: employee?.roleId,
      loadedRoleId: role?.id,
    );

    if (!isLogin && Get.currentRoute != Routes.LOGIN_PAGE) {
      Get.offAllNamed(Routes.LOGIN_PAGE);
    } else if (isLogin) {
      // Only navigate if currently in splash
      if (Get.currentRoute == Routes.SPLASH_SCREEN || Get.currentRoute.isEmpty) {
        Get.offAllNamed(Routes.DASHBOARD_SCREEN);
      }
    }

    isLoading.value = false;
  }
}
