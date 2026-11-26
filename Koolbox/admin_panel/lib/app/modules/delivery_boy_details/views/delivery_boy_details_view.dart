// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/controllers/delivery_boy_details_controller.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/views/other_screen/delivery_boy_bank_widget.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/views/other_screen/delivery_boy_order_screen.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/views/other_screen/delivery_boy_wallet_screen.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/views/other_screen/delivery_boy_withdraw_widget.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../components/custom_button.dart';
import '../../../components/dialog_box.dart';

/// Delivery Boy Details — fully responsive admin screen.
///
/// Top-down layout:
///   1. Breadcrumb header (Dashboard / Delivery Boy / Delivery Boy Details)
///   2. Profile card (avatar + identity + wallet card with Top Up)
///   3. KPI tile row (Orders / Wallet / Bank / Withdraws / Rating)
///   4. Tabs: Orders, Wallet Transactions, Bank Accounts,
///      Withdraw Requests (IndexedStack)
///
/// Breakpoints:
///   mobile  (< 650)         → stacked profile, 1-col KPIs
///   tablet  (650–999)       → stacked profile, 2-col KPIs
///   desktop (1000–1399)     → horizontal profile, 3-col KPIs
///   wide    (≥ 1400)        → horizontal profile, 5-col KPIs
class DeliveryBoyDetailsView extends GetView<DeliveryBoyDetailsController> {
  const DeliveryBoyDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: isDark ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(
            themeChange: themeChange,
            scaffoldKey: controller.scaffoldKeyDrawer,
            context: context,
          ),
          drawer: Drawer(
            width: 270,
            backgroundColor: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(isDrawer: true),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) const MenuWidget(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _breadcrumbHeader(context, themeChange, controller),
                      spaceH(height: 16),
                      if (controller.isLoading.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 64),
                          child: Constant.loader(),
                        )
                      else ...[
                        _profileCard(context, themeChange, controller),
                        spaceH(height: 16),
                        _statsRow(context, themeChange, controller),
                        spaceH(height: 16),
                        _tabsCard(context, themeChange, controller),
                      ],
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

  // ====================================================================
  //  HEADER  /  BREADCRUMB
  // ====================================================================
  Widget _breadcrumbHeader(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => TextCustom(
                title: controller.title.value,
                fontSize: 20,
                fontFamily: FontFamily.bold,
              )),
          spaceH(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                child: TextCustom(
                  title: "Dashboard".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.medium,
                  color: AppThemeData.lynch500,
                ),
              ),
              const TextCustom(title: '  /  ', fontSize: 13, color: AppThemeData.lynch500),
              InkWell(
                onTap: () => Get.offAllNamed(Routes.DELIVERY_BOY),
                child: TextCustom(
                  title: "Delivery Boy".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.medium,
                  color: AppThemeData.lynch500,
                ),
              ),
              const TextCustom(title: '  /  ', fontSize: 13, color: AppThemeData.lynch500),
              Obx(() => TextCustom(
                    title: controller.title.value,
                    fontSize: 13,
                    fontFamily: FontFamily.medium,
                    color: AppThemeData.primary500,
                  )),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  PROFILE  CARD  (decorative outer chrome + identity + wallet)
  // ====================================================================
  Widget _profileCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final isDesktop = ResponsiveWidget.isDesktop(context);
    final isMobile = ResponsiveWidget.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
        ],
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _profileAvatar(controller, size: 100, themeChange: themeChange),
                  const SizedBox(width: 22),
                  Expanded(child: _profileIdentity(themeChange, controller)),
                  const SizedBox(width: 22),
                  SizedBox(width: 350, child: _walletCard(context, controller, themeChange)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _profileAvatar(controller, size: isMobile ? 76 : 92, themeChange: themeChange),
                      const SizedBox(width: 16),
                      Expanded(child: _profileIdentity(themeChange, controller)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _walletCard(context, controller, themeChange),
                ],
              ),
      ),
    );
  }

  Widget _profileAvatar(
    DeliveryBoyDetailsController controller, {
    required double size,
    required DarkThemeProvider themeChange,
  }) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppThemeData.primary500.withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: NetworkImageWidget(
          imageUrl: controller.driverModel.value.profileImage ?? "",
          height: size,
          width: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _profileIdentity(
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final driver = controller.driverModel.value;
    final name = driver.fullNameString().trim().isEmpty ? "Unnamed driver".tr : driver.fullNameString();
    final isActive = driver.active ?? false;
    final isOnline = driver.isOnline ?? false;
    final isVerified = driver.isVerified ?? false;
    final vehicle = driver.driverVehicleDetails;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            TextCustom(
              title: name,
              fontSize: 22,
              fontFamily: FontFamily.bold,
              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
              maxLine: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
            _verifiedPill(isVerified: isVerified),
            _statusPill(isActive: isActive),
            _onlinePill(isOnline: isOnline),
          ],
        ),
        if ((driver.driverId ?? "").isNotEmpty) ...[
          const SizedBox(height: 4),
          TextCustom(
            title: "ID • ${_shortId(driver.driverId!)}",
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if ((driver.email ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_mail.svg",
                text: driver.email!,
                themeChange: themeChange,
              ),
            if ((driver.phoneNumber ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_call.svg",
                text: "${driver.countryCode ?? ''} ${driver.phoneNumber ?? ''}".trim(),
                themeChange: themeChange,
              ),
            if (driver.createdAt != null)
              _infoChip(
                icon: Icons.calendar_today_rounded,
                text: "${'Joined'.tr} ${_formatJoinDate(driver.createdAt!.toDate())}",
                themeChange: themeChange,
              ),
            if (vehicle != null && (vehicle.vehicleNumber ?? "").isNotEmpty)
              _infoChip(
                icon: Icons.two_wheeler_rounded,
                text: [
                  if ((vehicle.vehicleTypeName ?? "").isNotEmpty) vehicle.vehicleTypeName,
                  if ((vehicle.modelName ?? "").isNotEmpty) vehicle.modelName,
                  vehicle.vehicleNumber,
                ].where((e) => e != null && e.isNotEmpty).join(' • '),
                themeChange: themeChange,
              ),
            if ((driver.reviewCount ?? "").isNotEmpty && driver.reviewCount != "0.0")
              _infoChip(
                icon: Icons.star_rounded,
                text: "${double.tryParse(driver.reviewCount ?? "0")?.toStringAsFixed(1) ?? '0.0'} ${'Rating'.tr}",
                themeChange: themeChange,
              ),
          ],
        ),
      ],
    );
  }

  Widget _infoChip({
    String? iconAsset,
    IconData? icon,
    required String text,
    required DarkThemeProvider themeChange,
  }) {
    final isDark = themeChange.isDarkTheme();
    final tint = isDark ? AppThemeData.lynch200 : AppThemeData.lynch700;
    final bg = AppThemeData.primary500.withOpacity(0.08);
    final border = AppThemeData.primary500.withOpacity(0.18);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconAsset != null) SvgPicture.asset(iconAsset, color: tint, height: 13, width: 13) else if (icon != null) Icon(icon, color: tint, size: 13),
            const SizedBox(width: 8),
            Flexible(
              child: TextCustom(
                title: text,
                fontSize: 12.5,
                fontFamily: FontFamily.medium,
                color: tint,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortId(String id) {
    if (id.length <= 12) return id.toUpperCase();
    return "${id.substring(0, 4)}…${id.substring(id.length - 4)}".toUpperCase();
  }

  String _formatJoinDate(DateTime dt) => DateFormat('MMM yyyy').format(dt);

  Widget _statusPill({required bool isActive}) {
    final tone = isActive ? const Color(0xff2CA344) : const Color(0xffF85A40);
    return _pill(
      tone: tone,
      label: isActive ? "Active".tr : "Inactive".tr,
      leadingDot: true,
    );
  }

  Widget _onlinePill({required bool isOnline}) {
    final tone = isOnline ? const Color(0xff0CB9C1) : const Color(0xff8695AA);
    return _pill(
      tone: tone,
      label: isOnline ? "Online".tr : "Offline".tr,
      leadingDot: true,
    );
  }

  Widget _verifiedPill({required bool isVerified}) {
    final tone = isVerified ? const Color(0xff2CA344) : const Color(0xff8695AA);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withOpacity(0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVerified ? Icons.verified_rounded : Icons.shield_outlined,
            size: 13,
            color: tone,
          ),
          const SizedBox(width: 4),
          TextCustom(
            title: isVerified ? "Verified".tr : "Unverified".tr,
            fontSize: 11,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }

  Widget _pill({required Color tone, required String label, bool leadingDot = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withOpacity(0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          TextCustom(
            title: label,
            fontSize: 11,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  WALLET  CARD  —  credit-card-style
  // ====================================================================
  Widget _walletCard(
    BuildContext context,
    DeliveryBoyDetailsController controller,
    DarkThemeProvider themeChange,
  ) {
    final isDark = themeChange.isDarkTheme();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark ? [AppThemeData.primary900, AppThemeData.primary700, AppThemeData.primary500] : [AppThemeData.primary700, AppThemeData.primary500, AppThemeData.primary300],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppThemeData.primary500.withOpacity(0.32),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -16,
            right: -16,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 22,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.20),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextCustom(
                      title: "Wallet Balance".tr,
                      fontSize: 13,
                      color: AppThemeData.primaryWhite.withOpacity(0.92),
                      fontFamily: FontFamily.medium,
                    ),
                    const Spacer(),
                    Obx(() {
                      final amount = controller.driverModel.value.walletAmount?.toString() ?? "0";
                      return TextCustom(
                        title: Constant.amountShow(amount: amount),
                        fontSize: 26,
                        fontFamily: FontFamily.bold,
                        color: AppThemeData.primaryWhite,
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: CustomButtonWidget(
                    title: "+ Top Up Wallet".tr,
                    buttonColor: AppThemeData.primaryWhite,
                    textColor: AppThemeData.primary600,
                    onPress: () => showDialog(
                      context: context,
                      builder: (context) => const DriverTopUpDialog(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  KPI  STATS  ROW
  // ====================================================================
  //
  // Five tiles. Tiles 0 (Orders), 1 (Wallet), 2 (Bank) and 3 (Withdraws)
  // double as section switchers; the Rating tile is info-only.
  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final tiles = [
      _KpiTile(
        index: 0,
        label: "Total Orders".tr,
        value: () => "${controller.totalOrders.value}",
        icon: Icons.receipt_long_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiTile(
        index: 1,
        label: "Wallet".tr,
        value: () => Constant.amountShow(
          amount: controller.driverModel.value.walletAmount?.toString() ?? "0",
        ),
        icon: Icons.account_balance_wallet_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        index: 2,
        label: "Bank Accounts".tr,
        value: () => "${controller.bankDetailsList.length}",
        icon: Icons.account_balance_rounded,
        tone: const Color(0xff14B8A6),
      ),
      _KpiTile(
        index: 3,
        label: "Withdraws".tr,
        value: () => "${controller.withdrawRequestList.length}",
        icon: Icons.payments_rounded,
        tone: const Color(0xffE65A1A),
      ),
      _KpiTile(
        index: -1,
        label: "Rating".tr,
        value: () {
          final r = double.tryParse(controller.driverModel.value.reviewCount ?? "0") ?? 0;
          return "${r.toStringAsFixed(1)} ★";
        },
        icon: Icons.star_rounded,
        tone: const Color(0xffE6A700),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final int cols = constraints.maxWidth < 650
            ? 1
            : constraints.maxWidth < 1000
                ? 2
                : constraints.maxWidth < 1400
                    ? 3
                    : tiles.length;
        const double gap = 12;
        final double itemWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: tiles
              .map((t) => SizedBox(
                    width: itemWidth,
                    child: _kpiTileWidget(themeChange, t, controller),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _kpiTileWidget(
    DarkThemeProvider themeChange,
    _KpiTile tile,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final bool isSwitcher = tile.index >= 0;

    return Obx(() {
      // Read selectedTabIndex unconditionally so info-only tiles still
      // satisfy GetX's "Obx must observe at least one Rx" requirement.
      final int selected = controller.selectedTabIndex.value;
      final bool isActive = isSwitcher && selected == tile.index;
      final Color baseSurface = isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite;
      final Color activeSurface = isDark ? Color.alphaBlend(tile.tone.withOpacity(0.18), Colors.black) : Color.alphaBlend(tile.tone.withOpacity(0.10), Colors.white);

      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isSwitcher ? () => controller.selectedTabIndex.value = tile.index : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isActive ? activeSurface : baseSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isActive
                    ? tile.tone.withOpacity(0.55)
                    : isDark
                        ? AppThemeData.lynch800
                        : AppThemeData.lynch100,
                width: isActive ? 1.5 : 1,
              ),
              boxShadow: [
                if (isActive)
                  BoxShadow(
                    color: tile.tone.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                else if (!isDark)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: tile.tone.withOpacity(isActive ? 0.22 : (isDark ? 0.20 : 0.12)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(tile.icon, color: tile.tone, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: tile.label,
                        fontSize: 12,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch600,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: tile.value(),
                        fontSize: 18,
                        fontFamily: FontFamily.bold,
                        color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                        maxLine: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (isSwitcher)
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive ? tile.tone : (isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: isActive ? Colors.white : (isDark ? AppThemeData.lynch300 : AppThemeData.lynch600),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ====================================================================
  //  CONTENT  CARD  —  driven by selectedTabIndex
  // ====================================================================
  Widget _tabsCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header — title + (when on the Orders tab) the order
          // filter controls inline on the right. Mirrors the customer-
          // detail screen layout: title + filters share a single row on
          // desktop, stack vertically on tablet/mobile.
          Obx(() {
            final titles = [
              "Orders".tr,
              "Transactions".tr,
              "Bank Accounts".tr,
              "Withdraw Requests".tr,
            ];
            final subtitles = [
              "All orders delivered by this driver".tr,
              "Wallet credits and debits".tr,
              "Bank accounts saved for payouts".tr,
              "Payouts requested by this driver".tr,
            ];
            final int i = controller.selectedTabIndex.value.clamp(0, 3);
            final bool showOrderControls = controller.selectedTabIndex.value == 0;
            final bool isDesktop = ResponsiveWidget.isDesktop(context);

            final Widget titleBlock = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppThemeData.primary500,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: titles[i],
                        fontSize: 16,
                        fontFamily: FontFamily.bold,
                        color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: subtitles[i],
                        fontSize: 12,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                      ),
                    ],
                  ),
                ),
              ],
            );

            // Compact controls block — date / status / rows-per-page /
            // download. Wraps to a second run if the screen is narrow.
            final Widget controlsBlock = Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _orderDateFilter(context, themeChange, controller),
                _orderStatusFilter(context, themeChange, controller),
                _orderRowsPerPageDropdown(context, themeChange, controller),
                _orderDownloadButton(context, themeChange, controller),
              ],
            );

            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              child: !showOrderControls
                  ? titleBlock
                  : isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: titleBlock),
                            const SizedBox(width: 12),
                            // Always show the filter controls — even when the
                            // filtered list is empty — so the admin can change
                            // their selection and re-run the query. The "No
                            // Data Found" message is rendered by the list
                            // widget below, separately from this controls row.
                            controlsBlock,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            titleBlock,
                            const SizedBox(height: 12),
                            controlsBlock,
                          ],
                        ),
            );
          }),
          SizedBox(
            height: 600,
            child: Obx(() => IndexedStack(
                  index: controller.selectedTabIndex.value.clamp(0, 3),
                  children: const [
                    DeliveryBoyOrderScreen(),
                    DeliveryBoyWalletScreen(),
                    DeliveryBoyBankWidget(),
                    DeliveryBoyWithdrawWidget(),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  ORDER FILTER CONTROLS  —  rendered inline with the section header
  // ====================================================================
  //
  // The Orders tab needs four controls (date range, status, rows-per-
  // page, download). They live here on the parent view so they can sit
  // beside the section title — the customer-detail screen does the
  // exact same thing.

  Widget _orderDateFilter(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return SizedBox(
      width: 140,
      child: Obx(
        () => DropdownButtonFormField<String>(
          borderRadius: BorderRadius.circular(15),
          isExpanded: true,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch800,
          ),
          dropdownColor: isDark ? AppThemeData.lynch900 : AppThemeData.lynch50,
          onChanged: (String? statusType) async {
            final now = DateTime.now();
            controller.selectedDateOption.value = statusType ?? "All";
            switch (statusType) {
              case 'Last Month':
                controller.selectedDateRange.value = DateTimeRange(
                  start: now.subtract(const Duration(days: 30)),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                break;
              case 'Last 6 Months':
                controller.selectedDateRange.value = DateTimeRange(
                  start: DateTime(now.year, now.month - 6, now.day),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                break;
              case 'Last Year':
                controller.selectedDateRange.value = DateTimeRange(
                  start: DateTime(now.year - 1, now.month, now.day),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                break;
              case 'Custom':
                _pickCustomDateRange(context, controller, forPdf: false);
                return;
              case 'All':
              default:
                break;
            }
            await controller.getOrderDataByOrderStatus();
          },
          value: controller.selectedDateOption.value,
          items: controller.dateOption
              .map<DropdownMenuItem<String>>(
                (value) => DropdownMenuItem(
                  value: value,
                  child: TextCustom(title: value.tr, fontSize: 14),
                ),
              )
              .toList(),
          decoration: Constant.DefaultInputDecoration(context),
        ),
      ),
    );
  }

  Widget _orderStatusFilter(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return SizedBox(
      width: 140,
      child: Obx(
        () => DropdownButtonFormField<String>(
          borderRadius: BorderRadius.circular(15),
          isExpanded: true,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch800,
          ),
          dropdownColor: isDark ? AppThemeData.lynch900 : AppThemeData.lynch50,
          onChanged: (String? statusType) {
            controller.selectedOrderStatus.value = statusType ?? "All";
            controller.getOrderDataByOrderStatus();
          },
          value: controller.selectedOrderStatus.value,
          items: controller.orderStatus
              .map<DropdownMenuItem<String>>(
                (value) => DropdownMenuItem(
                  value: value,
                  child: TextCustom(title: value.tr, fontSize: 14),
                ),
              )
              .toList(),
          decoration: Constant.DefaultInputDecoration(context),
        ),
      ),
    );
  }

  Widget _orderRowsPerPageDropdown(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return SizedBox(
      width: 100,
      height: 40,
      child: Obx(
        () => DropdownButtonFormField<String>(
          borderRadius: BorderRadius.circular(15),
          isExpanded: true,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch800,
          ),
          dropdownColor: isDark ? AppThemeData.lynch900 : AppThemeData.lynch50,
          value: controller.totalItemPerPage.value,
          onChanged: (String? newValue) {
            if (newValue == null) return;
            controller.currentPage.value = 1;
            controller.setPagination(newValue);
          },
          items: Constant.numOfPageIemList
              .map(
                (value) => DropdownMenuItem<String>(
                  value: value,
                  child: TextCustom(title: value, fontSize: 14),
                ),
              )
              .toList(),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: isDark ? AppThemeData.lynch950 : AppThemeData.lynch50,
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            border: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: BorderSide(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: BorderSide(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              borderSide: const BorderSide(color: AppThemeData.primary500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _orderDownloadButton(
    BuildContext context,
    DarkThemeProvider themeChange,
    DeliveryBoyDetailsController controller,
  ) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Material(
        color: AppThemeData.primary500,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            controller.dateRangeController.value.text = "";
            showDialog(
              context: context,
              builder: (context) => CustomDialog(
                controller: controller,
                title: "Driver Orders Statement Download".tr,
                widgetList: [
                  TextCustom(
                    title: "Select Time".tr,
                    fontFamily: FontFamily.regular,
                    fontSize: 16,
                  ),
                  spaceH(),
                  SizedBox(
                    width: 200,
                    child: Obx(
                      () => DropdownButtonFormField<String>(
                        borderRadius: BorderRadius.circular(15),
                        isExpanded: true,
                        style: TextStyle(
                          fontFamily: FontFamily.medium,
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                        ),
                        dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                        onChanged: (String? statusType) {
                          final now = DateTime.now();
                          controller.selectedDateOption.value = statusType ?? "All";
                          switch (statusType) {
                            case 'Last Month':
                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                start: now.subtract(const Duration(days: 30)),
                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                              );
                              break;
                            case 'Last 6 Months':
                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                start: DateTime(now.year, now.month - 6, now.day),
                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                              );
                              break;
                            case 'Last Year':
                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                start: DateTime(now.year - 1, now.month, now.day),
                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                              );
                              break;
                            case 'Custom':
                              controller.isCustomVisible.value = true;
                              break;
                            case 'All':
                            default:
                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                start: DateTime(now.year, 1, 1),
                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                              );
                              break;
                          }
                          controller.isCustomVisible.value = statusType == 'Custom';
                        },
                        value: controller.selectedDateOption.value,
                        items: controller.dateOption
                            .map<DropdownMenuItem<String>>(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: TextCustom(title: value.tr, fontSize: 14),
                              ),
                            )
                            .toList(),
                        decoration: Constant.DefaultInputDecoration(context),
                      ),
                    ),
                  ),
                  spaceH(),
                  Obx(
                    () => Visibility(
                      visible: controller.isCustomVisible.value,
                      child: CustomTextFormField(
                        validator: (value) => value != null && value.isNotEmpty ? null : "Start & End Date Required".tr,
                        hintText: "Select Start & End Date".tr,
                        controller: controller.dateRangeController.value,
                        title: "Start & End Date".tr,
                        onPress: () => _pickCustomDateRange(context, controller, forPdf: true),
                        suffix: const Icon(
                          Icons.calendar_month_outlined,
                          color: AppThemeData.lynch500,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  spaceH(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Booking Status".tr,
                        fontFamily: FontFamily.regular,
                        fontSize: 16,
                      ),
                      spaceH(),
                      SizedBox(
                        width: 120,
                        child: Obx(
                          () => DropdownButtonFormField<String>(
                            borderRadius: BorderRadius.circular(15),
                            isExpanded: true,
                            style: TextStyle(
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                            ),
                            dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                            onChanged: (String? statusType) {
                              controller.selectedFilterBookingStatus.value = statusType ?? "All";
                            },
                            value: controller.selectedFilterBookingStatus.value,
                            items: controller.orderStatus
                                .map<DropdownMenuItem<String>>(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: TextCustom(title: value.tr, fontSize: 14),
                                  ),
                                )
                                .toList(),
                            decoration: Constant.DefaultInputDecoration(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                bottomWidgetList: [
                  CustomButtonWidget(
                    textColor: themeChange.isDarkTheme() ? Colors.white : Colors.black,
                    buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                    onPress: () => Navigator.pop(context),
                    title: "Close".tr,
                  ),
                  spaceW(),
                  Obx(
                    () => controller.isHistoryDownload.value
                        ? Constant.circularProgressIndicatourLoader()
                        : CustomButtonWidget(
                            onPress: () {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                              } else {
                                if (controller.selectedDateOption.value == 'Custom' && controller.dateRangeController.value.text.isEmpty) {
                                  ShowToastDialog.errorToast("Please select both a start and end date.".tr);
                                  return;
                                }
                                controller.downloadOrderBookingPdf(context);
                              }
                            },
                            title: "Download".tr,
                          ),
                  ),
                ],
              ),
            );
          },
          child: Center(
            child: SvgPicture.asset(
              "assets/icons/ic_download.svg",
              color: AppThemeData.primaryWhite,
              height: 22,
              width: 22,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickCustomDateRange(
    BuildContext context,
    DeliveryBoyDetailsController controller, {
    required bool forPdf,
  }) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: TextCustom(title: "Select Date".tr),
          content: SizedBox(
            height: 300,
            width: 300,
            child: SfDateRangePicker(
              initialDisplayDate: DateTime.now(),
              maxDate: DateTime.now(),
              selectionMode: DateRangePickerSelectionMode.range,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                if (args.value is PickerDateRange) {
                  if (forPdf) {
                    controller.startDateForPdf = (args.value as PickerDateRange).startDate;
                    controller.endDateForPdf = (args.value as PickerDateRange).endDate;
                  } else {
                    controller.startDate = (args.value as PickerDateRange).startDate;
                    controller.endDate = (args.value as PickerDateRange).endDate;
                  }
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: TextCustom(title: "Cancel".tr),
            ),
            TextButton(
              onPressed: () async {
                if (forPdf) {
                  if (controller.startDateForPdf != null && controller.endDateForPdf != null) {
                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                      start: controller.startDateForPdf!,
                      end: controller.endDateForPdf!,
                    );
                    final df = DateFormat('dd MMM yyyy');
                    controller.dateRangeController.value.text = "${df.format(controller.startDateForPdf!)} - ${df.format(controller.endDateForPdf!)}";
                  }
                } else {
                  if (controller.startDate != null && controller.endDate != null) {
                    controller.selectedDateRange.value = DateTimeRange(
                      start: controller.startDate!,
                      end: DateTime(
                        controller.endDate!.year,
                        controller.endDate!.month,
                        controller.endDate!.day,
                        23,
                        59,
                        59,
                        999,
                      ),
                    );
                    await controller.getOrderDataByOrderStatus();
                  }
                }
                Navigator.of(context).pop();
              },
              child: TextCustom(title: "OK".tr),
            ),
          ],
        );
      },
    );
  }
}

/// Compact value-object for the KPI-tile rendering. `index` >= 0 means
/// the tile is a section switcher; -1 means it's information-only.
class _KpiTile {
  final int index;
  final String label;
  final String Function() value;
  final IconData icon;
  final Color tone;

  const _KpiTile({
    required this.index,
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });
}

/// Top-Up dialog — exposed at top-level so `_walletCard` can open it
/// without owning a controller instance itself.
class DriverTopUpDialog extends StatelessWidget {
  const DriverTopUpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8.0),
                            topRight: Radius.circular(8.0),
                          ),
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                        ),
                        child: TextCustom(title: "Top Up".tr, fontSize: 18),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  child: Column(
                    children: [
                      CustomTextFormField(
                        hintText: "Enter Top up Amount".tr,
                        title: "Top up Amount".tr,
                        controller: controller.topUpAmountController.value,
                        textInputType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      spaceH(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomButtonWidget(
                            title: "Close".tr,
                            buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                            onPress: () {
                              controller.topUpAmountController.value.clear();
                              Navigator.pop(context);
                            },
                          ),
                          spaceW(),
                          CustomButtonWidget(
                            title: "Top Up".tr,
                            onPress: () {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                              } else {
                                Navigator.pop(context);
                                Future.delayed(const Duration(milliseconds: 100), () {
                                  controller.completeTopUp(DateTime.now().millisecondsSinceEpoch.toString());
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
