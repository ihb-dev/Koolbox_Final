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

import '../../../routes/app_pages.dart';
import '../controllers/restaurant_settings_controller.dart';

class RestaurantSettingsView extends GetView<RestaurantSettingsController> {
  const RestaurantSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: RestaurantSettingsController(),
        builder: (controller) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScreenHeaderCard(
                  icon: Icons.storefront_rounded,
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
                                  padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "SUBSCRIPTION PLAN".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 12),
                                            TextCustom(
                                              title: "Do you Want to Enable Subscription Plan Feature?".tr,
                                              fontSize: 14,
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  Row(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Radio(
                                                            value: Status.active,
                                                            groupValue: controller.isSubscriptionActive.value,
                                                            onChanged: (value) {
                                                              controller.isSubscriptionActive.value = value ?? Status.active;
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
                                                      const SizedBox(
                                                        width: 16,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Radio(
                                                            value: Status.inactive,
                                                            groupValue: controller.isSubscriptionActive.value,
                                                            onChanged: (value) {
                                                              controller.isSubscriptionActive.value = value ?? Status.inactive;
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
                                            )
                                          ],
                                        ),
                                      ),
                                      spaceW(width: 24),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "VENDOR DOCUMENT VERIFICATION".tr,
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
                                                                groupValue: controller.isVendorActive.value,
                                                                onChanged: (value) {
                                                                  controller.isVendorActive.value = value ?? Status.active;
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
                                                                groupValue: controller.isVendorActive.value,
                                                                onChanged: (value) {
                                                                  controller.isVendorActive.value = value ?? Status.inactive;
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
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "SELF DELIVERY".tr,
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
                                                                groupValue: controller.isSelfDeliveryActive.value,
                                                                onChanged: (value) {
                                                                  controller.isSelfDeliveryActive.value = value ?? Status.active;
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
                                                                groupValue: controller.isSelfDeliveryActive.value,
                                                                onChanged: (value) {
                                                                  controller.isSelfDeliveryActive.value = value ?? Status.inactive;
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
                                      spaceW(width: 24),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "RESTAURANT LOCATION RADIUS".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            CustomTextFormField(
                                                textInputType: TextInputType.name,
                                                tooltipsText: "Near by restaurant fide out radius".tr,
                                                tooltipsShow: true,
                                                title: "Radius".tr,
                                                hintText: "Enter radius".tr,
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
                                                controller: controller.restaurantGlobalRadiusController.value),
                                          ],
                                        ),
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
                                        padding: const EdgeInsets.symmetric(horizontal: 22),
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
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Subscription Plan".tr.toUpperCase(),
                                        fontFamily: FontFamily.bold,
                                        fontSize: 20,
                                      ),
                                      spaceH(height: 12),
                                      TextCustom(
                                        title: "Do you Want to Enable Subscription Plan Feature?".tr,
                                        fontSize: 14,
                                      ),
                                      spaceH(height: 16),
                                      Obx(
                                        () => Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(
                                              width: 20,
                                            ),
                                            Row(
                                              children: [
                                                Row(
                                                  children: [
                                                    Radio(
                                                      value: Status.active,
                                                      groupValue: controller.isSubscriptionActive.value,
                                                      onChanged: (value) {
                                                        controller.isSubscriptionActive.value = value ?? Status.active;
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
                                                const SizedBox(
                                                  width: 16,
                                                ),
                                                Row(
                                                  children: [
                                                    Radio(
                                                      value: Status.inactive,
                                                      groupValue: controller.isSubscriptionActive.value,
                                                      onChanged: (value) {
                                                        controller.isSubscriptionActive.value = value ?? Status.inactive;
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
                                      )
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
                                        title: "Vendor Document verification".tr.toUpperCase(),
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
                                                          groupValue: controller.isVendorActive.value,
                                                          onChanged: (value) {
                                                            controller.isVendorActive.value = value ?? Status.active;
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
                                                          groupValue: controller.isVendorActive.value,
                                                          onChanged: (value) {
                                                            controller.isVendorActive.value = value ?? Status.inactive;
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
                                        title: "Self Delivery".tr.toUpperCase(),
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
                                                          groupValue: controller.isSelfDeliveryActive.value,
                                                          onChanged: (value) {
                                                            controller.isSelfDeliveryActive.value = value ?? Status.active;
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
                                                          groupValue: controller.isSelfDeliveryActive.value,
                                                          onChanged: (value) {
                                                            controller.isSelfDeliveryActive.value = value ?? Status.inactive;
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
                                        title: "Restaurant Location Radius".tr.toUpperCase(),
                                        fontFamily: FontFamily.bold,
                                        fontSize: 20,
                                      ),
                                      CustomTextFormField(
                                          textInputType: TextInputType.name,
                                          tooltipsText: "Near by restaurant fide out radius".tr,
                                          tooltipsShow: true,
                                          title: "Radius".tr,
                                          hintText: "Enter radius".tr,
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
                                          controller: controller.restaurantGlobalRadiusController.value),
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
                                        padding: const EdgeInsets.symmetric(horizontal: 22),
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
