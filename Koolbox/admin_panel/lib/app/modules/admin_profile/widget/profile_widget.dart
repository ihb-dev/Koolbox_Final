// ignore_for_file: depend_on_referenced_packages, must_be_immutable

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/admin_profile/controllers/admin_profile_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class ProfileWidget extends StatelessWidget {
  AdminProfileController adminProfileController;

  ProfileWidget({super.key, required this.adminProfileController});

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
        key: adminProfileController.profileFromKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                TextCustom(title: adminProfileController.profileTitle.value, fontSize: 20, fontFamily: FontFamily.bold),
              ],
            ),
            Obx(
              () => Row(
                children: [
                  adminProfileController.imagePickedFileBytes.value.isEmpty
                      ? SizedBox(
                          height: 100,
                          width: 100,
                          child: Stack(
                            children: [
                              NetworkImageWidget(
                                borderRadius: 60,
                                imageUrl: adminProfileController.imageController.value.text.toString(),
                                height: 100,
                                width: 100,
                              ),
                              Align(
                                alignment: AlignmentDirectional.bottomEnd,
                                child: InkWell(
                                  onTap: () {
                                    adminProfileController.pickPhoto();
                                  },
                                  child: Container(
                                    height: 30,
                                    width: 30,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch200,
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 20,
                                      color: AppThemeData.lynch500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : adminProfileController.uploading.value
                          ? Center(child: Constant.loader())
                          : SizedBox(
                              height: 100,
                              width: 100,
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: Image.memory(
                                      adminProfileController.imagePickedFileBytes.value,
                                      height: 100,
                                      width: 100,
                                    ),
                                  ),
                                  Align(
                                    alignment: AlignmentDirectional.bottomEnd,
                                    child: InkWell(
                                      onTap: () {
                                        adminProfileController.pickPhoto();
                                      },
                                      child: Container(
                                          height: 30,
                                          width: 30,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch200,
                                          ),
                                          child: const Icon(
                                            Icons.edit,
                                            size: 20,
                                          )),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                  const SizedBox(width: 20),
                  TextCustom(
                    title: Constant.employeeModel?.fullNameString() ?? '',
                    // style: const TextStyle(fontSize: 16, color: AppColors.darkGrey10, fontFamily: AppThemeData.medium),
                  )
                ],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: CustomTextFormField(
                    title: "First Name *".tr,
                    hintText: "Enter First Name".tr,
                    validator: (value) => value != null && value.isNotEmpty ? null : "First name required".tr,
                    controller: adminProfileController.firstNameController.value,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: CustomTextFormField(
                    title: "Last Name *".tr,
                    hintText: "Enter Last Name".tr,
                    validator: (value) => value != null && value.isNotEmpty ? null : "Last name required".tr,
                    controller: adminProfileController.lastNameController.value,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: MobileNumberTextField(
                    controller: adminProfileController.phoneNumberController.value,
                    countryCode: adminProfileController.countryCode.value,
                    onCountryCodeChanged: (value) {
                      adminProfileController.countryCode.value = value;
                      adminProfileController.phoneNumberController.value.clear();
                    },
                    onPress: () {},
                    title: "Phone Number".tr,
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: CustomTextFormField(
                    title: "Email *".tr,
                    hintText: "Enter admin email".tr,
                    validator: (value) => Constant.validateEmail(value),
                    controller: adminProfileController.emailController.value,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => CustomTextFormField(
                      // width: ScreenSize.width(30, context),
                      title: "Current Password *".tr,
                      hintText: "Enter Current password".tr,
                      validator: (value) {
                        if (adminProfileController.isEmailChanged()) {
                          if (value == null || value.isEmpty) {
                            return "Current password is required to change email".tr;
                          }
                          return Constant.validatePassword(value);
                        }
                        return null;
                      },
                      controller: adminProfileController.currentPasswordController.value,
                      suffix: InkWell(
                          onTap: () {
                            adminProfileController.isPasswordVisible.value = !adminProfileController.isPasswordVisible.value;
                          },
                          child: Icon(
                            adminProfileController.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                            color: AppThemeData.gallery500,
                          )),
                      obscureText: adminProfileController.isPasswordVisible.value,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: SizedBox())
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButtonWidget(
                  title: "Update".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (adminProfileController.profileFromKey.currentState!.validate()) {
                        if (adminProfileController.isEmailChanged()) {
                          if (adminProfileController.currentPasswordController.value.text.isEmpty) {
                            ShowToastDialog.errorToast("Current password is required to change email".tr);
                            return;
                          }
                        }
                        await adminProfileController.setAdminData(context);
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
