// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/owner_details_screen/controllers/owner_detail_controller.dart';
import 'package:admin_panel/app/modules/owner_details_screen/views/other_screen/owner_details_widget.dart';
import 'package:admin_panel/app/modules/owner_details_screen/views/other_screen/owner_subscription_history_widget.dart';
import 'package:admin_panel/app/modules/owner_details_screen/views/other_screen/owner_wallet_screen.dart';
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

import '../../../components/custom_button.dart';
import '../../../components/dialog_box.dart';

/// Owner Details — fully responsive admin screen.
///
/// Top-down layout:
///   1. Breadcrumb header (Dashboard / Owner / Owner Details)
///   2. Profile card (avatar + identity + wallet)
///   3. KPI tile row (Restaurants / Active / Wallet / Subscriptions / Member Since)
///   4. Tabs: Restaurants, Wallet Transactions, Subscription History (IndexedStack)
///
/// Breakpoints:
///   mobile  (< 650)         → stacked profile, 1-col KPIs
///   tablet  (650–999)       → stacked profile, 2-col KPIs
///   desktop (1000–1399)     → horizontal profile, 3-col KPIs
///   wide    (≥ 1400)        → horizontal profile, 5-col KPIs
class OwnerDetailsView extends GetView<OwnerDetailController> {
  const OwnerDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<OwnerDetailController>(
      init: OwnerDetailController(),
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
    OwnerDetailController controller,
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
                onTap: () => Get.offAllNamed(Routes.OWNER),
                child: TextCustom(
                  title: "Owner".tr,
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
  //  PROFILE  CARD
  // ====================================================================
  // ====================================================================
  //  PROFILE  CARD  (decorative outer chrome + identity + wallet)
  // ====================================================================
  Widget _profileCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    OwnerDetailController controller,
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
    OwnerDetailController controller, {
    required double size,
    required DarkThemeProvider themeChange,
  }) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        // White (or near-black) ring around the avatar so it lifts off
        // the surrounding card surface.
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
          imageUrl: controller.ownerModel.value.profileImage ?? "",
          height: size,
          width: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _profileIdentity(
    DarkThemeProvider themeChange,
    OwnerDetailController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final owner = controller.ownerModel.value;
    final name = owner.fullNameString().trim().isEmpty ? "Unnamed owner".tr : owner.fullNameString();
    final isActive = owner.active ?? false;
    final isVerified = owner.isVerified ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + status pills on the same line, ellipsised on overflow.
        // Wrap so the badges drop to the next line on tight widths
        // instead of clipping the name.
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
          ],
        ),
        // Sub-line with a short owner-id badge.
        if ((owner.id ?? "").isNotEmpty) ...[
          const SizedBox(height: 4),
          TextCustom(
            title: "ID • ${_shortId(owner.id!)}",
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
            if ((owner.email ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_mail.svg",
                text: owner.email!,
                themeChange: themeChange,
              ),
            if ((owner.phoneNumber ?? "").isNotEmpty)
              _infoChip(
                iconAsset: "assets/icons/ic_call.svg",
                text: "${owner.countryCode ?? ''} ${owner.phoneNumber ?? ''}".trim(),
                themeChange: themeChange,
              ),
            if (owner.createdAt != null)
              _infoChip(
                icon: Icons.calendar_today_rounded,
                text: "${'Joined'.tr} ${_formatJoinDate(owner.createdAt!.toDate())}",
                themeChange: themeChange,
              ),
            if ((owner.subscriptionPlanId ?? "").isNotEmpty)
              _infoChip(
                icon: Icons.workspace_premium_rounded,
                text: "${'Plan'.tr} • ${owner.subscriptionPlan?.title ?? owner.subscriptionPlanId!}",
                themeChange: themeChange,
              ),
          ],
        ),
      ],
    );
  }

  /// Compact info chip used inside the profile identity section.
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
            if (iconAsset != null)
              SvgPicture.asset(iconAsset, color: tint, height: 13, width: 13)
            else if (icon != null)
              Icon(icon, color: tint, size: 13),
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

  /// Returns a compact, human-friendly form of an owner id — first 4 +
  /// last 4 of the document key. Keeps the badge unobtrusive while still
  /// being uniquely identifiable.
  String _shortId(String id) {
    if (id.length <= 12) return id.toUpperCase();
    return "${id.substring(0, 4)}…${id.substring(id.length - 4)}".toUpperCase();
  }

  String _formatJoinDate(DateTime dt) => DateFormat('MMM yyyy').format(dt);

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

  Widget _verifiedPill({required bool isVerified}) {
    // Verified is owner-specific (vs the customer screen). Green when
    // verified, lynch when not, with a small leading icon.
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

  // ====================================================================
  //  WALLET  CARD  —  credit-card-style
  // ====================================================================
  Widget _walletCard(
    BuildContext context,
    OwnerDetailController controller,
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
                    const Spacer(),
                    Obx(() {
                      final amount = controller.ownerModel.value.walletAmount?.toString() ?? "0";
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
                      builder: (context) => const OwnerTopUpDialog(),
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
  // Five tappable KPI tiles. Tiles 0 (Restaurants), 1 (Wallet) and 2
  // (Subscription) double as section switchers — tapping flips the
  // IndexedStack below. The Active count and Member-Since tiles are
  // information-only.
  //
  // `value` is a closure rather than a string so the displayed number is
  // always re-read inside the tile's Obx — that makes the Obx satisfy
  // GetX's "must read at least one observable" rule even on info tiles,
  // and means top-ups / restaurant edits update the values live.
  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    OwnerDetailController controller,
  ) {
    final tiles = [
      _KpiTile(
        index: 0,
        label: "Total Restaurants".tr,
        value: () => "${controller.restaurantList.length}",
        icon: Icons.storefront_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiTile(
        index: 1,
        label: "Wallet".tr,
        value: () => Constant.amountShow(
          amount: controller.ownerModel.value.walletAmount?.toString() ?? "0",
        ),
        icon: Icons.account_balance_wallet_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        index: 2,
        label: "Subscriptions".tr,
        value: () => "${controller.subscriptionHistoryList.length}",
        icon: Icons.workspace_premium_rounded,
        tone: const Color(0xffE65A1A),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // 1 col on phone, 2 cols on tablet, 3 cols on small desktop,
        // and all five across on wide desktop.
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
    OwnerDetailController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final bool isSwitcher = tile.index >= 0;

    return Obx(() {
      // Read selectedTabIndex unconditionally so info-only tiles still
      // satisfy GetX's "Obx must observe at least one Rx" requirement
      // even before tile.value() is called below.
      final int selected = controller.selectedTabIndex.value;
      final bool isActive = isSwitcher && selected == tile.index;
      final Color baseSurface = isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite;
      final Color activeSurface = isDark
          ? Color.alphaBlend(tile.tone.withOpacity(0.18), Colors.black)
          : Color.alphaBlend(tile.tone.withOpacity(0.10), Colors.white);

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
                // Right arrow — only for switcher tiles. Flips to a brand-
                // tinted filled circle when the tile is active.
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
  //
  // IndexedStack keeps both subtrees mounted so their pagination state
  // (restaurants / wallet) is preserved when the admin switches sections.
  Widget _tabsCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    OwnerDetailController controller,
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
          // Section header — title for the active tab.
          Obx(() {
            final titles = ["Restaurants".tr, "Transactions".tr, "Subscription History".tr];
            final subtitles = [
              "All restaurants owned by this admin user".tr,
              "Wallet credits and debits".tr,
              "All subscription plans purchased by this owner".tr,
            ];
            final int i = controller.selectedTabIndex.value.clamp(0, 2);
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
              child: Row(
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
              ),
            );
          }),
          SizedBox(
            height: 600,
            child: Obx(() => IndexedStack(
                  index: controller.selectedTabIndex.value.clamp(0, 2),
                  children: const [
                    OwnerDetailsWidget(),
                    OwnerWalletScreen(),
                    OwnerSubscriptionHistoryWidget(),
                  ],
                )),
          ),
        ],
      ),
    );
  }
}

/// Compact value-object for the KPI-tile rendering. `index` >= 0 means
/// the tile is a section switcher and that index is what `selectedTabIndex`
/// becomes when tapped; -1 means the tile is information-only.
///
/// `value` is a closure (not a string) so it gets re-evaluated inside
/// the tile's Obx every time an upstream observable changes — top-ups,
/// restaurant edits, etc. update the displayed numbers live.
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

/// Top-Up dialog — exposed at top-level so callers can `showDialog`
/// without owning a controller instance themselves.
class OwnerTopUpDialog extends StatelessWidget {
  const OwnerTopUpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<OwnerDetailController>(
      init: OwnerDetailController(),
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
