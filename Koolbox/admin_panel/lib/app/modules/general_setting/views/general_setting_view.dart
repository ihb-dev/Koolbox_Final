import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/utils/screen_size.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../components/custom_button.dart';
import '../../../components/custom_text_form_field.dart';
import '../controllers/general_setting_controller.dart';

class GeneralSettingView extends GetView<GeneralSettingController> {
  const GeneralSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<GeneralSettingController>(
      init: GeneralSettingController(),
      builder: (controller) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeaderCard(
                icon: Icons.settings_rounded,
                title: controller.title.value.tr,
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Obx(
                  () => controller.isLoading.value
                      ? Padding(
                          padding: paddingEdgeInsets(),
                          child: Constant.loader(),
                        )
                      : Column(
                          children: [
                            ResponsiveWidget.isDesktop(context)
                                ? Padding(
                                    padding: const EdgeInsets.fromLTRB(24, 0, 10, 10),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  CustomTextFormField(
                                                    maxLine: 1,
                                                    title: "Notification Sender Key".tr,
                                                    hintText: "Enter notification server key".tr,
                                                    obscureText: Constant.isDemo ? true : false,
                                                    prefix: const Icon(
                                                      Icons.key,
                                                      color: AppThemeData.lynch500,
                                                    ),
                                                    suffix: const SizedBox(),
                                                    controller: controller.notificationServerKeyController.value,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceW(width: 16),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  CustomTextFormField(
                                                    maxLine: 1,
                                                    title: "Web Notification Key".tr,
                                                    hintText: "Enter Web Notification Key".tr,
                                                    obscureText: Constant.isDemo ? true : false,
                                                    prefix: const Icon(
                                                      Icons.key,
                                                      color: AppThemeData.lynch500,
                                                    ),
                                                    suffix: const SizedBox(),
                                                    controller: controller.webNotificationKeyController.value,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        spaceH(height: 24),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(title: "Upload JSON File".tr, fontSize: 14),
                                                  Obx(
                                                    () => controller.uploadFileUrl.value.isEmpty
                                                        ? Container(
                                                            height: 0.18.sh,
                                                            margin: const EdgeInsets.only(top: 10),
                                                            decoration: BoxDecoration(
                                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                                                              borderRadius: BorderRadius.circular(4),
                                                              border: Border.all(
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                              ),
                                                            ),
                                                            child: Center(
                                                              child: InkWell(
                                                                onTap: () async {
                                                                  await controller.pickJsonFile();
                                                                },
                                                                child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                                  children: [
                                                                    TextCustom(
                                                                      title: "Upload File".tr,
                                                                      fontSize: 14,
                                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                                                      fontFamily: FontFamily.regular,
                                                                    ),
                                                                    const SizedBox(width: 12),
                                                                    Icon(
                                                                      Icons.file_upload_outlined,
                                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          )
                                                        : Container(
                                                            height: 0.18.sh,
                                                            margin: const EdgeInsets.only(top: 10),
                                                            decoration: BoxDecoration(
                                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                              borderRadius: BorderRadius.circular(12),
                                                            ),
                                                            child: Stack(
                                                              children: [
                                                                InkWell(
                                                                  onTap: () {
                                                                    controller.setDefaultData();
                                                                  },
                                                                  child: const Row(
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    children: [
                                                                      Spacer(),
                                                                      Padding(
                                                                        padding: EdgeInsets.all(10),
                                                                        child: Icon(
                                                                          Icons.close,
                                                                          color: AppThemeData.lynch500,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                Center(
                                                                  child: SizedBox(
                                                                    height: 100,
                                                                    width: 100,
                                                                    child: Image.asset('assets/image/json.png', fit: BoxFit.fill),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                  )
                                                ],
                                              ),
                                            ),
                                            spaceW(width: 16),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  CustomTextFormField(
                                                    maxLine: 1,
                                                    title: "Client Id For Google LogIn".tr,
                                                    hintText: "Enter Client Id For Google LogIn".tr,
                                                    obscureText: Constant.isDemo ? true : false,
                                                    prefix: const Icon(
                                                      Icons.key,
                                                      color: AppThemeData.lynch500,
                                                    ),
                                                    suffix: const SizedBox(),
                                                    controller: controller.clientIdForGoogleLoginController.value,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        spaceH(height: 10),
                                        SizedBox(
                                          width: ScreenSize.width(100, context),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              CustomButtonWidget(
                                                padding: const EdgeInsets.symmetric(horizontal: 22),
                                                title: "Save".tr,
                                                onPress: () async {
                                                  if (Constant.isDemo) {
                                                    DialogBox.demoDialogBox();
                                                  } else {
                                                    if (controller.notificationServerKeyController.value.text.isNotEmpty &&
                                                        controller.webNotificationKeyController.value.text.isNotEmpty) {
                                                      Constant.waitingLoader();
                                                      Constant.constantModel!.notificationServerKey = controller.notificationServerKeyController.value.text;
                                                      Constant.constantModel!.webNotificationKey = controller.webNotificationKeyController.value.text;
                                                      Constant.constantModel!.clientIdForGoogleLogin = controller.clientIdForGoogleLoginController.value.text;
                                                      if (controller.fileName.value.isNotEmpty) {
                                                        await controller.uploadFile().then(
                                                          (value) {
                                                            Constant.constantModel!.jsonFileURL = value ?? '';
                                                          },
                                                        );
                                                      }
                                                      FireStoreUtils.setGeneralSetting(Constant.constantModel!).then((value) {
                                                        Get.back();
                                                        ShowToastDialog.successToast(" Information saved successfully.".tr);
                                                      });
                                                    } else {
                                                      ShowToastDialog.errorToast(" Missing information. Please complete all required fields.".tr);
                                                    }
                                                  }
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      spaceH(),
                                      Padding(
                                        padding: paddingEdgeInsets(vertical: 0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            CustomTextFormField(
                                              maxLine: 1,
                                              title: "Notification Sender Key".tr,
                                              hintText: "Enter notification server key".tr,
                                              obscureText: Constant.isDemo ? true : false,
                                              prefix: const Icon(
                                                Icons.key,
                                                color: AppThemeData.lynch500,
                                              ),
                                              suffix: const SizedBox(),
                                              controller: controller.notificationServerKeyController.value,
                                            ),
                                          ],
                                        ),
                                      ),
                                      spaceH(),
                                      Padding(
                                        padding: paddingEdgeInsets(vertical: 0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            CustomTextFormField(
                                              maxLine: 1,
                                              title: "Web Notification Key".tr,
                                              hintText: "Enter Web Notification Key".tr,
                                              obscureText: Constant.isDemo ? true : false,
                                              prefix: const Icon(
                                                Icons.key,
                                                color: AppThemeData.lynch500,
                                              ),
                                              suffix: const SizedBox(),
                                              controller: controller.webNotificationKeyController.value,
                                            ),
                                          ],
                                        ),
                                      ),
                                      spaceH(),
                                      Padding(
                                        padding: paddingEdgeInsets(vertical: 0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            CustomTextFormField(
                                              maxLine: 1,
                                              title: "Client Id For Google LogIn".tr,
                                              hintText: "Enter Client Id For Google LogIn".tr,
                                              obscureText: Constant.isDemo ? true : false,
                                              prefix: const Icon(
                                                Icons.key,
                                                color: AppThemeData.lynch500,
                                              ),
                                              suffix: const SizedBox(),
                                              controller: controller.clientIdForGoogleLoginController.value,
                                            ),
                                          ],
                                        ),
                                      ),
                                      spaceH(),
                                      Padding(
                                        padding: paddingEdgeInsets(vertical: 0),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(title: "Upload JSON File".tr, fontSize: 14),
                                            Obx(
                                              () => controller.uploadFileUrl.value.isEmpty
                                                  ? Container(
                                                      height: 0.18.sh,
                                                      margin: const EdgeInsets.only(top: 10),
                                                      decoration: BoxDecoration(
                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                                                        borderRadius: BorderRadius.circular(4),
                                                        border: Border.all(
                                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: InkWell(
                                                          onTap: () async {
                                                            await controller.pickJsonFile();
                                                          },
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              TextCustom(
                                                                title: "Upload File".tr,
                                                                fontSize: 14,
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                                                fontFamily: FontFamily.regular,
                                                              ),
                                                              const SizedBox(width: 12),
                                                              Icon(
                                                                Icons.file_upload_outlined,
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : Container(
                                                      height: 0.18.sh,
                                                      margin: const EdgeInsets.only(top: 10),
                                                      decoration: BoxDecoration(
                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Stack(
                                                        children: [
                                                          InkWell(
                                                            onTap: () {
                                                              controller.setDefaultData();
                                                            },
                                                            child: const Row(
                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                              children: [
                                                                Spacer(),
                                                                Padding(
                                                                  padding: EdgeInsets.all(10),
                                                                  child: Icon(
                                                                    Icons.close,
                                                                    color: AppThemeData.lynch500,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Center(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                              children: [
                                                                SizedBox(
                                                                  height: 100,
                                                                  width: 100,
                                                                  child: Image.asset('assets/image/json.png', fit: BoxFit.fill),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                            )
                                          ],
                                        ),
                                      ),
                                      spaceH(height: 24),
                                      SizedBox(
                                        width: ScreenSize.width(100, context),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            CustomButtonWidget(
                                              padding: const EdgeInsets.symmetric(horizontal: 22),
                                              title: "Save".tr,
                                              onPress: () async {
                                                if (Constant.isDemo) {
                                                  DialogBox.demoDialogBox();
                                                } else {
                                                  if (controller.notificationServerKeyController.value.text.isNotEmpty &&
                                                      controller.webNotificationKeyController.value.text.isNotEmpty) {
                                                    Constant.waitingLoader();
                                                    Constant.constantModel!.notificationServerKey = controller.notificationServerKeyController.value.text;
                                                    Constant.constantModel!.webNotificationKey = controller.webNotificationKeyController.value.text;
                                                    Constant.constantModel!.clientIdForGoogleLogin = controller.clientIdForGoogleLoginController.value.text;
                                                    if (controller.fileName.value.isNotEmpty) {
                                                      await controller.uploadFile().then(
                                                        (value) {
                                                          Constant.constantModel!.jsonFileURL = value ?? '';
                                                        },
                                                      );
                                                    }
                                                    FireStoreUtils.setGeneralSetting(Constant.constantModel!).then((value) {
                                                      Get.back();
                                                      ShowToastDialog.successToast(" Information saved successfully.".tr);
                                                    });
                                                  } else {
                                                    ShowToastDialog.errorToast(" Missing information. Please complete all required fields.".tr);
                                                  }
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                            spaceH(),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
