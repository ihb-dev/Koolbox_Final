// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/restaurant_details/controllers/restaurant_details_controller.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/modules/restaurant_details/views/other_screen/restaurant_items_screen.dart';
import 'package:admin_panel/app/modules/restaurant_details/views/other_screen/restaurant_order_screen.dart';
import 'package:admin_panel/app/modules/restaurant_details/views/other_screen/restaurant_review_screen.dart';
import 'package:admin_panel/app/modules/restaurant_details/views/other_screen/restaurant_wallet_screen.dart';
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

/// Restaurant Details — fully responsive admin screen.
///
/// Top-down layout:
///   1. Breadcrumb header (Dashboard / Restaurant / Restaurant Details)
///   2. Profile card — split into two columns:
///        • LEFT  : cover banner + circular logo + name + status /
///                  rating pills + cuisine / owner / type (veg/non-veg) /
///                  address / joined chips
///        • RIGHT : opening hours table
///   3. Compact wallet bar — owner-wallet balance + Top Up action.
///      Adapts to viewport: single horizontal row on wide screens,
///      stacked balance + full-width Top Up button on mobile.
///   4. KPI tile row (Orders / Items / Reviews / Wallet / Rating)
///   5. Tabs: Orders, Items, Reviews, Wallet (IndexedStack)
///
/// Breakpoints:
///   mobile  (< 650)         → stacked profile, 1-col KPIs
///   tablet  (650–999)       → stacked profile, 2-col KPIs
///   desktop (1000–1399)     → horizontal profile, 3-col KPIs
///   wide    (≥ 1400)        → horizontal profile, 5-col KPIs
class RestaurantDetailsView extends GetView<RestaurantDetailsController> {
  const RestaurantDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<RestaurantDetailsController>(
      init: RestaurantDetailsController(),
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
                        // _profileCard already includes the opening
                        // hours panel (right side) — no separate info
                        // card needed.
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
    RestaurantDetailsController controller,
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
                onTap: () => Get.offAllNamed(Routes.RESTAURANT),
                child: TextCustom(
                  title: "Restaurant".tr,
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
  //  PROFILE CARD  (cover + logo + identity on left, hours on right)
  // ====================================================================
  Widget _profileCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final isDesktop = ResponsiveWidget.isDesktop(context);

    // Left side — cover banner with overlapping logo, then name +
    // status / rating pills + info chips (cuisine / type / address /
    // owner / joined). All vertical, full-width inside its column.
    final Widget leftSide = _profileLeftSide(context, themeChange, controller);

    // Right side — restaurant opening hours table.
    final Widget rightSide = _profileHoursPanel(themeChange, controller);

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
      child: isDesktop
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: leftSide),
                  _verticalDivider(isDark),
                  SizedBox(width: 340, child: rightSide),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                leftSide,
                _horizontalDivider(isDark),
                rightSide,
              ],
            ),
    );
  }

  /// Left side of the profile card — cover photo + overlapping logo +
  /// floating wallet bar + identity (name, pills, chips).
  ///
  /// Layout strategy: a single outer Stack lets the cover span the full
  /// column width, while the logo and wallet bar overlay the cover via
  /// `Positioned`. The identity content sits in a Column below — its
  /// natural flow size now drives the parent's height, so there's no
  /// `Transform.translate` phantom box adding empty space at the bottom.
  Widget _profileLeftSide(
    BuildContext context,
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    const double coverHeight = 160;
    const double logoSize = 88;
    const double logoOverlap = 44; // how far the logo dips below the cover
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Cover photo. The space it shares with the wallet bar +
            // logo is the same height — they overlay via Positioned.
            SizedBox(
              height: coverHeight + logoOverlap,
              child: _coverBanner(context, themeChange, controller),
            ),
            // Identity flows immediately below the logo overlap.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: _profileIdentity(themeChange, controller),
            ),
          ],
        ),
        // Logo — half on the cover, half below. `Clip.none` lets its
        // shadow extend slightly into the chips area for a softer edge.
        Positioned(
          top: coverHeight - logoOverlap,
          left: 20,
          child: _profileLogo(controller, themeChange, size: logoSize),
        ),
      ],
    );
  }

  /// Right side of the profile card — restaurant opening hours.
  /// Reuses the existing `_hoursSection` helper.
  Widget _profileHoursPanel(
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: _hoursSection(
        themeChange: themeChange,
        hours: controller.restaurantModel.value.openingHoursList ?? const [],
      ),
    );
  }

  /// Cover banner — full-width hero with a soft vignette + decorative
  /// circles so it doesn't read as a flat photo strip. Falls back to a
  /// brand-orange gradient when there's no `coverImage`. The logo and
  /// the wallet bar that overlay this banner are placed by the parent
  /// `_profileLeftSide` Stack, so this widget only has to render the
  /// photo/gradient + decoration.
  Widget _coverBanner(
    BuildContext context,
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    final cover = controller.restaurantModel.value.coverImage ?? "";
    return SizedBox(
      height: 160,
      width: double.infinity,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            ),
          ),
          if (cover.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft, // 🔥 change to center if needed
              child: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: NetworkImageWidget(
                  imageUrl: cover,
                  fit: BoxFit.cover,
                  height: 140,
                  width: 250,
                  borderRadius: 20,
                ),
              ),
            )
          else

            /// ✅ FALLBACK UI (when no image)
            Center(
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 44,
                color: themeChange.isDarkTheme() ? Colors.white.withOpacity(0.5) : Colors.black.withOpacity(0.3),
              ),
            ),
          // Decorative soft circles top-right — gives the banner a
          // "loyalty card" feel even when the photo is plain.
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(cover.isEmpty ? 0.10 : 0.06),
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 24,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(cover.isEmpty ? 0.10 : 0.06),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileLogo(
    RestaurantDetailsController controller,
    DarkThemeProvider themeChange, {
    required double size,
  }) {
    final isDark = themeChange.isDarkTheme();
    // Round logo with a soft white ring + brand-orange glow shadow,
    // overlapping the cover banner. Reads as "the restaurant's mark"
    // rather than another rectangular tile.
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppThemeData.primary500.withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: NetworkImageWidget(
          imageUrl: controller.restaurantModel.value.logoImage ?? "",
          height: size,
          width: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _profileIdentity(
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    final r = controller.restaurantModel.value;
    final owner = controller.ownerModel.value;
    final name = (r.vendorName ?? "").isEmpty ? "Unnamed restaurant".tr : r.vendorName!;
    final isOnline = r.isOnline ?? false;
    final cuisine = r.cuisineName ?? "";
    final type = (r.vendorType ?? "").trim();
    // Project convention: `reviewCount` stores the *already-calculated*
    // average rating (e.g. "5.0"), and `reviewSum` stores the sum of
    // every rating value. The number of reviews comes from the
    // population count (`Constant.restaurantReviewLength`), which the
    // controller refreshes via `countRestaurantReview`.
    final rating = double.parse(
      Constant.calculateReview(
        reviewCount: r.reviewCount!,
        reviewSum: r.reviewSum!,
      ),
    );
    final reviewCount = Constant.restaurantReviewLength ?? 0;
    final bool isVeg = type.toLowerCase().contains('veg') && !type.toLowerCase().contains('non');

    // Build the "Owner: <name> • <phone>" chip text. Falls back to a
    // simple "Owner: <name>" if there's no phone, and to a single dash
    // if neither is known.
    final String ownerName = ((r.ownerFullName ?? "").trim().isNotEmpty) ? r.ownerFullName! : (owner.fullNameString().trim().isEmpty ? "" : owner.fullNameString());
    final String ownerPhone = (owner.phoneNumber ?? "").trim().isEmpty ? "" : "${owner.countryCode ?? ''} ${owner.phoneNumber}".trim();
    final String ownerChipText = () {
      if (ownerName.isEmpty && ownerPhone.isEmpty) return "—";
      if (ownerName.isEmpty) return ownerPhone;
      if (ownerPhone.isEmpty) return "${'Owner'.tr}: $ownerName";
      return "${'Owner'.tr}: $ownerName  •  $ownerPhone";
    }();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Name + status (open/closed) + rating pills.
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
            _onlinePill(isOnline: isOnline),
            if (rating > 0) _ratingPill(rating: rating, reviews: reviewCount),
          ],
        ),
        if ((r.id ?? "").isNotEmpty) ...[
          const SizedBox(height: 4),
          TextCustom(
            title: "ID • ${_shortId(r.id!)}",
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
        ],
        const SizedBox(height: 14),
        // Information chips — each piece of metadata as its own pill.
        // Order follows the spec: cuisine, owner, type, address, joined.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (cuisine.isNotEmpty)
              _infoChip(
                icon: Icons.restaurant_menu_rounded,
                text: cuisine,
                themeChange: themeChange,
              ),
            if (type.isNotEmpty) _vegTypeChip(type: type, isVeg: isVeg, themeChange: themeChange),
            _infoChip(
              icon: Icons.person_rounded,
              text: ownerChipText,
              themeChange: themeChange,
              onTap: (r.ownerId ?? "").isEmpty ? null : () => Get.toNamed("${Routes.OWNER_DETAIL_SCREEN}/${r.ownerId}"),
            ),
            if ((r.address?.address ?? "").isNotEmpty)
              _infoChip(
                icon: Icons.location_on_rounded,
                text: r.address!.address!,
                themeChange: themeChange,
              ),
            if (r.createdAt != null)
              _infoChip(
                icon: Icons.calendar_today_rounded,
                text: "${'Joined'.tr} ${_formatJoinDate(r.createdAt!.toDate())}",
                themeChange: themeChange,
              ),
            if (r.isSelfDelivery == true)
              _infoChip(
                icon: Icons.delivery_dining_rounded,
                text: "Self Delivery".tr,
                themeChange: themeChange,
              ),
          ],
        ),
      ],
    );
  }

  /// Type chip — green leaf when the restaurant is veg-only, red dot
  /// otherwise. Visual cue first, label second.
  Widget _vegTypeChip({
    required String type,
    required bool isVeg,
    required DarkThemeProvider themeChange,
  }) {
    final tone = isVeg ? const Color(0xff2CA344) : const Color(0xffF85A40);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tone.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withOpacity(0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Veg / non-veg indicator: square icon in matching tone.
          Container(
            width: 13,
            height: 13,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              border: Border.all(color: tone, width: 1.5),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: tone,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextCustom(
            title: type,
            fontSize: 12.5,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }

  Widget _infoChip({
    IconData? icon,
    String? iconAsset,
    required String text,
    required DarkThemeProvider themeChange,
    VoidCallback? onTap,
  }) {
    final isDark = themeChange.isDarkTheme();
    final tint = isDark ? AppThemeData.lynch200 : AppThemeData.lynch700;
    final bg = AppThemeData.primary500.withOpacity(0.08);
    final border = AppThemeData.primary500.withOpacity(0.18);
    final pill = Container(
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
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: onTap == null
          ? pill
          : InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: pill,
            ),
    );
  }

  String _shortId(String id) {
    if (id.length <= 12) return id.toUpperCase();
    return "${id.substring(0, 4)}…${id.substring(id.length - 4)}".toUpperCase();
  }

  String _formatJoinDate(DateTime dt) => DateFormat('MMM yyyy').format(dt);

  Widget _onlinePill({required bool isOnline}) {
    final tone = isOnline ? const Color(0xff0CB9C1) : const Color(0xff8695AA);
    return _pill(tone: tone, label: isOnline ? "Open".tr : "Closed".tr, leadingDot: true);
  }

  Widget _ratingPill({required double rating, required int reviews}) {
    const tone = Color(0xffE6A700);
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
          const Icon(Icons.star_rounded, color: tone, size: 14),
          const SizedBox(width: 4),
          TextCustom(
            title: "${rating.toStringAsFixed(1)} • $reviews",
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

  Widget _verticalDivider(bool isDark) => Container(
        width: 1,
        margin: const EdgeInsets.symmetric(horizontal: 18),
        color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
      );

  Widget _horizontalDivider(bool isDark) => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 16),
        color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
      );

  Widget _hoursSection({
    required DarkThemeProvider themeChange,
    required List hours,
  }) {
    final isDark = themeChange.isDarkTheme();
    // Canonical day order so the table reads naturally regardless of
    // how the documents were stored.
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    // Index by lowercase day name for a quick lookup.
    final Map<String, dynamic> byDay = {};
    for (final h in hours) {
      final d = (h.day ?? '').toString().toLowerCase();
      if (d.isNotEmpty) byDay[d] = h;
    }

    final today = DateTime.now().weekday % 7; // Sunday = 0 in our list
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextCustom(
          title: "Opening Hours".tr,
          fontSize: 14,
          fontFamily: FontFamily.bold,
          color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < days.length; i++)
          _hoursRow(
            day: days[i],
            entry: byDay[days[i].toLowerCase()],
            isToday: i == today,
            isDark: isDark,
          ),
      ],
    );
  }

  Widget _hoursRow({
    required String day,
    required dynamic entry,
    required bool isToday,
    required bool isDark,
  }) {
    final bool isClosed = entry == null || entry.isOpen == false;
    final String label = isClosed ? "Closed".tr : "${(entry.openingHours ?? '').toString()} ${'to'.tr} ${(entry.closingHours ?? '').toString()}";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isToday ? AppThemeData.primary500.withOpacity(0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isToday)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: const BoxDecoration(
                    color: AppThemeData.primary500,
                    shape: BoxShape.circle,
                  ),
                ),
              TextCustom(
                title: day.tr,
                fontSize: 12,
                fontFamily: isToday ? FontFamily.bold : FontFamily.medium,
                color: isToday ? AppThemeData.primary500 : (isDark ? AppThemeData.lynch200 : AppThemeData.lynch700),
              ),
            ],
          ),
          Flexible(
            child: TextCustom(
              title: label,
              fontSize: 12,
              fontFamily: isToday ? FontFamily.bold : FontFamily.regular,
              color: isClosed ? AppThemeData.danger300 : (isToday ? AppThemeData.primary500 : (isDark ? AppThemeData.lynch200 : AppThemeData.lynch700)),
              textAlign: TextAlign.right,
              maxLine: 1,
              textOverflow: TextOverflow.ellipsis,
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
  // Five tiles. Tiles 0–3 double as section switchers; the Rating tile
  // is information-only.
  //
  // `value` is a closure rather than a string so the displayed number
  // is always re-read inside the tile's Obx — that satisfies GetX's
  // "Obx must observe at least one Rx" rule even on info tiles, and
  // means top-ups / new orders update the values live.
  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
  ) {
    final tiles = [
      _KpiTile(
        index: 0,
        label: "Total Orders".tr,
        value: () => "${Constant.restaurantOrderLength ?? 0}",
        icon: Icons.receipt_long_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiTile(
        index: 1,
        label: "Items".tr,
        value: () => "${Constant.restaurantProductLength ?? 0}",
        icon: Icons.fastfood_rounded,
        tone: const Color(0xff14B8A6),
      ),
      _KpiTile(
        index: 2,
        label: "Reviews".tr,
        value: () => "${Constant.restaurantReviewLength ?? 0}",
        icon: Icons.reviews_rounded,
        tone: const Color(0xffE6A700),
      ),
      _KpiTile(
        index: 3,
        label: "Wallet".tr,
        value: () => Constant.amountShow(
          amount: controller.ownerModel.value.walletAmount?.toString() ?? "0",
        ),
        icon: Icons.account_balance_wallet_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        index: -1,
        label: "Rating".tr,
        value: () {
          return "${double.parse(Constant.calculateReview(reviewCount: controller.restaurantModel.value.reviewCount!, reviewSum: controller.restaurantModel.value.reviewSum!)).toStringAsFixed(1)} ★";
        },
        icon: Icons.star_rounded,
        tone: const Color(0xffE65A1A),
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
    RestaurantDetailsController controller,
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
    RestaurantDetailsController controller,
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
          // Section header — title + (when on the Orders tab) the
          // filter controls inline on the right. Mirrors the customer-
          // detail / driver-detail layout: title + filters share a
          // single row on desktop, stack vertically on tablet/mobile.
          Obx(() {
            final titles = ["Orders".tr, "Items".tr, "Reviews".tr, "Transactions".tr];
            final subtitles = [
              "All orders this restaurant has fulfilled".tr,
              "Menu items currently listed".tr,
              "Customer reviews of this restaurant".tr,
              "Wallet credits and debits".tr,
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
            height: 700,
            child: Obx(() => IndexedStack(
                  index: controller.selectedTabIndex.value.clamp(0, 3),
                  children: const [
                    RestaurantOrderScreen(),
                    RestaurantItemsScreen(),
                    RestaurantReviewScreen(),
                    RestaurantWalletScreen(),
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
  // beside the section title — same pattern used by the customer- and
  // driver-detail screens.

  Widget _orderDateFilter(
    BuildContext context,
    DarkThemeProvider themeChange,
    RestaurantDetailsController controller,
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
            await FireStoreUtils.countStatusWiseRestaurantOrder(
              controller.selectedOrderStatusForData.value,
              controller.selectedDateRange.value,
              controller.restaurantModel.value.id.toString(),
            );
            controller.currentPage.value = 1;
            await controller.setPagination(controller.totalItemPerPage.value);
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
    RestaurantDetailsController controller,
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
    RestaurantDetailsController controller,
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
              .map((value) => DropdownMenuItem<String>(
                    value: value,
                    child: TextCustom(title: value, fontSize: 14),
                  ))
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
    RestaurantDetailsController controller,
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
                title: "Restaurant Orders Statement Download".tr,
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
                                controller.downloadCabBookingPdf(context);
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
    RestaurantDetailsController controller, {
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
                    await FireStoreUtils.countStatusWiseRestaurantOrder(
                      controller.selectedOrderStatusForData.value,
                      controller.selectedDateRange.value,
                      controller.restaurantModel.value.id.toString(),
                    );
                    controller.currentPage.value = 1;
                    await controller.setPagination(controller.totalItemPerPage.value);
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

/// Top-Up dialog — exposed at top-level so the Wallet section widget
/// can open it without owning a controller instance itself. Tops up
/// the *owner's* wallet (which is what the restaurant earnings flow
/// into).
class RestaurantTopUpDialog extends StatelessWidget {
  const RestaurantTopUpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<RestaurantDetailsController>(
      init: RestaurantDetailsController(),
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
