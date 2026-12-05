import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/services/admin_session_guard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/routes/route_middleware.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (route == Routes.LOGIN_PAGE) return null;

    final user = FirebaseAuth.instance.currentUser;
    final employee = Constant.employeeModel;
    final role = Constant.currentUserRole;
    final hasVerifiedRole = canRestoreAdminSession(
      hasAccount: user != null && employee?.id == user.uid,
      isActive: employee?.isActive,
      accountRoleId: employee?.roleId,
      loadedRoleId: role?.id,
    );

    if (!hasVerifiedRole) {
      return const RouteSettings(name: Routes.LOGIN_PAGE);
    }
    return null;
  }
}
