// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/customer_detail_screen/views/other_screen/customer_address_widget.dart';
import 'package:admin_panel/app/modules/customer_detail_screen/views/other_screen/customer_orders_widget.dart';
import 'package:admin_panel/app/modules/customer_detail_screen/views/other_screen/customer_transaction_screen.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../controllers/customer_detail_screen_controller.dart';

/// Customer Details — fully responsive admin screen.
///
/// Top-down layout:
///   1. Breadcrumb header (Dashboard / Customer / Customer Details)
///   2. Profile card (avatar + identity + wallet) — adapts per breakpoint
///   3. KPI tile row (Orders / Wallet / Member Since / Status)
///   4. Tabs: Orders, Transactions, Addresses (existing tab widgets)
///
/// Breakpoints:
///   mobile  (< 650)      → stacked profile, 1-col KPIs
///   tablet  (650–1099)   → stacked profile, 2-col KPIs
///   desktop (≥ 1100)     → horizontal profile, 4-col KPIs
class CustomerDetailScreenView extends GetView<CustomerDetailScreenController> {
  const CustomerDetailScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<CustomerDetailScreenController>(
      init: CustomerDetailScreenController(),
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
                  // No DefaultTabController needed — the KPI tiles in
                  // `_statsRow` are now the section switcher and the body
                  // uses IndexedStack driven by `selectedTabIndex`.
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
    CustomerDetailScreenController controller,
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
              const TextCustom(
                title: " / ",
                fontSize: 13,
                fontFamily: FontFamily.medium,
                color: AppThemeData.lynch500,
              ),
              InkWell(
                onTap: () => Get.offAllNamed(Routes.CUSTOMER_SCREEN),
                child: TextCustom(
                  title: "Customer".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.medium,
                  color: AppThemeData.lynch500,
                ),
              ),
              const TextCustom(
                title: " / ",
                fontSize: 13,
                fontFamily: FontFamily.medium,
                color: AppThemeData.lynch500,
              ),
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
  //  PROFILE  CARD  (decorative banner + identity + wallet credit-card)
  // ====================================================================
  Widget _profileCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    CustomerDetailScreenController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final isDesktop = ResponsiveWidget.isDesktop(context);
    final isMobile = ResponsiveWidget.isMobile(context);

    // Card outer chrome — clipped so the decorative gradient banner stays
    // inside the rounded corners.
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
                  Expanded(
                    child: _profileIdentity(themeChange, controller),
                  ),
                  const SizedBox(width: 22),
                  SizedBox(
                    width: 350,
                    child: _walletCard(context, controller, themeChange),
                  ),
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
                      Expanded(
                        child: _profileIdentity(themeChange, controller),
                      ),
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
    CustomerDetailScreenController controller, {
    required double size,
    required DarkThemeProvider themeChange,
  }) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      // ring spacer
      decoration: BoxDecoration(
        // White (or near-black) ring around the avatar so it lifts off
        // the peach decorative banner behind it.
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
          imageUrl: controller.userModel.value.profilePic ?? "",
          height: size,
          width: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _profileIdentity(
    DarkThemeProvider themeChange,
    CustomerDetailScreenController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final user = controller.userModel.value;
    final name = user.fullNameString().trim().isEmpty ? "Unnamed customer".tr : user.fullNameString();
    final isActive = user.isActive ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + status pill on the same line, ellipsised on overflow.
        Row(
          children: [
            Flexible(
              child: TextCustom(
                title: name,
                fontSize: 22,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            _statusPill(isActive: isActive),
          ],
        ),
        // Sub-line with a customer-id-like badge so each user feels uniquely
        // "filed". Falls back gracefully if the model doesn't have an id.
        if ((user.id ?? "").isNotEmpty) ...[
          const SizedBox(height: 4),
          TextCustom(
            title: "ID • ${_shortId(user.id!)}",
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
        ],
        const SizedBox(height: 12),
        // Contact info as compact pills — looks more "profile card" and
        // avoids a tall icon-stacked column. Wraps cleanly on narrow widths.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if ((user.email ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_mail.svg",
                text: user.email!,
                themeChange: themeChange,
              ),
            if ((user.phoneNumber ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_call.svg",
                text: "${user.countryCode ?? ''} ${user.phoneNumber ?? ''}".trim(),
                themeChange: themeChange,
              ),
            if (user.createdAt != null)
              _infoChip(
                icon: Icons.calendar_today_rounded,
                text: "${'Joined'.tr} ${_formatJoinDate(user.createdAt!)}",
                themeChange: themeChange,
              ),
          ],
        ),
      ],
    );
  }

  /// Compact info chip used inside the profile identity section.
  /// Replaces the previous stacked icon+text rows for a tidier look.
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

  /// Returns a compact, human-friendly form of a customer id — first 4 +
  /// last 4 of the document key. Keeps the badge unobtrusive while still
  /// being uniquely identifiable.
  String _shortId(String id) {
    if (id.length <= 12) return id.toUpperCase();
    return "${id.substring(0, 4)}…${id.substring(id.length - 4)}".toUpperCase();
  }

  Widget _statusPill({required bool isActive}) {
    final tone = isActive ? const Color(0xff2CA344) : const Color(0xffF85A40);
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
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          TextCustom(
            title: isActive ? "Active".tr : "Inactive".tr,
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
    CustomerDetailScreenController controller,
    DarkThemeProvider themeChange,
  ) {
    final isDark = themeChange.isDarkTheme();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppThemeData.primary900,
                  AppThemeData.primary700,
                  AppThemeData.primary500,
                ]
              : [
                  AppThemeData.primary700,
                  AppThemeData.primary500,
                  AppThemeData.primary300,
                ],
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
          // Decorative circles in the top-right — gives the gradient card
          // a subtle "credit card / loyalty card" vibe without an image.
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
          // Foreground content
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
                    Spacer(),
                    Obx(() {
                      final amount = controller.userModel.value.walletAmount?.toString() ?? "0";
                      return TextCustom(
                        title: Constant.amountShow(amount: amount),
                        fontSize: 32,
                        fontFamily: FontFamily.bold,
                        color: AppThemeData.primaryWhite,
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 16),
                // Full-width "+ Top Up" button — looks more like a primary
                // action than the previous compact pill button.
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: CustomButtonWidget(
                    title: "+ Top Up Wallet".tr,
                    buttonColor: AppThemeData.primaryWhite,
                    textColor: AppThemeData.primary600,
                    onPress: () => showDialog(
                      context: context,
                      builder: (context) => const TopUpDialog(),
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
  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    CustomerDetailScreenController controller,
  ) {
    // Three tappable KPI tiles — each one drives the section shown below.
    //  index 0 → Orders   |  1 → Transactions  |  2 → Addresses
    // Closures stay reactive because they're read inside _kpiTileWidget's
    // Obx, so wallet top-ups / new orders refresh the displayed value.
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
          amount: controller.userModel.value.walletAmount?.toString() ?? "0",
        ),
        icon: Icons.account_balance_wallet_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        index: 2,
        label: "Saved Addresses".tr,
        value: () => "${controller.addressList.length}",
        icon: Icons.location_on_rounded,
        tone: const Color(0xff0479C7),
      ),
    ];

    // Three tiles, one per row on mobile, three across on tablet/desktop.
    final int cols = ResponsiveWidget.isMobile(context) ? 1 : tiles.length;

    return LayoutBuilder(
      builder: (context, constraints) {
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
    CustomerDetailScreenController controller,
  ) {
    final isDark = themeChange.isDarkTheme();

    return Obx(() {
      final bool isActive = controller.selectedTabIndex.value == tile.index;
      final Color baseSurface = isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite;
      final Color activeSurface = isDark ? Color.alphaBlend(tile.tone.withOpacity(0.18), Colors.black) : Color.alphaBlend(tile.tone.withOpacity(0.10), Colors.white);

      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => controller.selectedTabIndex.value = tile.index,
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
                  // Toned down: a hint of brand-color glow rather than
                  // the previous prominent halo. Active state is now
                  // signalled mostly by the tinted surface and the
                  // brighter border, with the shadow as accent only.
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
                      Obx(
                        () => TextCustom(
                          title: tile.value(),
                          fontSize: 18,
                          fontFamily: FontFamily.bold,
                          color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                          maxLine: 1,
                          textOverflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                // Right arrow — flips to a brand-tinted filled circle when
                // the tile is active so it reads as the "selected" target.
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
  //  CONTENT  CARD  —  driven by selectedTabIndex (set by the KPI tiles)
  // ====================================================================
  //
  // The previous TabBar / TabBarView is gone. Now:
  //   • The three KPI tiles in `_statsRow` are the section switcher.
  //   • This card simply shows the matching section via IndexedStack.
  //   • IndexedStack keeps all three subtrees mounted so their
  //     pagination state (orders / wallet / addresses) is preserved
  //     when the admin switches tabs back and forth.
  Widget _tabsCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    CustomerDetailScreenController controller,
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
          // Section header — shows the title of the currently active KPI
          // (Orders / Transactions / Addresses).
          Obx(() {
            final titles = ["Orders".tr, "Transactions".tr, "Addresses".tr];
            final subtitles = [
              "All orders placed by this customer".tr,
              "Wallet credits and debits".tr,
              "Saved delivery addresses".tr,
            ];
            final int i = controller.selectedTabIndex.value.clamp(0, 2);
            // Order tab also surfaces filter dropdowns + a download button.
            // Layout strategy:
            //   • Desktop  → single Row: title on left, controls on right.
            //   • Tablet/Mobile → Column: title on top, controls on the
            //     next row(s) via an inner Wrap so the four controls flow
            //     to additional lines if there isn't room for one row.
            final bool showOrderControls = controller.selectedTabIndex.value == 0;
            final bool isDesktop = ResponsiveWidget.isDesktop(context);

            // Title block — orange divider + section name + subtitle.
            // Built once and reused across both layouts.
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

            // Controls block — date filter, status filter, rows-per-page,
            // download. Wrap so on narrow viewports the controls flow to
            // additional lines instead of overflowing.
              final Widget controlsBlock = Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _orderDateFilter(context, themeChange, controller),
                _orderStatusFilter(context, themeChange, controller),
                NumberOfRowsDropDown(controller: controller),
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
                  index: controller.selectedTabIndex.value.clamp(0, 2),
                  children: const [
                    CustomerOrdersWidget(),
                    CustomerTransactionScreen(),
                    CustomerAddressWidget(),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  ORDER FILTER CONTROLS  —  shared across breakpoints
  // ====================================================================
  //
  // Pulled out of the inline tab header so the Wrap layout can render
  // them uniformly without the previous desktop-vs-mobile duplication.

  Widget _orderDateFilter(BuildContext context, DarkThemeProvider themeChange, CustomerDetailScreenController controller) {
    return SizedBox(
      width: 140,
      child: Obx(
        () => DropdownButtonFormField<String>(
          borderRadius: BorderRadius.circular(15),
          isExpanded: true,
          style: TextStyle(
            fontFamily: FontFamily.medium,
            color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
          ),
          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
          onChanged: (String? statusType) async {
            final now = DateTime.now();
            controller.selectedDateOption.value = statusType ?? "All";
            switch (statusType) {
              case 'Last Month':
                controller.selectedDateRange.value = DateTimeRange(
                  start: now.subtract(const Duration(days: 30)),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                await FireStoreUtils.countStatusWiseUserOrder(
                    controller.selectedOrderStatusForData.value, controller.selectedDateRange.value, controller.userModel.value.id.toString());
                await controller.setPaginationForOrder(controller.totalItemPerPage.value);
                break;
              case 'Last 6 Months':
                controller.selectedDateRange.value = DateTimeRange(
                  start: DateTime(now.year, now.month - 6, now.day),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                await FireStoreUtils.countStatusWiseUserOrder(
                    controller.selectedOrderStatusForData.value, controller.selectedDateRange.value, controller.userModel.value.id.toString());
                await controller.setPaginationForOrder(controller.totalItemPerPage.value);
                break;
              case 'Last Year':
                controller.selectedDateRange.value = DateTimeRange(
                  start: DateTime(now.year - 1, now.month, now.day),
                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                );
                await FireStoreUtils.countStatusWiseUserOrder(
                    controller.selectedOrderStatusForData.value, controller.selectedDateRange.value, controller.userModel.value.id.toString());
                await controller.setPaginationForOrder(controller.totalItemPerPage.value);
                break;
              case 'Custom':
                showDateRangePicker(context);
                break;
              case 'All':
              default:
                await FireStoreUtils.countStatusWiseUserOrder(
                    controller.selectedOrderStatusForData.value, controller.selectedDateRange.value, controller.userModel.value.id.toString());
                await controller.setPaginationForOrder(controller.totalItemPerPage.value);
                break;
            }
          },
          value: controller.selectedDateOption.value,
          items: controller.dateOption.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem(
                value: value,
                child: TextCustom(
                  title: value.tr,
                  fontFamily: FontFamily.regular,
                  fontSize: 14,
                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                ));
          }).toList(),
          decoration: Constant.DefaultInputDecoration(context),
        ),
      ),
    );
  }

  Widget _orderStatusFilter(BuildContext context, DarkThemeProvider themeChange, CustomerDetailScreenController controller) {
    return SizedBox(
      width: 140,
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
            controller.selectedOrderStatus.value = statusType ?? "All";
            controller.getOrderDataByOrderStatus();
          },
          value: controller.selectedOrderStatus.value,
          items: controller.orderStatus.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem(
              value: value,
              child: TextCustom(
                title: value.tr,
                fontFamily: FontFamily.regular,
                fontSize: 14,
                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
              ),
            );
          }).toList(),
          decoration: Constant.DefaultInputDecoration(context),
        ),
      ),
    );
  }

  Widget _orderDownloadButton(BuildContext context, DarkThemeProvider themeChange, CustomerDetailScreenController controller) {
    // Wrap in a SizedBox so the button stays icon-sized inside a Wrap.
    // ContainerCustom uses `alignment: Alignment.center`, which makes the
    // underlying Container stretch to fill the run when its width isn't
    // bounded — without this the button became a full-width orange bar.
    return SizedBox(
      width: 42,
      height: 42,
      child: ContainerCustom(
        padding: paddingEdgeInsets(horizontal: 0, vertical: 0),
        color: AppThemeData.primary500,
        child: IconButton(
          tooltip: "Download Orders".tr,
          onPressed: () {
            controller.dateRangeController.value.text = "";
            showDialog(
                context: context,
                builder: (context) => CustomDialog(
                      controller: controller,
                      title: "User Orders Statement Download".tr,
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
                              items: controller.dateOption.map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem(
                                    value: value,
                                    child: TextCustom(
                                      title: value.tr,
                                      fontFamily: FontFamily.regular,
                                      fontSize: 16,
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                    ));
                              }).toList(),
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
                              onPress: () {
                                showDateRangePickerForPdf(context);
                              },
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
                                  items: controller.orderStatus.map<DropdownMenuItem<String>>((String value) {
                                    return DropdownMenuItem(
                                        value: value,
                                        child: TextCustom(
                                          title: value.tr,
                                          fontFamily: FontFamily.regular,
                                          fontSize: 16,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                        ));
                                  }).toList(),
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
                          onPress: () {
                            Navigator.pop(context);
                          },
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
                                      controller.downloadCabBookingPdf(context);
                                    }
                                  },
                                  title: "Download".tr,
                                ),
                        ),
                      ],
                    ));
          },
          icon: SvgPicture.asset(
            "assets/icons/ic_download.svg",
            color: AppThemeData.primaryWhite,
            height: 24,
            width: 24,
          ),
        ),
      ),
    );
  }

  Future<void> showDateRangePicker(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        CustomerDetailScreenController controller = Get.put(CustomerDetailScreenController());
        return AlertDialog(
          title: TextCustom(title: "Select Date".tr),
          content: SizedBox(
            height: 300,
            width: 300,
            child: SfDateRangePicker(
              initialDisplayDate: DateTime.now(),
              maxDate: DateTime.now(),
              selectionMode: DateRangePickerSelectionMode.range,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) async {
                if (args.value is PickerDateRange) {
                  controller.startDate = (args.value as PickerDateRange).startDate;
                  controller.endDate = (args.value as PickerDateRange).endDate;
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () {
                  controller.selectedDateRange.value = DateTimeRange(
                    start: DateTime(
                      DateTime.now().year,
                      DateTime.now().month - 5, // Subtract 5 months
                      1, // Start of the month
                    ),
                    end: DateTime(
                      DateTime.now().year,
                      DateTime.now().month,
                      DateTime.now().day,
                      23,
                      59,
                      59,
                      999, // End of the day
                    ),
                  );
                  controller.selectedOrderStatus.value = "All";
                  controller.getOrderDataByOrderStatus();
                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                if (controller.startDate != null && controller.endDate != null) {
                  controller.selectedDateRange.value =
                      DateTimeRange(start: controller.startDate!, end: DateTime(controller.endDate!.year, controller.endDate!.month, controller.endDate!.day, 23, 59, 0, 0));
                  await FireStoreUtils.countStatusWiseUserOrder(
                      controller.selectedOrderStatusForData.value, controller.selectedDateRange.value, controller.userModel.value.id.toString());
                  await controller.setPaginationForOrder(controller.totalItemPerPage.value);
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

  Future<void> showDateRangePickerForPdf(BuildContext context) async {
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
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) async {
                if (args.value is PickerDateRange) {
                  controller.startDateForPdf = (args.value as PickerDateRange).startDate;
                  controller.endDateForPdf = (args.value as PickerDateRange).endDate;
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () {
                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                      start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0));
                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                if (controller.startDateForPdf != null && controller.endDateForPdf != null) {
                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                      start: controller.startDateForPdf!,
                      end: DateTime(controller.endDateForPdf!.year, controller.endDateForPdf!.month, controller.endDateForPdf!.day, 23, 59, 0, 0));
                  controller.dateRangeController.value.text =
                      "${DateFormat('dd/MM/yyyy').format(controller.selectedDateRangeForPdf.value.start)} to ${DateFormat('dd/MM/yyyy').format(controller.selectedDateRangeForPdf.value.end)}";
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

  // ====================================================================
  //  HELPERS
  // ====================================================================
  String _formatJoinDate(Timestamp ts) {
    final dt = ts.toDate();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return "${months[dt.month - 1]} ${dt.day}, ${dt.year}";
  }
}

/// Small value-object for the KPI tile row.
///
/// `index` ties each tile to a section that's shown in the body below:
///   0 → Orders, 1 → Transactions, 2 → Addresses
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
