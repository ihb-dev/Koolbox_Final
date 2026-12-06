import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/utils/screen_size.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../widget/common_ui.dart';
import '../../../routes/app_pages.dart';
import '../controllers/driver_settings_controller.dart';

class DriverSettingsView extends GetView<DriverSettingsController> {
  const DriverSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX(
        init: DriverSettingsController(),
        builder: (controller) {
          return SingleChildScrollView(
            child: Column(
              children: [
                ScreenHeaderCard(
                  icon: Icons.delivery_dining_rounded,
                  title: controller.title.value.tr,
                ),
                const SizedBox(height: 16),
                SectionCard(
                  child: controller.isLoading.value
                      ? Constant.loader()
                      : ResponsiveWidget.isDesktop(context)
                          ? Column(
                              children: [
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 20),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Driver Document verification".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      TextCustom(
                                                        title: "Status".tr,
                                                        fontSize: 14,
                                                      ),
                                                      const SizedBox(
                                                        width: 20,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.active,
                                                                groupValue: controller.isDriverActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDriverActive.value = value ?? Status.active;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Active".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                          spaceW(),
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.inactive,
                                                                groupValue: controller.isDriverActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDriverActive.value = value ?? Status.inactive;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Inactive".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 1,
                                  child: ContainerCustom(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                  ),
                                ),
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Location Radius".tr.toUpperCase(),
                                        fontFamily: FontFamily.bold,
                                        fontSize: 20,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextFormField(
                                                textInputType: TextInputType.name,
                                                tooltipsText: "Within Radius nearby drivers can be found.".tr,
                                                tooltipsShow: true,
                                                title: "Driver Radius".tr,
                                                hintText: "Driver Enter radius".tr,
                                                prefix: const Padding(
                                                  padding: EdgeInsets.all(10.0),
                                                  child: Icon(
                                                    Icons.location_on,
                                                    color: AppThemeData.lynch500,
                                                  ),
                                                ),
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                                                ],
                                                controller: controller.globalRadiusController.value),
                                          ),
                                          spaceW(width: 16),
                                          Expanded(
                                            child: CustomTextFormField(
                                                textInputType: TextInputType.number,
                                                tooltipsText: "Driver Location Update".tr,
                                                tooltipsShow: true,
                                                title: "Driver Location Update".tr,
                                                hintText: "Enter location update".tr,
                                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                prefix: const Padding(
                                                  padding: EdgeInsets.all(10.0),
                                                  child: Icon(
                                                    Icons.location_on,
                                                    color: AppThemeData.lynch500,
                                                  ),
                                                ),
                                                controller: controller.globalDriverLocationUpdateController.value),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 1,
                                  child: ContainerCustom(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                  ),
                                ),
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          TextCustom(
                                            title: "Delivery Charges".tr.toUpperCase(),
                                            fontFamily: FontFamily.bold,
                                            fontSize: 20,
                                          ),
                                          Spacer(),
                                          InkWell(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                  return CustomDialog(
                                                    title: "Delivery Charge Info".tr,
                                                    width: 500,
                                                    widgetList: [
                                                      TextCustom(
                                                        title: "• Fare per KM: Applied when delivery distance exceeds the minimum KM limit.".tr,
                                                        color: AppThemeData.lynch300,
                                                        maxLine: 3,
                                                        textAlign: TextAlign.start,
                                                      ),
                                                      SizedBox(height: 8),
                                                      TextCustom(
                                                        title: "• Minimum Charge: Applied when delivery distance is within the minimum KM limit.".tr,
                                                        color: AppThemeData.lynch300,
                                                        maxLine: 3,
                                                        textAlign: TextAlign.start,
                                                      ),
                                                      SizedBox(height: 16),
                                                      TextCustom(title: "💡 How delivery charge is calculated:".tr),
                                                      SizedBox(height: 6),
                                                      TextCustom(
                                                        title: "If distance ≤ Fare Minimum Charge with KM:".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      TextCustom(
                                                        title: "Delivery Fee = Fare Minimum Charge × Total distance of order".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      SizedBox(height: 8),
                                                      TextCustom(
                                                        title: "If distance > Fare Minimum Charge with KM:".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      TextCustom(
                                                        title: "Delivery Fee = Fare Per KM × Total distance of order".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      SizedBox(height: 12),
                                                      TextCustom(title: "📌 Example:".tr),
                                                      SizedBox(height: 6),
                                                      TextCustom(
                                                        title: "Minimum KM Limit: 3 km".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      TextCustom(
                                                        title: "Minimum Rate: ${Constant.amountShow(amount: "8")} per km".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      TextCustom(
                                                        title: "Per KM Rate:${Constant.amountShow(amount: "10")} per km".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      SizedBox(height: 6),
                                                      TextCustom(
                                                        title: "2 km → 2 × 8 =${Constant.amountShow(amount: "16")}".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                      TextCustom(
                                                        title: "5 km → 5 × 10 =${Constant.amountShow(amount: "50")}".tr,
                                                        color: AppThemeData.lynch300,
                                                      ),
                                                    ],
                                                    bottomWidgetList: [],
                                                  );
                                                },
                                              );
                                            },
                                            child: Icon(Icons.info, color: AppThemeData.lynch500),
                                          )
                                        ],
                                      ),
                                      spaceH(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare per KM".tr,
                                                hintText: "Enter Fare per KM".tr,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                                                ],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.farePerKmController.value),
                                          ),
                                          spaceW(width: 16),
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare MinCharge With KM".tr,
                                                hintText: "Enter MinCharge With KM".tr,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                                                ],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.minimumChargeWithinKmController.value),
                                          ),
                                        ],
                                      ),
                                      spaceH(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare Minimum Charge".tr,
                                                hintText: "Enter MinCharge".tr,
                                                textInputType: TextInputType.number,
                                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.fareMinimumChargeController.value),
                                          ),
                                          spaceW(width: 16),
                                          Expanded(
                                            child: Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      TextCustom(
                                                        title: "Status".tr,
                                                        fontSize: 14,
                                                      ),
                                                      const SizedBox(
                                                        width: 20,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.active,
                                                                groupValue: controller.isDeliveryChargeActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDeliveryChargeActive.value = value ?? Status.active;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Active".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                          spaceW(),
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.inactive,
                                                                groupValue: controller.isDeliveryChargeActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDeliveryChargeActive.value = value ?? Status.inactive;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Inactive".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: ScreenSize.width(100, context),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      CustomButtonWidget(
                                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                                        title: "Save".tr,
                                        onPress: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            controller.saveSettingData();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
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
                                              child: TextCustom(title: "Dashboard".tr, fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500)),
                                          const TextCustom(title: ' / ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                                          TextCustom(title: "Settings".tr, fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                                          const TextCustom(title: ' / ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                                          TextCustom(title: ' ${controller.title.value.tr} ', fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.primary500)
                                        ])
                                      ],
                                    ),
                                  ],
                                ),
                                spaceH(height: 20),
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 20),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                            title: "Driver Document verification".tr.toUpperCase(),
                                            fontFamily: FontFamily.bold,
                                            fontSize: 20,
                                          ),
                                          spaceH(height: 16),
                                          Obx(
                                            () => Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    TextCustom(
                                                      title: "Status".tr,
                                                      fontSize: 14,
                                                    ),
                                                    const SizedBox(
                                                      width: 20,
                                                    ),
                                                    Row(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.active,
                                                              groupValue: controller.isDriverActive.value,
                                                              onChanged: (value) {
                                                                controller.isDriverActive.value = value ?? Status.active;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Active".tr,
                                                              fontSize: 14,
                                                              fontFamily: FontFamily.regular,
                                                            )
                                                          ],
                                                        ),
                                                        spaceW(),
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.inactive,
                                                              groupValue: controller.isDriverActive.value,
                                                              onChanged: (value) {
                                                                controller.isDriverActive.value = value ?? Status.inactive;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Inactive".tr,
                                                              fontSize: 14,
                                                              fontFamily: FontFamily.regular,
                                                            )
                                                          ],
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 1,
                                  child: ContainerCustom(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                  ),
                                ),
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Location Radius".tr.toUpperCase(),
                                        fontFamily: FontFamily.bold,
                                        fontSize: 20,
                                      ),
                                      CustomTextFormField(
                                          textInputType: TextInputType.number,
                                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                          tooltipsText: "Within Radius nearby drivers can be found.".tr,
                                          tooltipsShow: true,
                                          title: "Driver Radius".tr,
                                          hintText: "Driver Enter radius".tr,
                                          prefix: const Padding(
                                            padding: EdgeInsets.all(10.0),
                                            child: Icon(
                                              Icons.location_on,
                                              color: AppThemeData.lynch500,
                                            ),
                                          ),
                                          controller: controller.globalRadiusController.value),
                                      spaceW(width: 16),
                                      CustomTextFormField(
                                          textInputType: TextInputType.number,
                                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                          tooltipsText: "Driver location update".tr,
                                          tooltipsShow: true,
                                          title: "Driver Location Update".tr,
                                          hintText: "Enter location update".tr,
                                          prefix: const Padding(
                                            padding: EdgeInsets.all(10.0),
                                            child: Icon(
                                              Icons.location_on,
                                              color: AppThemeData.lynch500,
                                            ),
                                          ),
                                          controller: controller.globalDriverLocationUpdateController.value),
                                      spaceW(width: 16),
                                      spaceW(width: 16),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 1,
                                  child: ContainerCustom(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                  ),
                                ),
                                Padding(
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Delivery Charges".tr.toUpperCase(),
                                        fontFamily: FontFamily.bold,
                                        fontSize: 20,
                                      ),
                                      spaceH(height: 16),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare per KM".tr,
                                                hintText: "Enter Fare per KM".tr,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                                                ],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.farePerKmController.value),
                                          ),
                                          spaceW(width: 16),
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare MinCharge With KM".tr,
                                                hintText: "Enter MinCharge With KM".tr,
                                                inputFormatters: [
                                                  FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                                                ],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.minimumChargeWithinKmController.value),
                                          ),
                                        ],
                                      ),
                                      spaceH(),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextFormField(
                                                title: "Fare Minimum Charge".tr,
                                                hintText: "Enter MinCharge".tr,
                                                textInputType: TextInputType.number,
                                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                prefix: Padding(
                                                  padding: paddingEdgeInsets(vertical: 10, horizontal: 10),
                                                  child: TextCustom(
                                                    title: '${Constant.currencyDisplaySymbol}',
                                                    color: AppThemeData.lynch500,
                                                    fontSize: 18,
                                                  ),
                                                ),
                                                controller: controller.fareMinimumChargeController.value),
                                          ),
                                          spaceW(width: 16),
                                          Expanded(
                                            child: Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      TextCustom(
                                                        title: "Status".tr,
                                                        fontSize: 14,
                                                      ),
                                                      const SizedBox(
                                                        width: 20,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.active,
                                                                groupValue: controller.isDeliveryChargeActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDeliveryChargeActive.value = value ?? Status.active;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Active".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                          spaceW(),
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.inactive,
                                                                groupValue: controller.isDeliveryChargeActive.value,
                                                                onChanged: (value) {
                                                                  controller.isDeliveryChargeActive.value = value ?? Status.inactive;
                                                                },
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Inactive".tr,
                                                                fontSize: 14,
                                                                fontFamily: FontFamily.regular,
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                spaceH(height: 20),
                                SizedBox(
                                  width: ScreenSize.width(100, context),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      CustomButtonWidget(
                                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                                        title: "Save".tr,
                                        onPress: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            controller.saveSettingData();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                )
              ],
            ),
          );
        });
  }
}
