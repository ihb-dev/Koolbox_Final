// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/add_restaurant_screen/views/widget/upload_document.dart';
import 'package:restaurant/app/modules/all_orders/views/all_orders_view.dart';
import 'package:restaurant/app/modules/driver_details/views/driver_details_views.dart';
import 'package:restaurant/app/modules/edit_profile_screen/views/edit_profile_screen_view.dart';
import 'package:restaurant/app/modules/help/views/help_view.dart';
import 'package:restaurant/app/modules/language_screen/views/language_screen_view.dart';
import 'package:restaurant/app/modules/login_screen/views/login_screen_view.dart';
import 'package:restaurant/app/modules/my_bank/views/my_bank_view.dart';
import 'package:restaurant/app/modules/my_wallet/views/my_wallet_view.dart';
import 'package:restaurant/app/modules/notification_screen/views/notification_screen_view.dart';
import 'package:restaurant/app/modules/privacy_policy_screen/views/privacy_policy_screen_view.dart';
import 'package:restaurant/app/modules/profile_screen/controllers/profile_screen_controller.dart';
import 'package:restaurant/app/modules/referral_screen/views/referral_screen_view.dart';
import 'package:restaurant/app/modules/review_screen/views/review_screen_view.dart';
import 'package:restaurant/app/modules/statement_screen/views/statement_view.dart';
import 'package:restaurant/app/modules/subscription_plans/views/subscription_plans_view.dart';
import 'package:restaurant/app/modules/your_subscription/views/your_subscription_view.dart';
import 'package:restaurant/app/routes/app_pages.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/custom_dialog_box.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/themes/screen_size.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import '../../../../constant/show_toast_dialogue.dart';

class ProfileScreenView extends StatelessWidget {
  const ProfileScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: ProfileScreenController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.1, 0.3],
                    colors: themeChange.isDarkTheme()
                        ? [Color(0xff180202), Color(0xff1C1C22)]
                        : [Color(0xffFDE7E7), Color(0xffFAFAFA)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                systemOverlayStyle: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                ),
                backgroundColor: Colors.transparent,
                forceMaterialTransparency: true,
                centerTitle: false,
                title: TextCustom(
                  title: "My Profile".tr,
                  fontSize: 28,
                  maxLine: 2,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey100
                      : AppThemeData.grey1000,
                  fontFamily: FontFamily.bold,
                  textAlign: TextAlign.start,
                ),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: paddingEdgeInsets(vertical: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title:
                            "Manage your personal information and settings here."
                                .tr,
                        fontSize: 16,
                        maxLine: 2,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey400
                            : AppThemeData.grey600,
                        fontFamily: FontFamily.regular,
                        textAlign: TextAlign.start,
                      ),
                      spaceH(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => NetworkImageWidget(
                              imageUrl: controller.ownerModel.value.profileImage
                                  .toString(),
                              height: 116,
                              width: 116,
                              borderRadius: 200,
                              fit: BoxFit.cover,
                              isProfile: true,
                            ),
                          ),
                          spaceW(width: 28),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Obx(
                                () => SizedBox(
                                  width: ScreenSize.width(50, context),
                                  child: TextCustom(
                                    title: controller.ownerModel.value
                                        .fullNameString(),
                                    fontFamily: FontFamily.bold,
                                    fontSize: 18,
                                    textAlign: TextAlign.start,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: ScreenSize.width(50, context),
                                child: TextCustom(
                                  title: controller.ownerModel.value.email
                                      .toString(),
                                  fontSize: 14,
                                  fontFamily: FontFamily.light,
                                  textAlign: TextAlign.start,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey400
                                      : AppThemeData.grey600,
                                ),
                              ),
                              spaceH(height: 24),
                              RoundShapeButton(
                                titleWidget: TextCustom(
                                  title: "Edit Profile".tr,
                                  fontSize: 14,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey50
                                      : AppThemeData.grey50,
                                ),
                                title: "",
                                buttonColor: AppThemeData.primary300,
                                buttonTextColor: AppThemeData.primaryWhite,
                                onTap: () async {
                                  final value = await Get.to(
                                      () => EditProfileScreenView());
                                  if (value == true) {
                                    controller.getData();
                                  }
                                },
                                size: Size(140, 42),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Constant.isSubscriptionEnable
                          ? controller.isSubscriptionActive
                              ? currentSubscriptionContainer(
                                  controller,
                                  themeChange,
                                )
                              : upgradeToPremiumContainer(themeChange)
                          : SizedBox(),
                      labelWidget(name: "Services".tr),
                      controller.showSelfDelivery
                          ? Padding(
                              padding:
                                  paddingEdgeInsets(horizontal: 0, vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey900
                                          : AppThemeData.grey50,
                                    ),
                                    height: 46,
                                    width: 46,
                                    child: Center(
                                      child: SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: SvgPicture.asset(
                                          "assets/icons/ic_selfdelivery.svg",
                                          color: AppThemeData.pending400,
                                        ),
                                      ),
                                    ),
                                  ),
                                  spaceW(),
                                  TextCustom(
                                    title: "SelfDelivery".tr,
                                    fontSize: 16,
                                    fontFamily: FontFamily.bold,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey50
                                        : AppThemeData.grey1000,
                                  ),
                                  Spacer(),
                                  SizedBox(
                                    height: 26,
                                    child: FittedBox(
                                      child: CupertinoSwitch(
                                        activeTrackColor:
                                            AppThemeData.primary300,
                                        value: controller.isSelfDelivery.value,
                                        onChanged: (value) {
                                          if (Constant.vendorModel != null) {
                                            controller.isSelfDelivery.value =
                                                value;
                                            controller
                                                .isSelfDeliveryRestaurant();
                                          } else {
                                            ShowToastDialog.toast(
                                                "First Add your restaurant to change Status."
                                                    .tr);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : SizedBox(),
                      controller.showSelfDeliveryDriver
                          ? GestureDetector(
                              child: rowWidget(
                                  name: "Drivers".tr,
                                  icon: "assets/icons/ic_drivers.svg"),
                              onTap: () {
                                Get.to(() => DriverDetailsViews());
                              },
                            )
                          : SizedBox(),
                      InkWell(
                        child: rowWidget(
                            name: "My Wallet".tr,
                            icon: "assets/icons/ic_wallet_2.svg"),
                        onTap: () {
                          Get.to(() => MyWalletView());
                        },
                      ),
                      InkWell(
                        child: rowWidget(
                            name: "My bank".tr,
                            icon: "assets/icons/ic_bank.svg"),
                        onTap: () {
                          Get.to(() => MyBankView());
                        },
                      ),
                      if (Constant.isDocumentVerificationEnable == true)
                        InkWell(
                          child: rowWidget(
                              name: "Document".tr,
                              icon: "assets/icons/ic_document.svg",
                              iconColor: AppThemeData.success300),
                          onTap: () {
                            Get.to(() => UploadDocumentView());
                          },
                        ),
                      InkWell(
                        child: rowWidget(
                            name: "All Orders".tr,
                            icon: "assets/icons/ic_order.svg",
                            iconColor: AppThemeData.info300),
                        onTap: () {
                          Get.to(() => AllOrdersView());
                        },
                      ),
                      if (Constant.isSubscriptionEnable &&
                          controller.isSubscriptionActive)
                        InkWell(
                          child: rowWidget(
                              name: "Your Subscription".tr,
                              icon: "assets/icons/ic_subscription.svg",
                              iconColor: AppThemeData.pending400),
                          onTap: () {
                            Get.to(() => YourSubscriptionView());
                          },
                        ),
                      InkWell(
                        child: rowWidget(
                            name: "Notifications".tr,
                            icon: "assets/icons/ic_bell_2.svg"),
                        onTap: () {
                          Get.to(() => NotificationScreenView());
                        },
                      ),
                      InkWell(
                        child: rowWidget(
                            name: "Order Statement".tr,
                            icon: "assets/icons/ic_downlod.svg",
                            iconColor: AppThemeData.accent300),
                        onTap: () {
                          Get.to(() => StatementView());
                        },
                      ),
                      InkWell(
                        child: rowWidget(
                            name: "Refer & Earn".tr,
                            icon: "assets/icons/ic_refer.svg",
                            iconColor: AppThemeData.primary300),
                        onTap: () {
                          Get.to(() => ReferralScreenView());
                        },
                      ),
                      InkWell(
                        child: rowWidget(
                            name: "Reviews".tr,
                            icon: "assets/icons/ic_star.svg"),
                        onTap: () {
                          Get.to(() => ReviewScreenView());
                        },
                      ),
                      labelWidget(name: "About".tr),
                      InkWell(
                        onTap: () {
                          Get.to(() => PrivacyPolicyScreenView(
                              title: "Privacy & Policy".tr,
                              htmlData: Constant.privacyPolicy));
                        },
                        child: rowWidget(
                            name: "Privacy & Policy".tr,
                            icon: "assets/icons/ic_privacy_policy.svg"),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => PrivacyPolicyScreenView(
                              title: "AboutApp".tr,
                              htmlData: Constant.aboutApp));
                        },
                        child: rowWidget(
                            name: "AboutApp".tr,
                            icon: "assets/icons/ic_about_app.svg"),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => PrivacyPolicyScreenView(
                              title: "Terms & Condition".tr,
                              htmlData: Constant.termsAndConditions));
                        },
                        child: rowWidget(
                            name: "Terms & Condition".tr,
                            icon: "assets/icons/ic_term_condition.svg"),
                      ),
                      InkWell(
                        child: rowWidget(
                            name: "Help & Support".tr,
                            icon: "assets/icons/ic_help.svg",
                            iconColor: AppThemeData.primary300),
                        onTap: () {
                          Get.to(() => HelpView());
                        },
                      ),
                      labelWidget(name: "App Settings".tr),
                      Padding(
                        padding: paddingEdgeInsets(horizontal: 0, vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey900
                                      : AppThemeData.grey50),
                              height: 46,
                              width: 46,
                              child: Center(
                                child: SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: SvgPicture.asset(
                                      "assets/icons/ic_theme.svg"),
                                ),
                              ),
                            ),
                            spaceW(),
                            TextCustom(
                              title: "Dark Mode".tr,
                              fontSize: 16,
                              fontFamily: FontFamily.bold,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
                            Spacer(),
                            SizedBox(
                              height: 26,
                              child: FittedBox(
                                child: CupertinoSwitch(
                                  activeTrackColor: AppThemeData.primary300,
                                  value:
                                      themeChange.isDarkTheme() ? true : false,
                                  onChanged: (value) {
                                    themeChange.darkTheme = value ? 0 : 1;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Get.to(() => LanguageScreenView());
                        },
                        child: rowWidget(
                            name: "Language".tr,
                            icon: "assets/icons/ic_language.svg"),
                      ),
                      InkWell(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return CustomDialogBox(
                                themeChange: themeChange,
                                title: "Delete Account".tr,
                                descriptions:
                                    "Your account will be deleted permanently. Your Data will not be Restored Again"
                                        .tr,
                                positiveString: "Delete".tr,
                                negativeString: "Cancel".tr,
                                positiveClick: () async {
                                  Navigator.pop(context);
                                  await controller.deleteUserAccount();
                                  await FirebaseAuth.instance.signOut();
                                  Get.offAllNamed(Routes.LANDING_SCREEN);
                                  ShowToastDialog.toast(
                                      "Account Deleted Successfully..");
                                },
                                negativeClick: () => Navigator.pop(context),
                                img: Image.asset(
                                  "assets/animation/am_delete.gif",
                                  height: 64,
                                  width: 64,
                                ),
                                positiveButtonColor: AppThemeData.primary300,
                                positiveButtonTextColor:
                                    AppThemeData.primaryWhite,
                                negativeButtonColor: themeChange.isDarkTheme()
                                    ? AppThemeData.grey1000
                                    : AppThemeData.grey50,
                                negativeButtonTextColor:
                                    themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                negativeButtonBorderColor:
                                    themeChange.isDarkTheme()
                                        ? AppThemeData.grey600
                                        : AppThemeData.grey400,
                              );
                            },
                          );
                        },
                        child: rowWidget(
                          name: "Delete Account".tr,
                          icon: "assets/icons/ic_delete.svg",
                          textColor: AppThemeData.danger300,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return CustomDialogBox(
                                  themeChange: themeChange,
                                  title: "Logout".tr,
                                  descriptions:
                                      "Logging out will require you to sign in again to access your account."
                                          .tr,
                                  positiveString: "Log out".tr,
                                  negativeString: "Cancel".tr,
                                  positiveClick: () async {
                                    await FirebaseAuth.instance.signOut();
                                    Constant.ownerModel = null;
                                    if (Constant.vendorModel != null) {
                                      Constant.vendorModel = null;
                                    }

                                    Navigator.pop(context);
                                    Get.offAll(LoginScreenView());
                                  },
                                  negativeClick: () {
                                    Navigator.pop(context);
                                  },
                                  img: Image.asset(
                                    "assets/animation/exit.gif",
                                    height: 64,
                                    width: 64,
                                  ),
                                  positiveButtonColor: AppThemeData.primary300,
                                  positiveButtonTextColor:
                                      AppThemeData.primaryWhite,
                                  negativeButtonColor: themeChange.isDarkTheme()
                                      ? AppThemeData.grey1000
                                      : AppThemeData.grey50,
                                  negativeButtonTextColor:
                                      themeChange.isDarkTheme()
                                          ? AppThemeData.grey100
                                          : AppThemeData.grey900,
                                  negativeButtonBorderColor:
                                      themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                );
                              });
                        },
                        child: rowWidget(
                            name: "Logout".tr,
                            icon: "assets/icons/ic_exit.svg",
                            textColor: AppThemeData.danger300),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  GestureDetector currentSubscriptionContainer(
      ProfileScreenController controller, themeChange) {
    return GestureDetector(
      onTap: () {
        Get.to(() => SubscriptionPlansView(isFromProfile: true));
      },
      child: Container(
        margin: EdgeInsets.only(top: 16),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: themeChange.isDarkTheme()
                ? AppThemeData.primary600
                : AppThemeData.primary50,
            border: Border.all(color: AppThemeData.primary300)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                NetworkImageWidget(
                  imageUrl: controller.ownerModel.value.subscriptionPlan!.image
                      .toString(),
                  height: 32,
                  width: 32,
                  borderRadius: 100,
                ),
                spaceW(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: controller.ownerModel.value.subscriptionPlan!.title
                          .toString(),
                      fontSize: 18,
                      fontFamily: FontFamily.bold,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.primaryWhite
                          : AppThemeData.primaryBlack,
                    ),
                    TextCustom(
                      title: Constant.amountShow(
                          amount: controller
                              .ownerModel.value.subscriptionPlan!.price
                              .toString()),
                      fontSize: 16,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey300
                          : AppThemeData.grey700,
                      fontFamily: FontFamily.medium,
                    ),
                  ],
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color:
                          (controller.ownerModel.value.subscriptionExpiryDate ==
                                      null ||
                                  controller
                                      .ownerModel.value.subscriptionExpiryDate!
                                      .toDate()
                                      .isAfter(DateTime.now()))
                              ? AppThemeData.success300
                              : AppThemeData.danger300,
                      borderRadius: BorderRadius.circular(8)),
                  child: TextCustom(
                    title: (controller
                                    .ownerModel.value.subscriptionExpiryDate ==
                                null ||
                            controller.ownerModel.value.subscriptionExpiryDate!
                                .toDate()
                                .isAfter(DateTime.now()))
                        ? "Active".tr
                        : "Expired".tr,
                    fontSize: 12,
                    fontFamily: FontFamily.medium,
                    color: AppThemeData.primaryWhite,
                  ),
                )
              ],
            ),
            Divider(
              color: themeChange.isDarkTheme()
                  ? AppThemeData.primary400
                  : AppThemeData.primary100,
            ),
            subscriptionFeatureRow(
                themeChange: themeChange,
                //     title:
                // "Accept up to ${controller.ownerModel.value.subscriptionPlan!.totalOrders == "-1" ? "Unlimited" : controller.ownerModel.value.subscriptionPlan!.totalOrders} orders",
                title: "accept_orders".trParams({
                  "count": controller
                              .ownerModel.value.subscriptionPlan!.totalOrders ==
                          "-1"
                      ? "Unlimited"
                      : controller
                          .ownerModel.value.subscriptionPlan!.totalOrders
                          .toString()
                }),
                icon: "assets/icons/ic_order_2.svg"),
            spaceH(height: 2),
            subscriptionFeatureRow(
                themeChange: themeChange,
                title: "add_menu_items".trParams({
                  "count": controller.ownerModel.value.subscriptionPlan!
                              .totalProducts ==
                          "-1"
                      ? "Unlimited"
                      : controller
                          .ownerModel.value.subscriptionPlan!.totalProducts
                          .toString()
                }),
                // title:
                //     "Add up to ${controller.ownerModel.value.subscriptionPlan!.totalProducts == "-1" ? "Unlimited" : controller.ownerModel.value.subscriptionPlan!.totalProducts} menu items",
                icon: "assets/icons/ic_product.svg"),
            spaceH(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  controller.ownerModel.value.subscriptionPlan!.isSelfDelivery!
                      ? "assets/icons/ic_check.svg"
                      : "assets/icons/ic_close.svg",
                  height: 20,
                  width: 20,
                ),
                SizedBox(width: 6),
                TextCustom(
                  title: controller
                          .ownerModel.value.subscriptionPlan!.isSelfDelivery!
                      ? "Self delivery Available"
                      : "Self delivery Not Included",
                  fontSize: 14,
                  fontFamily: FontFamily.medium,
                  maxLine: 1,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey400
                      : AppThemeData.grey700,
                ),
              ],
            ),
            spaceH(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  controller.ownerModel.value.subscriptionPlan!
                          .isAdminCommissionDeduct!
                      ? "assets/icons/ic_check.svg"
                      : "assets/icons/ic_close.svg",
                  height: 20,
                  width: 20,
                ),
                SizedBox(width: 6),
                TextCustom(
                  title: controller.ownerModel.value.subscriptionPlan!
                          .isAdminCommissionDeduct!
                      ? "Admin Commission Apply".tr
                      : "No Admin Commission".tr,
                  fontSize: 14,
                  fontFamily: FontFamily.medium,
                  maxLine: 1,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey400
                      : AppThemeData.grey700,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  GestureDetector upgradeToPremiumContainer(themeChange) {
    return GestureDetector(
      onTap: () {
        Get.to(() => SubscriptionPlansView(isFromProfile: true));
      },
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(colors: [
            AppThemeData.accent200,
            AppThemeData.accent400,
          ], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(
            color: themeChange.isDarkTheme()
                ? const Color(0xff4B5563)
                : const Color(0xffC7D2FE),
          ),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: AppThemeData.accent500,
                  size: 28,
                ),
                spaceW(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Upgrade to Premium".tr,
                        fontSize: 18,
                        fontFamily: FontFamily.bold,
                        color: AppThemeData.primaryWhite,
                      ),
                      const SizedBox(height: 4),
                      TextCustom(
                        title:
                            "Unlock more products, orders & advanced features"
                                .tr,
                        fontSize: 14,
                        maxLine: 2,
                        textAlign: TextAlign.start,
                        fontFamily: FontFamily.medium,
                        color: AppThemeData.primaryWhite,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Row subscriptionFeatureRow(
    {required themeChange, required String title, required String icon}) {
  return Row(
    children: [
      SvgPicture.asset(
        icon,
        height: 20,
        width: 20,
        colorFilter: ColorFilter.mode(
            themeChange.isDarkTheme()
                ? AppThemeData.grey400
                : AppThemeData.grey700,
            BlendMode.srcIn),
      ),
      spaceW(width: 8),
      TextCustom(
        title: title,
        fontSize: 14,
        maxLine: 1,
        fontFamily: FontFamily.medium,
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey400
            : AppThemeData.grey700,
      ),
      spaceW(width: 12),
    ],
  );
}

Padding labelWidget({required String name}) {
  try {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child: TextCustom(
        title: name.tr,
        fontSize: 16,
        fontFamily: FontFamily.medium,
      ),
    );
  } catch (e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 20),
      child:
          TextCustom(title: "Label Error".tr, fontSize: 16, color: Colors.red),
    );
  }
}

Padding rowWidget({
  required String name,
  required String icon,
  Color? iconColor,
  Color? textColor,
}) {
  try {
    final themeChange = Provider.of<DarkThemeProvider>(Get.context!);

    return Padding(
      padding: paddingEdgeInsets(horizontal: 0, vertical: 4),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey900
                  : AppThemeData.grey50,
            ),
            height: 46,
            width: 46,
            child: Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: SvgPicture.asset(icon, color: iconColor),
              ),
            ),
          ),
          spaceW(),
          TextCustom(
            title: name.tr,
            fontSize: 16,
            fontFamily: FontFamily.bold,
            color: textColor ??
                (themeChange.isDarkTheme()
                    ? AppThemeData.grey50
                    : AppThemeData.grey1000),
          ),
          const Spacer(),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppThemeData.grey500,
            size: 15,
          )
        ],
      ),
    );
  } catch (e) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red),
          SizedBox(width: 8),
          TextCustom(
            title: "Error loading row".tr,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
