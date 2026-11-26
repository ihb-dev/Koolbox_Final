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
import '../controllers/batching_setting_controller.dart';

// ---- Tooltip texts (shown by the info icon next to each field title) ----
const String _tipRestaurantPickup = "The two pickup restaurants must be within this distance of each other. \n"
    "Example: 1.0 km means if Restaurant A and B are more than 1 km apart, \n"
    "the orders will NOT be batched. Tighter = fewer batches, faster food.";

const String _tipCustomerDetour = "The two drop-off addresses must be within this distance of each other. \n"
    "Example: 2.0 km means if Customer A and B live more than 2 km apart, \n"
    "orders will NOT be batched. Tighter = happier first customer.";

const String _tipDriverToRestaurant = "The NEW restaurant must be within this distance from the driver's CURRENT location. \n"
    "Prevents drivers from having to reverse direction. \n"
    "Example: 1.5 km — new restaurant farther than this is skipped.";

const String _tipPrepGap = "Both restaurants' food must be ready within this many minutes of each other. \n"
    "Example: 5 — if Restaurant A's food is ready in 2 min and B's in 10 min, \n"
    "the 8-min gap is too big and the orders won't be batched.";

const String _tipMaxOrders = "Maximum number of orders a single driver can carry at the same time. \n"
    "Recommended: 2 to start, max 3. Going higher causes ratings to drop.";

const String _tipMinOrderAmount = "Orders below this amount will NOT be batched — they get a dedicated driver. \n"
    "Tiny orders aren't worth the operational complexity of stacking.";

class BatchingSettingView extends GetView<BatchingSettingController> {
  const BatchingSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<BatchingSettingController>(
      init: BatchingSettingController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeaderCard(
                icon: Icons.delivery_dining_rounded,
                title: controller.title.value.tr,
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: controller.isLoading.value
                    ? Padding(padding: paddingEdgeInsets(), child: Constant.loader())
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

  // ------------------------------------------------------------
  // DESKTOP
  // ------------------------------------------------------------
  Widget _desktopForm(BuildContext context, BatchingSettingController controller) {
    return Padding(
      padding: paddingEdgeInsets(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel("Status".tr),
          spaceH(height: 8),
          _statusRadios(controller),
          spaceH(height: 24),
          _sectionLabel("Distance Gates".tr),
          spaceH(height: 8),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Restaurant-to-Restaurant Radius".tr,
                  hintText: "e.g. 1.0".tr,
                  controller: controller.restaurantPickupRadiusController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipRestaurantPickup,
                ),
              ),
              spaceW(width: 20),
              Expanded(
                child: CustomTextFormField(
                  title: "Customer Detour Radius".tr,
                  hintText: "e.g. 2.0".tr,
                  controller: controller.customerDropDetourController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipCustomerDetour,
                ),
              ),
            ],
          ),
          spaceH(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Driver-to-Restaurant Radius".tr,
                  hintText: "e.g. 1.5".tr,
                  controller: controller.driverToRestaurantRadiusController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipDriverToRestaurant,
                ),
              ),
              spaceW(width: 20),
              Expanded(child: const SizedBox()),
            ],
          ),
          spaceH(height: 24),
          _sectionLabel("Time Gates (Minutes)".tr),
          spaceH(height: 8),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Max Prep Time Gap".tr,
                  hintText: "e.g. 5".tr,
                  controller: controller.maxPrepTimeGapController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipPrepGap,
                ),
              ),
              spaceW(width: 20),
              Expanded(child: const SizedBox()),
            ],
          ),
          spaceH(height: 24),
          _sectionLabel("Limits".tr),
          spaceH(height: 8),
          Row(
            children: [
              Expanded(
                child: CustomTextFormField(
                  title: "Max Orders Per Driver".tr,
                  hintText: "e.g. 2".tr,
                  controller: controller.maxOrdersPerDriverController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipMaxOrders,
                ),
              ),
              spaceW(width: 20),
              Expanded(
                child: CustomTextFormField(
                  title: "Min Order Amount to Batch".tr,
                  hintText: "e.g. 200".tr,
                  controller: controller.minOrderAmountController.value,
                  tooltipsShow: true,
                  tooltipsText: _tipMinOrderAmount,
                ),
              ),
            ],
          ),
          spaceH(height: 16),
          _helperNote(),
          spaceH(height: 16),
          _saveRow(controller),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // MOBILE
  // ------------------------------------------------------------
  Widget _mobileForm(BuildContext context, BatchingSettingController controller) {
    return Column(
      children: [
        Row(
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
              _sectionLabel("Status".tr),
              spaceH(height: 8),
              _statusRadios(controller),
              spaceH(height: 24),
              _sectionLabel("Distance Gates".tr),
              spaceH(height: 8),
              CustomTextFormField(
                title: "Restaurant-to-Restaurant Radius".tr,
                hintText: "e.g. 1.0".tr,
                controller: controller.restaurantPickupRadiusController.value,
                tooltipsShow: true,
                tooltipsText: _tipRestaurantPickup,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Customer Detour Radius".tr,
                hintText: "e.g. 2.0".tr,
                controller: controller.customerDropDetourController.value,
                tooltipsShow: true,
                tooltipsText: _tipCustomerDetour,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Driver-to-Restaurant Radius".tr,
                hintText: "e.g. 1.5".tr,
                controller: controller.driverToRestaurantRadiusController.value,
                tooltipsShow: true,
                tooltipsText: _tipDriverToRestaurant,
              ),
              spaceH(height: 24),
              _sectionLabel("Time Gates (Minutes)".tr),
              spaceH(height: 8),
              CustomTextFormField(
                title: "Max Prep Time Gap".tr,
                hintText: "e.g. 5".tr,
                controller: controller.maxPrepTimeGapController.value,
                tooltipsShow: true,
                tooltipsText: _tipPrepGap,
              ),
              spaceH(height: 24),
              _sectionLabel("Limits".tr),
              spaceH(height: 8),
              CustomTextFormField(
                title: "Max Orders Per Driver".tr,
                hintText: "e.g. 2".tr,
                controller: controller.maxOrdersPerDriverController.value,
                tooltipsShow: true,
                tooltipsText: _tipMaxOrders,
              ),
              spaceH(height: 16),
              CustomTextFormField(
                title: "Min Order Amount to Batch".tr,
                hintText: "e.g. 200".tr,
                controller: controller.minOrderAmountController.value,
                tooltipsShow: true,
                tooltipsText: _tipMinOrderAmount,
              ),
              spaceH(height: 16),
              _helperNote(),
              spaceH(height: 16),
              _saveRow(controller),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // SHARED CHUNKS
  // ------------------------------------------------------------
  Widget _sectionLabel(String text) {
    return TextCustom(
      title: text,
      fontSize: 14,
      fontFamily: FontFamily.bold,
      color: AppThemeData.primary500,
    );
  }

  Widget _statusRadios(BatchingSettingController controller) {
    return Obx(
      () => Row(
        children: [
          Row(children: [
            Radio(
              value: Status.active,
              groupValue: controller.isActive.value,
              onChanged: (v) => controller.isActive.value = v ?? Status.active,
              activeColor: AppThemeData.primary500,
            ),
            TextCustom(title: "Active".tr, fontSize: 14, fontFamily: FontFamily.regular),
          ]),
          spaceW(),
          Row(children: [
            Radio(
              value: Status.inactive,
              groupValue: controller.isActive.value,
              onChanged: (v) => controller.isActive.value = v ?? Status.inactive,
              activeColor: AppThemeData.primary500,
            ),
            TextCustom(title: "Inactive".tr, fontSize: 14, fontFamily: FontFamily.regular),
          ]),
        ],
      ),
    );
  }

  Widget _helperNote() {
    return TextCustom(
      title:
          "Order batching lets a platform driver pick up multiple nearby orders at once. Self-delivery drivers are always excluded. Tighter radii = fewer batches but happier customers."
              .tr,
      fontSize: 12,
      fontFamily: FontFamily.regular,
      color: AppThemeData.lynch500,
    );
  }

  Widget _saveRow(BatchingSettingController controller) {
    return Row(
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
    );
  }
}
