// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../controllers/reward_setting_controller.dart';

class RewardSettingView extends GetView<RewardSettingController> {
  const RewardSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<RewardSettingController>(
      init: RewardSettingController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeaderCard(
                icon: Icons.card_giftcard_rounded,
                title: controller.title.value.tr,
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: controller.isLoading.value
                    ? Padding(
                        padding: paddingEdgeInsets(),
                        child: Constant.loader(),
                      )
                    : ResponsiveWidget.isDesktop(context)
                        ? _desktopForm(context, controller)
                        : _mobileForm(context, controller),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _desktopForm(BuildContext context, RewardSettingController controller) {
    return Padding(
      padding: paddingEdgeInsets(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Points Per Order".tr,
                  hintText: "e.g. 10".tr,
                  controller: controller.pointsPerOrderController.value,
                ),
              ),
              spaceW(width: 20),
              Expanded(
                child: CustomTextFormField(
                  title: "Conversion Rate (Points = 1 ${Constant.currencyModel?.symbol ?? '\$'})".tr,
                  hintText: "e.g. 100".tr,
                  controller: controller.conversionRateController.value,
                ),
              ),
            ],
          ),
          spaceH(height: 24),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Minimum Redemption Points".tr,
                  hintText: "e.g. 500".tr,
                  controller: controller.minRedemptionController.value,
                ),
              ),
              spaceW(width: 20),
              Expanded(
                child: CustomTextFormField(
                  title: "Minimum Order Amount".tr,
                  hintText: "e.g. 10".tr,
                  controller: controller.minOrderAmountController.value,
                ),
              ),
            ],
          ),
          spaceH(height: 24),
          _statusRadios(controller),
          spaceH(height: 8),
          _helperNote(),
          spaceH(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButtonWidget(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                title: "Save".tr,
                onPress: () async {
                  if (Constant.isDemo) {
                    DialogBox.demoDialogBox();
                  } else {
                    controller.saveData();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mobileForm(BuildContext context, RewardSettingController controller) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: FontFamily.bold),
                spaceH(height: 2),
                Row(children: [
                  InkWell(
                    onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                    child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                  ),
                  const TextCustom(title: ' / ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                  TextCustom(title: "Settings".tr, fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                  const TextCustom(title: ' / ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                  TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.primary500),
                ]),
              ],
            ),
          ],
        ),
        spaceH(height: 20),
        Padding(
          padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextFormField(
                title: "Points Per Order".tr,
                hintText: "e.g. 10".tr,
                controller: controller.pointsPerOrderController.value,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Conversion Rate (Points = 1 ${Constant.currencyModel?.symbol ?? '\$'})".tr,
                hintText: "e.g. 100".tr,
                controller: controller.conversionRateController.value,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Minimum Redemption Points".tr,
                hintText: "e.g. 500".tr,
                controller: controller.minRedemptionController.value,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Minimum Order Amount".tr,
                hintText: "e.g. 10".tr,
                controller: controller.minOrderAmountController.value,
              ),
              spaceH(height: 16),
              _statusRadios(controller),
              spaceH(height: 8),
              _helperNote(),
              spaceH(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtonWidget(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    title: "Save".tr,
                    onPress: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        controller.saveData();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusRadios(RewardSettingController controller) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextCustom(
            title: "Status".tr,
            fontSize: 14,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Row(
                children: [
                  Radio(
                    value: Status.active,
                    groupValue: controller.isActive.value,
                    onChanged: (value) {
                      controller.isActive.value = value ?? Status.active;
                    },
                    activeColor: AppThemeData.primary500,
                  ),
                  TextCustom(
                    title: "Active".tr,
                    fontSize: 14,
                    fontFamily: FontFamily.regular,
                  ),
                ],
              ),
              spaceW(),
              Row(
                children: [
                  Radio(
                    value: Status.inactive,
                    groupValue: controller.isActive.value,
                    onChanged: (value) {
                      controller.isActive.value = value ?? Status.inactive;
                    },
                    activeColor: AppThemeData.primary500,
                  ),
                  TextCustom(
                    title: "Inactive".tr,
                    fontSize: 14,
                    fontFamily: FontFamily.regular,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _helperNote() {
    return TextCustom(
      title:
          "Customer earns a fixed number of points on every completed order. Points convert to wallet balance based on the conversion rate (e.g. 100 points = 1 ${Constant.currencyModel?.symbol ?? '\$'})."
              .tr,
      fontSize: 12,
      fontFamily: FontFamily.regular,
      color: AppThemeData.lynch500,
    );
  }
}
