// ignore_for_file: depend_on_referenced_packages, must_be_immutable

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/admin_profile/controllers/admin_profile_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class ChangePasswordWidget extends StatelessWidget {
  AdminProfileController adminProfileController;

  ChangePasswordWidget({super.key, required this.adminProfileController});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
      ),
      child: Form(
        key: adminProfileController.changePasswordFromKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header with lock icon ──
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppThemeData.primary500.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.lock_outline_rounded, color: AppThemeData.primary500, size: 22),
                ),
                spaceW(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Change Password".tr,
                        fontSize: 18,
                        fontFamily: FontFamily.bold,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: "Update your account password for security".tr,
                        fontSize: 13,
                        color: AppThemeData.lynch400,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            spaceH(height: 28),

            Divider(color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
            spaceH(height: 20),

            // ── Current Password ──
            Obx(() => CustomTextFormField(
                  title: "Current Password".tr,
                  hintText: "Enter current password".tr,
                  controller: adminProfileController.currentPasswordController.value,
                  obscureText: adminProfileController.isCurrentPasswordVisible.value,
                  suffix: _eyeToggle(
                    visible: adminProfileController.isCurrentPasswordVisible.value,
                    onTap: () => adminProfileController.isCurrentPasswordVisible.toggle(),
                  ),
                )),
            spaceH(height: 20),

            // ── New Password ──
            Obx(() => CustomTextFormField(
                  title: "New Password".tr,
                  hintText: "Min 6 characters".tr,
                  controller: adminProfileController.newPasswordController.value,
                  obscureText: adminProfileController.isNewPasswordVisible.value,
                  suffix: _eyeToggle(
                    visible: adminProfileController.isNewPasswordVisible.value,
                    onTap: () => adminProfileController.isNewPasswordVisible.toggle(),
                  ),
                )),
            spaceH(height: 20),

            // ── Confirm New Password ──
            Obx(() => CustomTextFormField(
                  title: "Confirm New Password".tr,
                  hintText: "Re-enter new password".tr,
                  controller: adminProfileController.confirmPasswordController.value,
                  obscureText: adminProfileController.isConfirmPasswordVisible.value,
                  suffix: _eyeToggle(
                    visible: adminProfileController.isConfirmPasswordVisible.value,
                    onTap: () => adminProfileController.isConfirmPasswordVisible.toggle(),
                  ),
                )),
            spaceH(height: 28),

            // ── Update Password Button ──
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButtonWidget(
                  title: "Update Password".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      await adminProfileController.changePasswordDirectly();
                    }
                  },
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _eyeToggle({required bool visible, required VoidCallback onTap}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppThemeData.lynch400,
        size: 20,
      ),
    );
  }
}
