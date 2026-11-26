import 'package:admin_panel/app/modules/admin_comission_setting/views/admin_comission_setting_view.dart';
import 'package:admin_panel/app/modules/ai_setting/views/ai_setting_view.dart';
import 'package:admin_panel/app/modules/app_settings/views/app_settings_view.dart';
import 'package:admin_panel/app/modules/app_theme/views/app_theme_view.dart';
import 'package:admin_panel/app/modules/cancelling_reason/views/cancelling_reason_view.dart';
import 'package:admin_panel/app/modules/contact_us/views/contact_us_view.dart';
import 'package:admin_panel/app/modules/driver_cancelling_reason/views/driver_cancelling_reason_view.dart';
import 'package:admin_panel/app/modules/driver_settings/views/driver_settings_view.dart';
import 'package:admin_panel/app/modules/general_setting/views/general_setting_view.dart';
import 'package:admin_panel/app/modules/help_reason/views/help_reason_view.dart';
import 'package:admin_panel/app/modules/item_tages_screen/views/item_tags_view.dart';
import 'package:admin_panel/app/modules/landing_page/views/landing_page_view.dart';
import 'package:admin_panel/app/modules/language/views/language_view.dart';
import 'package:admin_panel/app/modules/map_setting/views/map_setting_view.dart';
import 'package:admin_panel/app/modules/platform_setting/views/platform_setting_view.dart';
import 'package:admin_panel/app/modules/reward_setting/views/reward_setting_view.dart';
import 'package:admin_panel/app/modules/batching_setting/views/batching_setting_view.dart';
import 'package:admin_panel/app/modules/restaurant_settings/views/restaurant_settings_view.dart';
import 'package:admin_panel/app/modules/smtp_settings/views/smtp_settings_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingScreenController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxString title = "Settings".obs;
  RxString searchQuery = ''.obs;
  Rx<TextEditingController> searchController = TextEditingController().obs;
  final GlobalKey<ScaffoldState> scaffoldKeysDrawer = GlobalKey<ScaffoldState>();

  /// Persists the drawer/sidebar scroll offset across page navigations.
  ///
  /// Each time [buildMenuScrollController] is called (once per
  /// `MenuWidget.build`), a **fresh** `ScrollController` is created
  /// with `initialScrollOffset` set to the last-known offset.  This
  /// guarantees the scroll view starts at the right place even when
  /// `Get.offAllNamed` destroys and recreates the entire route tree.
  double _savedMenuOffset = 0.0;

  /// Creates a new [ScrollController] seeded at the last-saved offset
  /// and installs a listener that keeps `_savedMenuOffset` up-to-date.
  /// Call this from `MenuWidget.build` — never cache the result across
  /// builds, because the old controller's position is lost on
  /// navigation.
  ScrollController buildMenuScrollController() {
    final ctrl = ScrollController(initialScrollOffset: _savedMenuOffset);
    ctrl.addListener(() {
      if (ctrl.hasClients && ctrl.offset > 0) {
        _savedMenuOffset = ctrl.offset;
      }
    });
    return ctrl;
  }

  Rx<SettingsItem> selectSettingWidget = SettingsItem(title: ["App Theme".tr], icon: "assets/icons/ic_theme.svg", widget: [const AppThemeView()], selectIndex: 0).obs;
  final settingsAllPage = [
    SettingsItem(title: ["App Theme".tr], icon: "assets/icons/ic_theme.svg", widget: [const AppThemeView()], selectIndex: 0),
    SettingsItem(title: ["Notification Settings".tr], icon: "assets/icons/ic_general_setting.svg", widget: [const GeneralSettingView()], selectIndex: 0),
    SettingsItem(title: ["App Settings".tr], icon: "assets/icons/ic_settings.svg", widget: [const AppSettingsView()], selectIndex: 0),
    SettingsItem(title: ["Restaurant Settings".tr], icon: "assets/icons/ic_restaurant.svg", widget: [const RestaurantSettingsView()], selectIndex: 0),
    SettingsItem(title: ["Driver Settings".tr], icon: "assets/icons/ic_bike.svg", widget: [const DriverSettingsView()], selectIndex: 0),
    SettingsItem(title: ["Map Settings".tr], icon: "assets/icons/ic_location.svg", widget: [const MapSettingView()], selectIndex: 0),
    SettingsItem(title: ["Languages".tr], icon: "assets/icons/ic_earth.svg", widget: [const LanguageView()], selectIndex: 0),
    SettingsItem(title: ["Admin Commission".tr], icon: "assets/icons/ic_fees.svg", widget: [const AdminCommissionSettingView()], selectIndex: 0),
    SettingsItem(title: ["PlatFormFee Setting".tr], icon: "assets/icons/ic_platform_fee.svg", widget: [const PlatformSettingView()], selectIndex: 0),
    SettingsItem(title: ["Reward Settings".tr], icon: "assets/icons/ic_gift.svg", widget: [const RewardSettingView()], selectIndex: 0),
    SettingsItem(title: ["Driver Batching".tr], icon: "assets/icons/ic_bike.svg", widget: [const BatchingSettingView()], selectIndex: 0),
    SettingsItem(title: ["SMTP Settings".tr], icon: "assets/icons/ic_mail_open.svg", widget: [const SmtpSettingsView()], selectIndex: 0),
    SettingsItem(title: ["Landing Page".tr], icon: "assets/icons/ic_landing_page.svg", widget: [const LandingPageView()], selectIndex: 0),
    SettingsItem(title: ["AI Setting".tr], icon: "assets/icons/ic_ai.svg", widget: [const AiSettingView()], selectIndex: 0),
    SettingsItem(title: ["Item Tags".tr], icon: "assets/icons/ic_tag.svg", widget: [const ItemTagsView()], selectIndex: 0),
    SettingsItem(title: ["Cancelling Reason".tr], icon: "assets/icons/ic_user_round.svg", widget: [const CancellingReasonView()], selectIndex: 0),
    SettingsItem(title: ["Driver Reason".tr], icon: "assets/icons/ic_user_round.svg", widget: [const DriverCancellingReasonView()], selectIndex: 0),
    SettingsItem(title: ["Help & Support".tr], icon: "assets/icons/ic_user_round.svg", widget: [const HelpReasonView()], selectIndex: 0),
    SettingsItem(title: ["Contact us".tr], icon: "assets/icons/ic_contacts.svg", widget: [const ContactUsView()], selectIndex: 0),
  ];

  List<SettingsItem> get filteredSettings {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return settingsAllPage;
    return settingsAllPage.where((item) {
      final title = item.title?.join(" ").toLowerCase() ?? "";
      return title.contains(query);
    }).toList();
  }
}

class SettingsItem {
  List<String>? title;
  String? icon;
  List<Widget>? widget;
  int? selectIndex;

  SettingsItem({this.title, this.icon, this.widget, this.selectIndex});
}
