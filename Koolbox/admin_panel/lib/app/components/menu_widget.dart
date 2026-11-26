// ignore_for_file: depend_on_referenced_packages, deprecated_member_use
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/setting_screen/controllers/setting_screen_controller.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

class MenuWidget extends StatefulWidget {
  /// When `true` the widget is shown inside a [Drawer] (mobile) and
  /// does NOT share the persisted [ScrollController] to avoid the
  /// "attached to multiple scroll views" error.
  final bool isDrawer;

  const MenuWidget({super.key, this.isDrawer = false});

  @override
  State<MenuWidget> createState() => _MenuWidgetState();
}

class _MenuWidgetState extends State<MenuWidget> {
  ScrollController? _scrollCtrl;

  @override
  void initState() {
    super.initState();
    if (!widget.isDrawer) {
      final sc = Get.put(SettingScreenController());
      _scrollCtrl = sc.buildMenuScrollController();
    }
  }

  @override
  void dispose() {
    _scrollCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    SettingScreenController settingScreenController = Get.put(SettingScreenController());
    bool showAll() => settingScreenController.searchQuery.value.isEmpty;
    bool matches(String title) {
      final query = settingScreenController.searchQuery.value.toLowerCase();
      return title.toLowerCase().contains(query);
    }

    return Container(
      color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
      width: 270,
      height: 1.sh,
      child: Obx(
        () {
          bool hasSearchResult = showAll() ||
              matches("Dashboard") ||
              matches("Orders") ||
              matches("Customers") ||
              matches("Restaurant") ||
              matches("Owner") ||
              matches("Delivery Boy") ||
              matches("Verify Delivery Boy") ||
              matches("Foods") ||
              matches("Cuisine") ||
              matches("Categories") ||
              matches("Roles") ||
              matches("Employee") ||
              matches("Offer") ||
              matches("Support") ||
              matches("Subscription") ||
              matches("Zone") ||
              matches("Payout") ||
              matches("Banner") ||
              matches("Documents") ||
              matches("Email Templates") ||
              matches("Onboarding") ||
              matches("Push Notifications") ||
              matches("Finance Settings") ||
              matches("Policy Settings") ||
              matches("Settings") ||
              settingScreenController.filteredSettings.isNotEmpty;

          return Column(
            children: [
              if (!ResponsiveWidget.isDesktop(context)) ...{
                14.height,
                InkWell(
                  onTap: () {
                    Get.offAllNamed(Routes.DASHBOARD_SCREEN);
                  },
                  child: Center(
                    child: Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/image/logo.png",
                                  height: 34,
                                ),
                                spaceW(),
                                TextCustom(
                                  title: '${Constant.appName}',
                                  color: AppThemeData.primary500,
                                  fontSize: 25,
                                  fontFamily: FontFamily.titleBold,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                14.height,
                Divider(color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
              },
              Container(
                height: 54,
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: CustomTextFormField(
                  hintText: "Search here".tr,
                  title: "",
                  controller: settingScreenController.searchController.value,
                  onChanged: (value) {
                    settingScreenController.searchQuery.value = value;
                  },
                  prefix: Icon(Icons.search, color: AppThemeData.lynch400),
                  suffix: settingScreenController.searchQuery.value.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            settingScreenController.searchController.value.clear();
                            settingScreenController.searchQuery.value = "";
                          },
                          icon: Icon(Icons.clear, color: AppThemeData.lynch400),
                        ),
                ),
              ),
              Expanded(
                child: hasSearchResult
                    ? SingleChildScrollView(
                        controller: _scrollCtrl,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.text,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              if (Constant.checkPermission("Dashboard", "isView") && (showAll() || matches("Dashboard")))
                                ListItem(
                                  buttonTitle: "Dashboard".tr,
                                  icon: "assets/icons/ic_home_2.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.DASHBOARD_SCREEN);
                                  },
                                  isSelected: Get.currentRoute == Routes.DASHBOARD_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Orders", "isView") && (showAll() || matches("Orders")))
                                ListItem(
                                  buttonTitle: "Orders".tr,
                                  icon: "assets/icons/ic_notepad.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.ORDERS);
                                  },
                                  isSelected: Get.currentRoute == Routes.ORDERS,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Customer", "isView") && (showAll() || matches("Customers")))
                                ListItem(
                                  buttonTitle: "Customers".tr,
                                  icon: "assets/icons/ic_users.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.CUSTOMER_SCREEN);
                                  },
                                  isSelected: Get.currentRoute == Routes.CUSTOMER_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if ((Constant.checkPermission("Owner", "isView") ||
                                      Constant.checkPermission("Restaurant", "isView") ||
                                      Constant.checkPermission("New Restaurant Join Request", "isView")) &&
                                  (showAll() || matches("Restaurant Management") || matches("Owner") || matches("Restaurant") || matches("New Restaurant Join Request")))
                                ListTile(
                                    title: TextCustom(
                                  title: "RESTAURANT MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Owner", "isView") && (showAll() || matches("Restaurant Management") || matches("Owner")))
                                ListItem(
                                  onPress: () async {
                                    Get.toNamed(Routes.OWNER);
                                  },
                                  buttonTitle: "Owner".tr,
                                  icon: "assets/icons/ic_owner.svg",
                                  isSelected: Get.currentRoute == Routes.OWNER,
                                  themeChange: themeChange,
                                ),
                              if ((Constant.checkPermission("Restaurant", "isView") || Constant.checkPermission("New Restaurant Join Request", "isView")) &&
                                  (showAll() || matches("Restaurant Management") || matches("Restaurant") || matches("New Restaurant Join Request")))
                                ExpansionTileItem(
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("Restaurant") || matches("New Restaurant Join Request")),
                                  title: 'Restaurant'.tr,
                                  titleColor: (Get.currentRoute == Routes.RESTAURANT || Get.currentRoute == Routes.NEW_RESTAURANT_JOIN_REQUEST)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.RESTAURANT || Get.currentRoute == Routes.NEW_RESTAURANT_JOIN_REQUEST),
                                  icon: "assets/icons/ic_forkKnife.svg",
                                  iconColor: (Get.currentRoute == Routes.RESTAURANT || Get.currentRoute == Routes.NEW_RESTAURANT_JOIN_REQUEST)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    if (Constant.checkPermission("Restaurant", "isView") && (showAll() || matches("Restaurant")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.RESTAURANT);
                                        },
                                        buttonTitle: 'Restaurant'.tr,
                                        isSelected: Get.currentRoute == Routes.RESTAURANT,
                                        themeChange: themeChange,
                                      ),
                                    if (Constant.checkPermission("New Restaurant Join Request", "isView") && (showAll() || matches("New Restaurant Join Request")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.NEW_RESTAURANT_JOIN_REQUEST);
                                        },
                                        buttonTitle: "New Restaurant Join Request".tr,
                                        isSelected: Get.currentRoute == Routes.NEW_RESTAURANT_JOIN_REQUEST,
                                        themeChange: themeChange,
                                      ),
                                  ],
                                ),
                              if ((Constant.checkPermission("Delivery Boy", "isView") || Constant.checkPermission("Verify Delivery Boy", "isView")) &&
                                  (showAll() || matches("Delivery Boy Management") || matches("Delivery Boy") || matches("Verify Delivery Boy")))
                                ListTile(
                                    title: TextCustom(
                                  title: "DELIVERY BOY MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if ((Constant.checkPermission("Delivery Boy", "isView") || Constant.checkPermission("Verify Delivery Boy", "isView")) &&
                                  (showAll() || matches("Delivery Boy Management") || matches("Delivery Boy") || matches("Verify Delivery Boy")))
                                ExpansionTileItem(
                                  title: "Delivery Boy".tr,
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("Delivery Boy") || matches("Verify Delivery Boy")),
                                  titleColor: (Get.currentRoute == Routes.DELIVERY_BOY || Get.currentRoute == Routes.VERIFY_DELIVERY_BOY)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.DELIVERY_BOY || Get.currentRoute == Routes.VERIFY_DELIVERY_BOY),
                                  icon: "assets/icons/ic_userCircle.svg",
                                  iconColor: (Get.currentRoute == Routes.DELIVERY_BOY || Get.currentRoute == Routes.VERIFY_DELIVERY_BOY)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    if (Constant.checkPermission("Delivery Boy", "isView") && (showAll() || matches("Delivery Boy")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.DELIVERY_BOY);
                                        },
                                        buttonTitle: "Delivery Boy".tr,
                                        isSelected: Get.currentRoute == Routes.DELIVERY_BOY,
                                        themeChange: themeChange,
                                      ),
                                    if (Constant.checkPermission("Verify Delivery Boy", "isView") && (showAll() || matches("Verify Delivery Boy")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.VERIFY_DELIVERY_BOY);
                                        },
                                        buttonTitle: "Verify Delivery Boy".tr,
                                        isSelected: Get.currentRoute == Routes.VERIFY_DELIVERY_BOY,
                                        themeChange: themeChange,
                                      ),
                                  ],
                                ),
                              if (Constant.checkPermission("Items", "isView") &&
                                  (showAll() || matches("Menu Management") || matches("Foods") || matches("Cuisine") || matches("Categories")))
                                ListTile(
                                    title: TextCustom(
                                  title: "MENU MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Items", "isView") && (showAll() || matches("Menu Management") || matches("Foods")))
                                ListItem(
                                  buttonTitle: "Foods".tr,
                                  icon: "assets/icons/ic_scroll.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.FOODS);
                                  },
                                  isSelected: Get.currentRoute == Routes.FOODS,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Admin Products", "isView") && (showAll() || matches("Menu Management") || matches("Admin Products")))
                                ListItem(
                                  buttonTitle: "Admin Foods".tr,
                                  icon: "assets/icons/ic_scroll.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.ADMIN_PRODUCTS);
                                  },
                                  isSelected: Get.currentRoute == Routes.ADMIN_PRODUCTS,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Cuisines", "isView") && (showAll() || matches("Menu Management") || matches("Cuisine")))
                                ListItem(
                                  onPress: () async {
                                    Get.toNamed(Routes.CUISINE);
                                  },
                                  buttonTitle: "Cuisine".tr,
                                  icon: "assets/icons/ic_callBell.svg",
                                  isSelected: Get.currentRoute == Routes.CUISINE,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Category / Sub-Category", "isView") && (showAll() || matches("Menu Management") || matches("Categories")))
                                ExpansionTileItem(
                                  title: "Categories".tr,
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("Categories") || matches("Sub Categories")),
                                  titleColor: (Get.currentRoute == Routes.CATEGORY || Get.currentRoute == Routes.SUB_CATEGORY) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.CATEGORY || Get.currentRoute == Routes.SUB_CATEGORY),
                                  icon: "assets/icons/ic_category.svg",
                                  iconColor: (Get.currentRoute == Routes.CATEGORY || Get.currentRoute == Routes.SUB_CATEGORY) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    ListItem(
                                      buttonTitle: "Categories".tr,
                                      onPress: () {
                                        Get.offAllNamed(Routes.CATEGORY);
                                      },
                                      isSelected: Get.currentRoute == Routes.CATEGORY,
                                      themeChange: themeChange,
                                    ),
                                    ListItem(
                                      buttonTitle: "Sub Categories".tr,
                                      onPress: () {
                                        Get.offAllNamed(Routes.SUB_CATEGORY);
                                      },
                                      isSelected: Get.currentRoute == Routes.SUB_CATEGORY,
                                      themeChange: themeChange,
                                    ),
                                  ],
                                ),
                              if ((Constant.checkPermission("Roles", "isView") || Constant.checkPermission("Employees", "isView")) &&
                                  (showAll() || matches("Role Management") || matches("Roles") || matches("Employee")))
                                ListTile(
                                    title: TextCustom(
                                  title: "ROLE MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if ((Constant.checkPermission("Roles", "isView") || Constant.checkPermission("Employees", "isView")) &&
                                  (showAll() || matches("Role Management") || matches("All Role") || matches("Employee")))
                                ExpansionTileItem(
                                  title: "Roles".tr,
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("All Role") || matches("Employee")),
                                  titleColor: (Get.currentRoute == Routes.ROLE || Get.currentRoute == Routes.EMPLOYEE_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.ROLE || Get.currentRoute == Routes.EMPLOYEE_SCREEN),
                                  icon: "assets/icons/ic_role.svg",
                                  iconColor: (Get.currentRoute == Routes.ROLE || Get.currentRoute == Routes.EMPLOYEE_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    if (Constant.checkPermission("Roles", "isView") && (showAll() || matches("All Role")))
                                      ListItem(
                                        buttonTitle: "All Role".tr,
                                        onPress: () {
                                          Get.offAllNamed(Routes.ROLE);
                                        },
                                        isSelected: Get.currentRoute == Routes.ROLE,
                                        themeChange: themeChange,
                                      ),
                                    if (Constant.checkPermission("Employees", "isView") && (showAll() || matches("Employee")))
                                      ListItem(
                                        buttonTitle: "Employee".tr,
                                        onPress: () {
                                          Get.offAllNamed(Routes.EMPLOYEE_SCREEN);
                                        },
                                        isSelected: Get.currentRoute == Routes.EMPLOYEE_SCREEN,
                                        themeChange: themeChange,
                                      ),
                                  ],
                                ),
                              if ((Constant.checkPermission("Restaurant Offers", "isView") || Constant.checkPermission("Coupons", "isView")) &&
                                  (showAll() || matches("Offer Management") || matches("Offer")))
                                ListTile(
                                    title: TextCustom(
                                  title: "OFFER MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if ((Constant.checkPermission("Restaurant Offers", "isView") || Constant.checkPermission("Coupons", "isView")) &&
                                  (showAll() || matches("Offer Management") || matches("Restaurant Offer") || matches("Coupon")))
                                ExpansionTileItem(
                                  title: 'Offer'.tr,
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("Restaurant Offer") || matches("Coupon")),
                                  titleColor:
                                      (Get.currentRoute == Routes.COUPON || Get.currentRoute == Routes.RESTAURANT_OFFER_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.COUPON || Get.currentRoute == Routes.RESTAURANT_OFFER_SCREEN),
                                  icon: "assets/icons/ic_coupon.svg",
                                  iconColor:
                                      (Get.currentRoute == Routes.COUPON || Get.currentRoute == Routes.RESTAURANT_OFFER_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    if (Constant.checkPermission("Restaurant Offers", "isView") && (showAll() || matches("Restaurant Offer")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.RESTAURANT_OFFER_SCREEN);
                                        },
                                        buttonTitle: 'Restaurant Offer'.tr,
                                        isSelected: Get.currentRoute == Routes.RESTAURANT_OFFER_SCREEN,
                                        themeChange: themeChange,
                                      ),
                                    if (Constant.checkPermission("Coupons", "isView") && (showAll() || matches("Coupon")))
                                      ListItem(
                                        onPress: () async {
                                          Get.toNamed(Routes.COUPON);
                                        },
                                        buttonTitle: 'Coupon'.tr,
                                        isSelected: Get.currentRoute == Routes.COUPON,
                                        themeChange: themeChange,
                                      ),
                                  ],
                                ),
                              if (Constant.checkPermission("Help & Support", "isView") &&
                                  (showAll() || matches("Support Management") || matches("Support Dashboard") || matches("Support Ticket")))
                                ListTile(
                                    title: TextCustom(
                                  title: "SUPPORT MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Help & Support", "isView") && (showAll() || matches("Support Management") || matches("Support Dashboard")))
                                ListItem(
                                  buttonTitle: "Support Dashboard".tr,
                                  icon: "assets/icons/ic_support_dashboard.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.SUPPORT_USER_DASHBOARD);
                                  },
                                  isSelected: Get.currentRoute == Routes.SUPPORT_USER_DASHBOARD,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Help & Support", "isView") && (showAll() || matches("Support Management") || matches("Support Ticket")))
                                ListItem(
                                  buttonTitle: "Support Ticket".tr,
                                  icon: "assets/icons/ic_support_ticket.svg",
                                  onPress: () {
                                    Get.offAllNamed(Routes.SUPPORT_TICKET);
                                  },
                                  isSelected: Get.currentRoute == Routes.SUPPORT_TICKET,
                                  themeChange: themeChange,
                                ),
                              if ((Constant.checkPermission("Subscription Plans", "isView") || Constant.checkPermission("Subscription History", "isView")) &&
                                  (showAll() || matches("Subscription Management") || matches("Subscriptions")))
                                ListTile(
                                    title: TextCustom(
                                  title: "SUBSCRIPTION MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if ((Constant.checkPermission("Subscription Plans", "isView") || Constant.checkPermission("Subscription History", "isView")) &&
                                  (showAll() || matches("Subscription Management") || matches("Subscription Plans") || matches("Subscription History")))
                                ExpansionTileItem(
                                  title: "Subscriptions".tr,
                                  initiallyExpanded: settingScreenController.searchQuery.value.isNotEmpty && (matches("Subscription Plans") || matches("Subscription History")),
                                  titleColor: (Get.currentRoute == Routes.SUBSCRIPTION_PLANS || Get.currentRoute == Routes.SUBSCRIPTION_HISTORY)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.SUBSCRIPTION_PLANS || Get.currentRoute == Routes.SUBSCRIPTION_HISTORY),
                                  icon: "assets/icons/ic_subscription.svg",
                                  iconColor: (Get.currentRoute == Routes.SUBSCRIPTION_PLANS || Get.currentRoute == Routes.SUBSCRIPTION_HISTORY)
                                      ? AppThemeData.primary500
                                      : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    if (Constant.checkPermission("Subscription Plans", "isView") && (showAll() || matches("Subscription Plans")))
                                      ListItem(
                                        buttonTitle: "Subscription Plans".tr,
                                        onPress: () {
                                          Get.offAllNamed(Routes.SUBSCRIPTION_PLANS);
                                        },
                                        isSelected: Get.currentRoute == Routes.SUBSCRIPTION_PLANS,
                                        themeChange: themeChange,
                                      ),
                                    if (Constant.checkPermission("Subscription History", "isView") && (showAll() || matches("Subscription History")))
                                      ListItem(
                                        buttonTitle: "Subscription History".tr,
                                        onPress: () {
                                          Get.offAllNamed(Routes.SUBSCRIPTION_HISTORY);
                                        },
                                        isSelected: Get.currentRoute == Routes.SUBSCRIPTION_HISTORY,
                                        themeChange: themeChange,
                                      ),
                                  ],
                                ),
                              if (Constant.checkPermission("Zones", "isView") && (showAll() || matches("Zone Management") || matches("Zone")))
                                ListTile(
                                    title: TextCustom(
                                  title: "ZONE MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Zones", "isView") && (showAll() || matches("Zone Management") || matches("Zone")))
                                ListItem(
                                  buttonTitle: 'Zone'.tr,
                                  icon: "assets/icons/ic_zone.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.ZONE_LIST);
                                  },
                                  isSelected: Get.currentRoute == Routes.ZONE_LIST,
                                  themeChange: themeChange,
                                ),
                              if ((Constant.checkPermission("Payout Request", "isView") ||
                                      Constant.checkPermission("Banner", "isView") ||
                                      Constant.checkPermission("Documents", "isView") ||
                                      Constant.checkPermission("Coupons", "isView") ||
                                      Constant.checkPermission("Email Templates", "isView")) &&
                                  (showAll() ||
                                      matches("Service Management") ||
                                      matches("Payout Request") ||
                                      matches("Banner") ||
                                      matches("Documents") ||
                                      matches("Coupons") ||
                                      matches("Email Templates")))
                                ListTile(
                                    title: TextCustom(
                                  title: "SERVICE MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Payout Request", "isView") && (showAll() || matches("Service Management") || matches("Payout Request")))
                                ListItem(
                                  buttonTitle: 'Payout Request'.tr,
                                  icon: "assets/icons/ic_roud_doller.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.PAYOUT_REQUEST_SCREEN);
                                  },
                                  isSelected: Get.currentRoute == Routes.PAYOUT_REQUEST_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Banner", "isView") && (showAll() || matches("Service Management") || matches("Banner")))
                                ListItem(
                                  onPress: () async {
                                    Get.toNamed(Routes.BANNER_SCREEN);
                                  },
                                  buttonTitle: 'Banner'.tr,
                                  icon: "assets/icons/ic_newspaper.svg",
                                  isSelected: Get.currentRoute == Routes.BANNER_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Documents", "isView") && (showAll() || matches("Service Management") || matches("Documents")))
                                ListItem(
                                  onPress: () async {
                                    Get.toNamed(Routes.DOCUMENT_SCREEN);
                                  },
                                  buttonTitle: 'Documents'.tr,
                                  icon: "assets/icons/ic_fileText.svg",
                                  isSelected: Get.currentRoute == Routes.DOCUMENT_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Email Templates", "isView") && (showAll() || matches("Service Management") || matches("Email Templates")))
                                ListItem(
                                  onPress: () async {
                                    Get.toNamed(Routes.EMAIL_TEMPLATE);
                                  },
                                  buttonTitle: 'Email Templates'.tr,
                                  icon: "assets/icons/ic_email_template.svg",
                                  isSelected: Get.currentRoute == Routes.EMAIL_TEMPLATE,
                                  themeChange: themeChange,
                                ),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id && (showAll() || matches("Onboarding Management") || matches("Onboarding Screens")))
                                ListTile(
                                    title: TextCustom(
                                  title: "ONBOARDING MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id && (showAll() || matches("Onboarding Management") || matches("Onboarding Screens")))
                                ListItem(
                                  buttonTitle: 'Onboarding Screens'.tr,
                                  icon: "assets/icons/ic_roud_doller.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.ADD_ONBOARDING);
                                  },
                                  isSelected: Get.currentRoute == Routes.ADD_ONBOARDING,
                                  themeChange: themeChange,
                                ),
                              if (Constant.checkPermission("Push Notifications", "isView") && (showAll() || matches("Notification Management") || matches("Push Notifications")))
                                ListTile(
                                    title: TextCustom(
                                  title: "NOTIFICATION MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.checkPermission("Push Notifications", "isView") && (showAll() || matches("Notification Management") || matches("Push Notifications")))
                                ListItem(
                                  buttonTitle: 'Push Notifications'.tr,
                                  icon: "assets/icons/ic_bell.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.ADD_NOTIFICATION);
                                  },
                                  isSelected: Get.currentRoute == Routes.ADD_NOTIFICATION,
                                  themeChange: themeChange,
                                ),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id &&
                                  (showAll() || matches("System Management") || matches("Finance Settings") || matches("Policy Settings") || matches("Settings")))
                                ListTile(
                                    title: TextCustom(
                                  title: "SYSTEM MANAGEMENT".tr,
                                  fontSize: 14,
                                  color: AppThemeData.lynch500,
                                  textAlign: TextAlign.start,
                                )),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id && (showAll() || matches("System Management") || matches("Finance Settings")))
                                ListItem(
                                  buttonTitle: 'Finance Settings'.tr,
                                  icon: "assets/icons/ic_roud_doller.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.FINANCE_SETTING_SCREEN);
                                  },
                                  isSelected: Get.currentRoute == Routes.FINANCE_SETTING_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id && (showAll() || matches("System Management") || matches("Policy Settings")))
                                ListItem(
                                  buttonTitle: 'Policy Settings'.tr,
                                  icon: "assets/icons/ic_privacy_policy.svg",
                                  onPress: () {
                                    Get.toNamed(Routes.POLICY_SETTING_SCREEN);
                                  },
                                  isSelected: Get.currentRoute == Routes.POLICY_SETTING_SCREEN,
                                  themeChange: themeChange,
                                ),
                              if (Constant.adminRoleId == Constant.currentUserRole!.id &&
                                  (showAll() || matches("System Management") || matches("Settings") || settingScreenController.filteredSettings.isNotEmpty))
                                ExpansionTileItem(
                                  key: ValueKey(settingScreenController.searchQuery.value),
                                  title: "Settings".tr,
                                  initiallyExpanded: !showAll() && settingScreenController.filteredSettings.isNotEmpty,
                                  titleColor: (Get.currentRoute == Routes.SETTING_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  isSelected: (Get.currentRoute == Routes.SETTING_SCREEN),
                                  icon: "assets/icons/ic_settings.svg",
                                  iconColor: (Get.currentRoute == Routes.SETTING_SCREEN) ? AppThemeData.primary500 : AppThemeData.primary500,
                                  themeChange: themeChange,
                                  children: [
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: settingScreenController.filteredSettings.length,
                                      itemBuilder: (context, index) {
                                        final currentRoute = Get.currentRoute;
                                        final item = settingScreenController.filteredSettings[index];
                                        return Obx(() {
                                          final selectedTitle = settingScreenController.selectSettingWidget.value.title;
                                          bool isSelected =
                                              currentRoute == Routes.SETTING_SCREEN && selectedTitle != null && selectedTitle.isNotEmpty && selectedTitle[0] == item.title![0];

                                          return InkWell(
                                            onTap: () {
                                              item.selectIndex = 0;
                                              settingScreenController.selectSettingWidget.value = item;
                                              settingScreenController.update();
                                              Get.toNamed(Routes.SETTING_SCREEN);
                                            },
                                            child: ContainerCustom(
                                              radius: 12,
                                              color: isSelected ? (themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100) : null,
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: TextCustom(
                                                      title: item.title?[0].tr ?? '',
                                                      textAlign: TextAlign.start,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        });
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      )
                    : Center(
                        child: TextCustom(
                          title: "No Data Found".tr,
                          fontSize: 16,
                          color: AppThemeData.lynch500,
                        ),
                      ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
              ),
              LogoutListItem(
                buttonTitle: "Log out".tr,
                icon: "assets/icons/ic_exit.svg",
                onPress: () {
                  showDialog<bool>(
                    context: Get.context!,
                    builder: (context) => AlertDialog(
                      title: TextCustom(
                        title: "Logout?".tr,
                        fontFamily: FontFamily.medium,
                        fontSize: 18,
                        color: AppThemeData.lynch950,
                      ),
                      content: TextCustom(
                        title: "Are you sure you want to logout?".tr,
                        fontFamily: FontFamily.medium,
                        fontSize: 16,
                        color: AppThemeData.textGrey,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: TextCustom(
                            title: "Cancel".tr,
                            fontFamily: FontFamily.medium,
                            fontSize: 14,
                            color: AppThemeData.textBlack,
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                            Get.offAllNamed(Routes.LOGIN_PAGE);
                          },
                          child: TextCustom(
                            title: "Log out".tr,
                            fontFamily: FontFamily.medium,
                            fontSize: 14,
                            color: AppThemeData.red800,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                textColor: AppThemeData.red600,
                iconColor: AppThemeData.red600,
                buttonColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
              ),
            ],
          );
        },
      ),
    );
  }
}

class LogoutListItem extends StatelessWidget {
  final Color? buttonColor;
  final Color? textColor;
  final Color? iconColor;
  final String? buttonTitle;
  final String? icon;
  final VoidCallback? onPress;

  const LogoutListItem({
    super.key,
    this.buttonColor,
    this.iconColor,
    this.textColor,
    this.buttonTitle,
    this.icon,
    this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(
        color: buttonColor,
        boxShadow: [
          BoxShadow(color: AppThemeData.black07, offset: textColor == AppThemeData.black07 ? const Offset(4, 0) : const Offset(0, 0)),
        ],
      ),
      child: ListTile(
        minLeadingWidth: 20,
        onTap: onPress,
        title: TextCustom(
          title: buttonTitle!,
          fontFamily: FontFamily.bold,
          fontSize: 15,
          color: textColor,
        ),
        leading: (icon != null)
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: SvgPicture.asset(
                  icon!,
                  color: iconColor,
                  height: 16,
                  width: 16,
                ),
              )
            : null,
      ),
    );
  }
}

class ListItem extends StatelessWidget {
  final String? buttonTitle;
  final String? icon;
  final VoidCallback? onPress;
  final bool? isSelected;
  final DarkThemeProvider themeChange;

  const ListItem({super.key, this.buttonTitle, this.icon, this.onPress, this.isSelected, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 3),
      decoration: isSelected == true
          ? BoxDecoration(
              color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
              boxShadow: const [
                BoxShadow(color: AppThemeData.primary500, offset: Offset(4, 0)),
              ],
            )
          : BoxDecoration(
              color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            ),
      child: ListTile(
        minLeadingWidth: 20,
        onTap: onPress,
        title: TextCustom(
          title: buttonTitle!,
          textAlign: TextAlign.start,
          fontFamily: FontFamily.medium,
          fontSize: 14,
          color: isSelected == true
              ? AppThemeData.primary500
              : themeChange.isDarkTheme()
                  ? AppThemeData.lynch100
                  : AppThemeData.lynch900,
        ),
        leading: (icon != null)
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: SvgPicture.asset(
                  icon!,
                  colorFilter: ColorFilter.mode(
                      isSelected == true
                          ? AppThemeData.primary500
                          : themeChange.isDarkTheme()
                              ? AppThemeData.lynch100
                              : AppThemeData.lynch900,
                      BlendMode.srcIn),
                  height: 20,
                  width: 20,
                ),
              )
            : null,
      ),
    );
  }
}

class ExpansionTileItem extends StatelessWidget {
  final String? title;
  final String? icon;
  final List<Widget>? children;
  final bool? isSelected;
  final DarkThemeProvider themeChange;
  final bool? initiallyExpanded;

  const ExpansionTileItem(
      {super.key, this.title, this.icon, this.children, this.isSelected, this.initiallyExpanded, required this.themeChange, required titleColor, required iconColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: isSelected == true
          ? BoxDecoration(
              color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
              boxShadow: const [
                BoxShadow(color: AppThemeData.primary500, offset: Offset(4, 0)),
              ],
            )
          : BoxDecoration(
              color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            ),
      child: ListTileTheme(
        minLeadingWidth: 20,
        child: ExpansionTile(
          shape: const Border(),
          title: TextCustom(
            title: title!,
            fontFamily: FontFamily.regular,
            fontSize: 15,
            color: isSelected == true
                ? AppThemeData.primary500
                : themeChange.isDarkTheme()
                    ? AppThemeData.lynch25
                    : AppThemeData.lynch950,
          ),
          initiallyExpanded: initiallyExpanded ?? false,
          childrenPadding: const EdgeInsets.only(left: 60, top: 0, bottom: 0, right: 0),
          backgroundColor: Colors.transparent,
          iconColor: AppThemeData.lynch400,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SvgPicture.asset(
              icon!,
              color: isSelected == true
                  ? AppThemeData.primary500
                  : themeChange.isDarkTheme()
                      ? AppThemeData.lynch25
                      : AppThemeData.lynch950,
              height: 18,
              width: 18,
            ),
          ),
          children: children!.toList(),
        ),
      ),
    );
  }
}
