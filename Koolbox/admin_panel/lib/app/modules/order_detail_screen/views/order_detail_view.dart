// ignore_for_file: unused_element_parameter, deprecated_member_use

import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/models/cart_model.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/tax_model.dart';
import 'package:admin_panel/app/modules/order_detail_screen/controllers/order_detail_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';


/// Order detail screen — an admin-side, read-only view of a single
/// order, redesigned for a cleaner and more attractive look:
///
///   1. Hero card  — order id, timestamps, status pill, key facts
///   2. KPI tiles  — items, subtotal, total, delivery type
///   3. Parties    — customer, restaurant, driver in 3 cards
///   4. Timeline   — status progress along the lifecycle
///   5. Items      — paginated-look table with images / qty / line totals
///   6. Notes      — cooking & delivery instructions (when present)
///   7. Payment    — full breakdown including taxes per bucket
///   8. Extras     — coupon, OTP, cancellation, admin commission
///
/// The whole page collapses gracefully on narrow viewports — multi-column
/// rows wrap to single-column stacks, tables scroll horizontally inside
/// their card.
class OrderDetailView extends GetView<OrderDetailController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    return GetX<OrderDetailController>(
      init: OrderDetailController(),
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
                child: Padding(
                  padding: paddingEdgeInsets(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _flatBreadcrumb(context, isDark, controller),
                        const SizedBox(height: 16),
                        if (controller.isLoading.value)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 80),
                            child: Center(child: Constant.loader()),
                          )
                        else
                          ..._buildOrderBody(context, isDark, controller),
                      ],
                    ),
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
  //  TOP-LEVEL  BODY  ASSEMBLY
  // ====================================================================
  List<Widget> _buildOrderBody(
    BuildContext context,
    bool isDark,
    OrderDetailController c,
  ) {
    return [
      _heroCard(context, isDark, c),
      const SizedBox(height: 16),
      _kpiRow(context, isDark, c),
      const SizedBox(height: 16),
      _partiesRow(context, isDark, c),
      const SizedBox(height: 16),
      _itemsCard(context, isDark, c),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _timelineCard(context, isDark, c)),
          spaceW(width: 24),
          Expanded(child: _paymentSummaryCard(context, isDark, c)),
        ],
      ),
      if (_hasInstructions(c)) ...[
        const SizedBox(height: 16),
        _instructionsRow(context, isDark, c),
      ],
      if (_hasExtras(c)) ...[
        const SizedBox(height: 16),
        _extrasCard(context, isDark, c),
      ],
      const SizedBox(height: 24),
    ];
  }

  bool _hasInstructions(OrderDetailController c) {
    final cooking = c.bookingModel.value.cookingInstruction ?? '';
    final delivery = c.bookingModel.value.deliveryInstruction ?? '';
    return cooking.trim().isNotEmpty || delivery.trim().isNotEmpty;
  }

  bool _hasExtras(OrderDetailController c) {
    final order = c.bookingModel.value;
    return order.coupon != null && (order.coupon?.id ?? '').isNotEmpty ||
        (order.otp ?? '').isNotEmpty ||
        c.isCancelled ||
        order.adminCommissionVendor != null ||
        order.adminCommissionDriver != null;
  }

  // ====================================================================
  //  FLAT  BREADCRUMB  HEADER  (no card chrome)
  //
  //  Big bold title on top, "Dashboard / Orders / Order Detail" below
  //  with the trailing segment in brand orange — matches the requested
  //  minimal style.
  // ====================================================================
  Widget _flatBreadcrumb(BuildContext context, bool isDark, OrderDetailController c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextCustom(
            title: c.title.value.tr,
            fontSize: 22,
            fontFamily: FontFamily.bold,
            color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                child: TextCustom(
                  title: "Dashboard".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
              ),
              TextCustom(
                title: "  /  ",
                fontSize: 13,
                fontFamily: FontFamily.medium,
                color: isDark ? AppThemeData.lynch500 : AppThemeData.lynch400,
              ),
              InkWell(
                onTap: () => Get.offAllNamed(Routes.ORDERS),
                child: TextCustom(
                  title: "Orders".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
              ),
              TextCustom(
                title: "  /  ",
                fontSize: 13,
                fontFamily: FontFamily.medium,
                color: isDark ? AppThemeData.lynch500 : AppThemeData.lynch400,
              ),
              TextCustom(
                title: c.title.value.tr,
                fontSize: 13,
                fontFamily: FontFamily.bold,
                color: AppThemeData.primary500,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  HERO  CARD  —  the very top, big "this is the order" panel
  // ====================================================================
  Widget _heroCard(BuildContext context, bool isDark, OrderDetailController c) {
    final order = c.bookingModel.value;
    final orderShortId = (order.id ?? '').isNotEmpty ? "#${order.id!.substring(0, order.id!.length < 6 ? order.id!.length : 6).toUpperCase()}" : "—";
    final placedAt = order.createdAt;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(isDark),
      child: LayoutBuilder(builder: (context, c2) {
        final tight = c2.maxWidth < 720;
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: AppThemeData.primary500,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: "Order $orderShortId",
                        fontSize: 22,
                        fontFamily: FontFamily.bold,
                        maxLine: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: placedAt == null ? "—" : "${'Placed on'.tr} ${Constant.timestampToDate(placedAt)} · ${Constant.timestampToTime(placedAt)}",
                        fontSize: 13,
                        color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _statusPill(context, order.orderStatus.toString(), isDark),
                _paymentPill(order.paymentStatus == true, c.paymentTypeLabel, isDark),
                if ((order.deliveryType ?? '').isNotEmpty)
                  _factPill(
                    icon: order.deliveryType == "TakeAway" ? Icons.shopping_bag_rounded : Icons.delivery_dining_rounded,
                    text: order.deliveryType == "TakeAway" ? "Take Away".tr : "Home delivery".tr,
                    tone: const Color(0xff0479C7),
                    isDark: isDark,
                  ),
                if ((order.taxMode ?? '').isNotEmpty)
                  _factPill(
                    icon: Icons.percent_rounded,
                    text: "${'Tax'.tr}: ${order.taxMode == "order_wise" ? "Order Wise" : "Product Wise"}",
                    tone: const Color(0xff7338B3),
                    isDark: isDark,
                  ),
              ],
            ),
          ],
        );

        final right = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextCustom(
              title: "Total".tr,
              fontSize: 12,
              color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
            ),
            const SizedBox(height: 4),
            TextCustom(
              title: Constant.amountShow(amount: c.finalAmount.toStringAsFixed(2)),
              fontSize: 28,
              fontFamily: FontFamily.bold,
              color: AppThemeData.primary500,
              maxLine: 1,
              textOverflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            TextCustom(
              title: "${c.distinctItemsCount} ${'items'.tr} · ${c.totalItemsQty} ${'units'.tr}",
              fontSize: 12,
              color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
            ),
          ],
        );

        if (tight) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [left, const SizedBox(height: 18), right],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: left),
            const SizedBox(width: 24),
            right,
          ],
        );
      }),
    );
  }

  Widget _statusPill(BuildContext context, String status, bool isDark) {
    final fg = OrderStatus.getOrderStatusTitleColor(status, context);
    final bg = OrderStatus.getOrderStatusBackgroundColor(status, context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconForStatus(status), color: fg, size: 14),
          const SizedBox(width: 6),
          TextCustom(
            title: OrderStatus.getOrderStatusTitle(status),
            fontSize: 14,
            fontFamily: FontFamily.bold,
            color: fg,
          ),
        ],
      ),
    );
  }

  Widget _paymentPill(bool paid, String type, bool isDark) {
    final tone = paid ? AppThemeData.success300 : AppThemeData.danger300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paid ? Icons.verified_rounded : Icons.hourglass_top_rounded,
            color: tone,
            size: 14,
          ),
          const SizedBox(width: 6),
          TextCustom(
            title: "${paid ? 'Paid'.tr : 'Unpaid'.tr} · $type",
            fontSize: 14,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }

  Widget _factPill({
    required IconData icon,
    required String text,
    required Color tone,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: tone, size: 14),
          const SizedBox(width: 6),
          TextCustom(
            title: text,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            color: tone,
          ),
        ],
      ),
    );
  }

  IconData _iconForStatus(String status) {
    switch (status) {
      case OrderStatus.orderPending:
        return Icons.access_time_rounded;
      case OrderStatus.orderAccepted:
        return Icons.thumb_up_alt_rounded;
      case OrderStatus.orderRejected:
        return Icons.cancel_rounded;
      case OrderStatus.orderOnReady:
        return Icons.restaurant_rounded;
      case OrderStatus.driverAssigned:
        return Icons.assignment_ind_rounded;
      case OrderStatus.driverAccepted:
        return Icons.directions_run_rounded;
      case OrderStatus.driverRejected:
        return Icons.do_not_disturb_alt_rounded;
      case OrderStatus.driverPickup:
        return Icons.delivery_dining_rounded;
      case OrderStatus.orderComplete:
        return Icons.check_circle_rounded;
      case OrderStatus.orderCancel:
        return Icons.cancel_rounded;
    }
    return Icons.info_rounded;
  }

  // ====================================================================
  //  KPI  ROW
  // ====================================================================
  Widget _kpiRow(BuildContext context, bool isDark, OrderDetailController c) {
    final order = c.bookingModel.value;
    final tiles = <_KpiSpec>[
      _KpiSpec(
        label: "Items".tr,
        value: "${c.totalItemsQty}",
        icon: Icons.shopping_basket_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiSpec(
        label: "Sub Total".tr,
        value: Constant.amountShow(amount: order.subTotal ?? '0'),
        icon: Icons.calculate_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiSpec(
        label: "Total".tr,
        value: Constant.amountShow(amount: c.finalAmount.toStringAsFixed(2)),
        icon: Icons.payments_rounded,
        tone: AppThemeData.primary500,
      ),
      _KpiSpec(
        label: "Delivery".tr,
        value: order.deliveryType == "TakeAway" ? "Take Away".tr : "Home delivery".tr,
        icon: order.deliveryType == "TakeAway" ? Icons.shopping_bag_rounded : Icons.delivery_dining_rounded,
        tone: const Color(0xff0479C7),
      ),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final cols = ResponsiveWidget.isMobile(context)
          ? 1
          : ResponsiveWidget.isTablet(context)
              ? 2
              : 4;
      const gap = 16.0;
      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: tiles.map((t) => SizedBox(width: w, child: _kpiTile(t, isDark))).toList(),
      );
    });
  }

  Widget _kpiTile(_KpiSpec spec, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(isDark),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: spec.tone.withOpacity(isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(spec.icon, color: spec.tone, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: spec.label,
                  fontSize: 12,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch600,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                TextCustom(
                  title: spec.value,
                  fontSize: 20,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if ((spec.sub ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  TextCustom(
                    title: spec.sub!,
                    fontSize: 11,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    maxLine: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  PARTIES  ROW  —  customer + restaurant + driver
  // ====================================================================
  Widget _partiesRow(BuildContext context, bool isDark, OrderDetailController c) {
    final cards = <Widget>[
      _customerCard(isDark, c),
      _restaurantCard(isDark, c),
      _driverCard(isDark, c),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth < 760
          ? 1
          : constraints.maxWidth < 1100
              ? 2
              : 3;
      const gap = 16.0;
      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: cards.map((card) => SizedBox(width: w, child: card)).toList(),
      );
    });
  }

  Widget _customerCard(bool isDark, OrderDetailController c) {
    final user = c.userModel.value;
    final name = user.fullNameString();
    final phone = Constant.maskMobileNumber(countryCode: user.countryCode ?? '', mobileNumber: user.phoneNumber ?? '');
    final email = Constant.maskEmail(email: user.email ?? "");
    final addr = c.bookingModel.value.customerAddress;
    return _partyCard(
      isDark: isDark,
      headerIcon: Icons.person_rounded,
      headerLabel: "Customer".tr,
      tone: const Color(0xff0479C7),
      avatarUrl: user.profilePic ?? Constant.userPlaceHolder,
      title: name.isNotEmpty ? name : "—",
      subtitle: email.isNotEmpty ? email : null,
      rows: [
        _InfoRow(icon: Icons.phone_rounded, label: "Phone".tr, value: phone.isEmpty ? "—" : phone),
        if (addr != null) ...[
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: addr.addressAs?.isNotEmpty == true ? addr.addressAs! : "Delivery Address".tr,
            value: addr.getFullAddress().isEmpty ? "—" : addr.getFullAddress(),
            multiLine: true,
          ),
        ],
      ],
    );
  }

  Widget _restaurantCard(bool isDark, OrderDetailController c) {
    final vendor = c.vendorModel.value;
    final addr = c.bookingModel.value.vendorAddress;
    return _partyCard(
      isDark: isDark,
      headerIcon: Icons.storefront_rounded,
      headerLabel: "Restaurant".tr,
      tone: const Color(0xffF87626),
      avatarUrl: vendor.logoImage ?? Constant.userPlaceHolder,
      avatarRounded: 14,
      title: (vendor.vendorName ?? '').isNotEmpty ? vendor.vendorName! : (addr?.name ?? "—"),
      subtitle: (vendor.cuisineName ?? '').isNotEmpty ? vendor.cuisineName : null,
      rows: [
        if ((vendor.ownerFullName ?? '').isNotEmpty)
          _InfoRow(
            icon: Icons.person_rounded,
            label: "Owner".tr,
            value: vendor.ownerFullName!,
          ),
        if (addr != null)
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: "Pickup Address".tr,
            value: addr.getFullAddress().isEmpty ? "—" : addr.getFullAddress(),
            multiLine: true,
          ),
      ],
    );
  }

  Widget _driverCard(bool isDark, OrderDetailController c) {
    final driver = c.driverModel.value;
    final hasDriver = (driver.driverId ?? '').isNotEmpty;
    if (!hasDriver) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.delivery_dining_rounded, color: AppThemeData.lynch400, size: 20),
                const SizedBox(width: 8),
                TextCustom(
                  title: "Driver".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppThemeData.lynch400.withOpacity(isDark ? 0.20 : 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.no_transfer_rounded,
                        color: AppThemeData.lynch400,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextCustom(
                      title: c.bookingModel.value.deliveryType == "TakeAway" ? "Self Pickup".tr : "No driver assigned".tr,
                      fontSize: 13,
                      fontFamily: FontFamily.bold,
                      color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
                    ),
                    const SizedBox(height: 4),
                    TextCustom(
                      title:
                          c.bookingModel.value.deliveryType == "TakeAway" ? "Customer is collecting from the restaurant.".tr : "A delivery partner has not been assigned yet.".tr,
                      fontSize: 12,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                      textAlign: TextAlign.center,
                      maxLine: 2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    final assignedAt = c.bookingModel.value.assignedAt;
    return _partyCard(
      isDark: isDark,
      headerIcon: Icons.delivery_dining_rounded,
      headerLabel: "Driver".tr,
      tone: const Color(0xff0CB9C1),
      avatarUrl: driver.profileImage ?? Constant.userPlaceHolder,
      title: driver.fullNameString().isEmpty ? "—" : driver.fullNameString(),
      subtitle: (driver.email ?? '').isNotEmpty ? Constant.maskEmail(email: driver.email ?? '') : null,
      rows: [
        _InfoRow(
          icon: Icons.phone_rounded,
          label: "Phone".tr,
          value: "${driver.countryCode ?? ''} ${driver.phoneNumber ?? ''}".trim().isEmpty
              ? "—"
              : Constant.maskMobileNumber(countryCode: driver.countryCode ?? '', mobileNumber: driver.phoneNumber ?? ''),
        ),
        if (assignedAt != null)
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: "Assigned at".tr,
            value: "${Constant.timestampToDate(assignedAt)} · ${Constant.timestampToTime(assignedAt)}",
          ),
      ],
    );
  }

  /// Generic two-row card with avatar + identity and a list of info
  /// rows. Used by customer / restaurant / driver cards.
  Widget _partyCard({
    required bool isDark,
    required IconData headerIcon,
    required String headerLabel,
    required Color tone,
    required String avatarUrl,
    required String title,
    String? subtitle,
    double avatarRounded = 30,
    List<_InfoRow> rows = const [],
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row: small section badge + label.
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: tone.withOpacity(isDark ? 0.20 : 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(headerIcon, color: tone, size: 14),
              ),
              const SizedBox(width: 8),
              TextCustom(
                title: headerLabel,
                fontSize: 12,
                fontFamily: FontFamily.bold,
                color: tone,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Identity: avatar + name + subtitle.
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(avatarRounded),
                child: NetworkImageWidget(
                  imageUrl: avatarUrl,
                  height: 56,
                  width: 56,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextCustom(
                      title: title,
                      fontSize: 15,
                      fontFamily: FontFamily.bold,
                      maxLine: 1,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                    if ((subtitle ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      TextCustom(
                        title: subtitle!,
                        fontSize: 12,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                        maxLine: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              height: 1,
              color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
            ),
            const SizedBox(height: 12),
            ...rows.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _infoRowWidget(r, isDark),
                )),
          ],
        ],
      ),
    );
  }

  Widget _infoRowWidget(_InfoRow r, bool isDark) {
    return Row(
      crossAxisAlignment: r.multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Icon(
          r.icon,
          size: 14,
          color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextCustom(
                title: r.label,
                fontSize: 11,
                color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
              ),
              const SizedBox(height: 2),
              TextCustom(
                title: r.value,
                fontSize: 13,
                fontFamily: FontFamily.medium,
                color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch900,
                maxLine: r.multiLine ? 4 : 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ====================================================================
  //  STATUS  TIMELINE
  // ====================================================================
  Widget _timelineCard(BuildContext context, bool isDark, OrderDetailController c) {
    final stages = _timelineStages(c.bookingModel.value);
    return SectionCard(
      title: "Order Progress".tr,
      subtitle: "${stages.where((s) => s.reached).length} / ${stages.length} ${'completed'.tr}",
      child: Padding(
        padding: const EdgeInsets.only(top: 4, left: 4),
        child: Column(
          children: [
            for (int i = 0; i < stages.length; i++) _uniqueVerticalStage(stages[i], i == stages.length - 1, isDark),
          ],
        ),
      ),
    );
  }

  /// One row of the always-vertical "unique" timeline.
  ///
  /// Layout:
  ///   [   icon-circle   ]   Stage label
  ///         │                Stage caption (state)
  ///         │
  ///   [   icon-circle   ]   ...
  ///
  /// The connector line between two stages takes the colour of the
  /// LATER stage — green when both are reached, grey otherwise. The
  /// active (just-reached) stage gets a subtle "pulse" outer ring so
  /// the user can spot the current state at a glance.
  Widget _uniqueVerticalStage(_TimelineStage stage, bool isLast, bool isDark) {
    final tone = stage.isFailure
        ? AppThemeData.danger300
        : stage.reached
            ? AppThemeData.success300.withOpacity(.7)
            : (isDark ? AppThemeData.lynch700 : AppThemeData.lynch300);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left rail — circle + connector line.
          SizedBox(
            width: 56,
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (stage.reached && !stage.isFailure)
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: tone.withOpacity(isDark ? 0.18 : 0.12),
                          shape: BoxShape.circle,
                        ),
                      ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: stage.reached ? tone : (isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite),
                        shape: BoxShape.circle,
                        border: Border.all(color: tone, width: 2),
                      ),
                      child: Icon(
                        stage.icon,
                        color: stage.reached ? AppThemeData.primaryWhite : tone,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: stage.reached ? AppThemeData.success300 : (isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right side — title + caption + bottom spacing.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      TextCustom(
                        title: stage.title,
                        fontSize: 14,
                        fontFamily: FontFamily.bold,
                        color: stage.reached ? (isDark ? AppThemeData.lynch25 : AppThemeData.lynch950) : (isDark ? AppThemeData.lynch400 : AppThemeData.lynch500),
                      ),
                      const SizedBox(width: 8),
                      _stageBadge(stage, tone, isDark),
                    ],
                  ),
                  const SizedBox(height: 2),
                  TextCustom(
                    title: _stageCaption(stage),
                    fontSize: 12,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageBadge(_TimelineStage stage, Color tone, bool isDark) {
    String label;
    if (stage.isFailure) {
      label = "Failed".tr;
    } else if (stage.reached) {
      label = "Done".tr;
    } else {
      label = "Pending".tr;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextCustom(
        title: label,
        fontSize: 10,
        fontFamily: FontFamily.bold,
        color: tone,
      ),
    );
  }

  String _stageCaption(_TimelineStage stage) {
    if (stage.isFailure) return "Order did not progress past this stage.".tr;
    if (stage.reached) return "Completed".tr;
    return "Awaiting".tr;
  }

  List<_TimelineStage> _timelineStages(OrderModel order) {
    final status = order.orderStatus ?? '';
    bool reached(String key) {
      if (order.orderStatus == OrderStatus.orderRejected || order.orderStatus == OrderStatus.orderCancel) {
        return key == OrderStatus.orderPending || key == status;
      }
      const flow = [
        OrderStatus.orderPending,
        OrderStatus.orderAccepted,
        OrderStatus.orderOnReady,
        OrderStatus.driverAssigned,
        OrderStatus.driverPickup,
        OrderStatus.orderComplete,
      ];
      final idxOf = flow.indexOf(status);
      final keyIdx = flow.indexOf(key);
      if (idxOf == -1 || keyIdx == -1) return false;
      return keyIdx <= idxOf;
    }

    return [
      _TimelineStage(
        title: "Placed".tr,
        icon: Icons.shopping_cart_checkout_rounded,
        reached: reached(OrderStatus.orderPending) || true, // always placed
      ),
      _TimelineStage(
        title: "Accepted".tr,
        icon: Icons.thumb_up_alt_rounded,
        reached: reached(OrderStatus.orderAccepted),
      ),
      _TimelineStage(
        title: "Ready".tr,
        icon: Icons.restaurant_rounded,
        reached: reached(OrderStatus.orderOnReady),
      ),
      if (order.deliveryType != "TakeAway") ...[
        _TimelineStage(
          title: "Driver Assigned".tr,
          icon: Icons.assignment_ind_rounded,
          reached: reached(OrderStatus.driverAssigned),
        ),
        _TimelineStage(
          title: "Picked Up".tr,
          icon: Icons.delivery_dining_rounded,
          reached: reached(OrderStatus.driverPickup),
        ),
      ],
      _TimelineStage(
        title: order.orderStatus == OrderStatus.orderRejected || order.orderStatus == OrderStatus.orderCancel ? "Cancelled".tr : "Delivered".tr,
        icon: order.orderStatus == OrderStatus.orderRejected || order.orderStatus == OrderStatus.orderCancel ? Icons.cancel_rounded : Icons.check_circle_rounded,
        reached: order.orderStatus == OrderStatus.orderComplete || order.orderStatus == OrderStatus.orderRejected || order.orderStatus == OrderStatus.orderCancel,
        isFailure: order.orderStatus == OrderStatus.orderRejected || order.orderStatus == OrderStatus.orderCancel,
      ),
    ];
  }

  // ====================================================================
  //  ITEMS  CARD
  // ====================================================================
  Widget _itemsCard(BuildContext context, bool isDark, OrderDetailController c) {
    final items = c.bookingModel.value.items ?? [];
    return SectionCard(
      title: "Items".tr,
      subtitle: "${items.length} ${'distinct items'.tr} · ${c.totalItemsQty} ${'units'.tr}",
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: TextCustom(title: "No items in this order".tr, textAlign: TextAlign.center),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: Constant.tableWidth(context)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: DataTable(
                    horizontalMargin: 20,
                    columnSpacing: 30,
                    dataRowMaxHeight: 80,
                    headingRowHeight: 60,
                    border: TableBorder.all(
                      color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    headingRowColor: WidgetStateColor.resolveWith(
                      (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                    ),
                    columns: [
                      CommonUI.dataColumnWidget(context, columnTitle: "#".tr, width: 40),
                      CommonUI.dataColumnWidget(
                        context,
                        columnTitle: "Item".tr,
                        width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.22,
                      ),
                      CommonUI.dataColumnWidget(
                        context,
                        columnTitle: "Qty".tr,
                        width: ResponsiveWidget.isMobile(context) ? 80 : 90,
                      ),
                      CommonUI.dataColumnWidget(
                        context,
                        columnTitle: "Price".tr,
                        width: ResponsiveWidget.isMobile(context) ? 110 : MediaQuery.of(context).size.width * 0.07,
                      ),
                      CommonUI.dataColumnWidget(
                        context,
                        columnTitle: "Total".tr,
                        width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.08,
                      ),
                    ],
                    rows: [
                      for (int i = 0; i < items.length; i++) _itemRow(context, isDark, i, items[i]),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  DataRow _itemRow(BuildContext context, bool isDark, int idx, CartModel item) {
    return DataRow(cells: [
      DataCell(TextCustom(title: "${idx + 1}")),
      DataCell(_itemIdentityCell(context, isDark, item)),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextCustom(
            title: "× ${item.quantity ?? 0}",
            fontSize: 12,
            fontFamily: FontFamily.bold,
            color: AppThemeData.primary500,
          ),
        ),
      ),
      DataCell(TextCustom(title: Constant.amountShow(amount: item.itemPrice.toString()))),
      DataCell(TextCustom(
        title: Constant.amountShow(amount: item.totalAmount.toString()),
        fontFamily: FontFamily.bold,
      )),
    ]);
  }

  Widget _itemIdentityCell(BuildContext context, bool isDark, CartModel item) {
    final addOns = (item.addOns ?? []).where((e) => (e ?? '').toString().trim().isNotEmpty).toList();
    final variation = item.variation;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: FutureBuilder<ProductModel?>(
              future: FireStoreUtils.getProductByProductId(item.productId.toString()),
              builder: (context, snapshot) {
                final url = snapshot.data?.productImage ?? Constant.userPlaceHolder;
                return NetworkImageWidget(
                  imageUrl: url,
                  height: 44,
                  width: 44,
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: item.productName ?? "—",
                  fontSize: 13,
                  fontFamily: FontFamily.bold,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if (variation != null && (variation.name ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  TextCustom(
                    title: _variationLabel(variation),
                    fontSize: 11,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    maxLine: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ],
                if (addOns.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: addOns
                        .map((e) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xff7338B3).withOpacity(isDark ? 0.20 : 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: TextCustom(
                                title: e.toString(),
                                fontSize: 10,
                                fontFamily: FontFamily.medium,
                                color: const Color(0xff7338B3),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  INSTRUCTIONS  ROW  —  cooking + delivery notes
  // ====================================================================
  Widget _instructionsRow(BuildContext context, bool isDark, OrderDetailController c) {
    final cooking = c.bookingModel.value.cookingInstruction ?? '';
    final delivery = c.bookingModel.value.deliveryInstruction ?? '';
    final cards = <Widget>[];
    if (cooking.trim().isNotEmpty) {
      cards.add(_noteCard(
        isDark: isDark,
        icon: Icons.restaurant_menu_rounded,
        tone: const Color(0xffF87626),
        title: "Cooking Instructions".tr,
        body: cooking,
      ));
    }
    if (delivery.trim().isNotEmpty) {
      cards.add(_noteCard(
        isDark: isDark,
        icon: Icons.delivery_dining_rounded,
        tone: const Color(0xff0CB9C1),
        title: "Delivery Instructions".tr,
        body: delivery,
      ));
    }
    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth < 760 ? 1 : 2;
      const gap = 16.0;
      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: cards.map((card) => SizedBox(width: w, child: card)).toList(),
      );
    });
  }

  Widget _noteCard({
    required bool isDark,
    required IconData icon,
    required Color tone,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: tone.withOpacity(isDark ? 0.20 : 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: tone, size: 14),
              ),
              const SizedBox(width: 8),
              TextCustom(
                title: title,
                fontSize: 13,
                fontFamily: FontFamily.bold,
                color: tone,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tone.withOpacity(isDark ? 0.10 : 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: tone.withOpacity(isDark ? 0.30 : 0.20)),
            ),
            child: TextCustom(
              title: body,
              fontSize: 13,
              maxLine: 6,
              color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  PAYMENT  SUMMARY  CARD
  // ====================================================================
  /// Payment / order summary, redesigned to match the requested
  /// receipt-style layout:
  ///
  ///   ┌─────────────────────────────────┐
  ///   │  Admin commission       $15.00  │  ← highlighted strip
  ///   └─────────────────────────────────┘
  ///   Item Total                $135.00
  ///   Discount                  -$0.00
  ///   Delivery Fee              $4460.00
  ///   - - - - - - - - - - - - - - - - -
  ///   Delivery Tip              $0.00
  ///   - - - - - - - - - - - - - - - - -
  ///   Tax & Other  ⓘ            $129.15
  ///   - - - - - - - - - - - - - - - - -
  ///   Total                     $4724.15  ← bold brand
  ///
  /// "Tax & Other" rolls all tax buckets + platform fee + packaging fee
  /// into one line with a tooltip / breakdown popup so the summary
  /// stays scannable; the detailed breakdown is one tap away.
  Widget _paymentSummaryCard(
    BuildContext context,
    bool isDark,
    OrderDetailController c,
  ) {
    final order = c.bookingModel.value;
    final subTotal = double.tryParse(order.subTotal ?? '0') ?? 0.0;
    final discount = double.tryParse(order.discount ?? '0') ?? 0.0;
    final deliveryCharge = double.tryParse(order.deliveryCharge ?? '0') ?? 0.0;
    final platformFee = double.tryParse(order.platFormFee ?? '0') ?? 0.0;
    final packagingFee = double.tryParse(order.packagingFee ?? '0') ?? 0.0;
    final deliveryTip = double.tryParse(order.deliveryTip ?? '0') ?? 0.0;

    // "Tax & Other" rolls all the sales-tax buckets + the operational
    // fees (platform + packaging) into a single line. Restaurant tax
    // is computed against (subTotal - discount), packaging tax against
    // packagingFee, delivery tax against deliveryCharge.
    final taxAndOther = c.restaurantTaxAmount.value + c.packagingTaxAmount.value + c.deliveryTaxAmount.value + platformFee + packagingFee;

    final ven = order.adminCommissionVendor;
    final hasVendorCommission = ven != null && ven.active == true;

    return SectionCard(
      title: "Order Summary".tr,
      subtitle: c.paymentTypeLabel.isEmpty ? null : "${'Paid via'.tr} ${c.paymentTypeLabel}",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ───── Admin commission strip (only when vendor commission applies) ─────
          if (hasVendorCommission)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: isDark ? AppThemeData.lynch900 : AppThemeData.lynch100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextCustom(
                      title: "Admin commission".tr,
                      fontSize: 13,
                      fontFamily: FontFamily.medium,
                      color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
                    ),
                  ),
                  TextCustom(
                    title: ven.isFix == true ? Constant.amountShow(amount: ven.value ?? '0') : "${ven.value ?? '0'}%",
                    fontSize: 14,
                    fontFamily: FontFamily.bold,
                    color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                  ),
                ],
              ),
            ),

          // ───── Item Total ─────
          _summaryRow(
            isDark: isDark,
            label: "Item Total".tr,
            value: Constant.amountShow(amount: subTotal.toStringAsFixed(2)),
          ),

          // ───── Discount ─────
          _summaryRow(
            isDark: isDark,
            label: (order.coupon != null && (order.coupon?.code ?? '').isNotEmpty) ? "${'Discount'.tr} (${order.coupon!.code})" : "Discount".tr,
            value: discount > 0 ? "-${Constant.amountShow(amount: discount.toStringAsFixed(2))}" : "-${Constant.amountShow(amount: '0')}",
            valueColor: AppThemeData.success300,
          ),

          // ───── Delivery Fee ─────
          _summaryRow(
            isDark: isDark,
            label: "Delivery Fee".tr,
            value: Constant.amountShow(amount: deliveryCharge.toStringAsFixed(2)),
            valueColor: AppThemeData.danger300,
          ),
          const SizedBox(height: 8),
          _DashedDivider(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
          const SizedBox(height: 8),

          // ───── Delivery Tip ─────
          _summaryRow(
            isDark: isDark,
            label: "Delivery Tip".tr,
            value: Constant.amountShow(amount: deliveryTip.toStringAsFixed(2)),
            valueColor: AppThemeData.danger300,
          ),
          const SizedBox(height: 8),
          _DashedDivider(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
          const SizedBox(height: 8),

          // ───── Tax & Other (with info tooltip) ─────
          _taxAndOtherRow(
            context: context,
            isDark: isDark,
            value: Constant.amountShow(amount: taxAndOther.toStringAsFixed(2)),
            breakdown: _buildTaxBreakdown(
              c: c,
              subTotal: subTotal,
              discount: discount,
              packagingFee: packagingFee,
              deliveryCharge: deliveryCharge,
              platformFee: platformFee,
            ),
          ),
          const SizedBox(height: 8),
          _DashedDivider(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200),
          const SizedBox(height: 14),

          // ───── Total (bold + brand-tone) ─────
          Row(
            children: [
              Expanded(
                child: TextCustom(
                  title: "Total".tr,
                  fontSize: 16,
                  fontFamily: FontFamily.bold,
                  color: AppThemeData.primary500,
                ),
              ),
              TextCustom(
                title: Constant.amountShow(amount: c.finalAmount.toStringAsFixed(2)),
                fontSize: 20,
                fontFamily: FontFamily.bold,
                color: AppThemeData.primary500,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Plain label-on-the-left, value-on-the-right summary row used by
  /// the receipt-style payment card.
  Widget _summaryRow({
    required bool isDark,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: TextCustom(
              title: label,
              fontSize: 13,
              color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch700,
            ),
          ),
          TextCustom(
            title: value,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            color: valueColor ?? (isDark ? AppThemeData.lynch25 : AppThemeData.lynch950),
          ),
        ],
      ),
    );
  }

  /// Special row for "Tax & Other" — same shape as a summary row but
  /// the label has a small info icon that opens a popup with the full
  /// per-bucket tax breakdown when tapped.
  Widget _taxAndOtherRow({
    required BuildContext context,
    required bool isDark,
    required String value,
    required List<_BreakdownEntry> breakdown,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          InkWell(
            onTap: () => _showBreakdownDialog(context, isDark, breakdown),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(
                    title: "Tax & Other".tr,
                    fontSize: 13,
                    isUnderLine: true,
                    color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch700,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          TextCustom(
            title: value,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
          ),
        ],
      ),
    );
  }

  /// Builds the list of "Tax & Other" sub-entries shown in the popup
  /// when the admin taps the info icon. Includes per-bucket taxes plus
  /// platform/packaging fees so the high-level number on the card is
  /// always traceable.
  List<_BreakdownEntry> _buildTaxBreakdown({
    required OrderDetailController c,
    required double subTotal,
    required double discount,
    required double packagingFee,
    required double deliveryCharge,
    required double platformFee,
  }) {
    final order = c.bookingModel.value;
    final entries = <_BreakdownEntry>[];

    for (final t in (order.taxList ?? [])) {
      final amount = Constant.calculateTax(
        amount: (subTotal - discount).toString(),
        taxModel: t,
      );
      entries.add(_BreakdownEntry(label: _taxLabel(t, "Restaurant Tax".tr), amount: amount));
    }
    for (final t in (order.packagingTaxList ?? [])) {
      final amount = Constant.calculateTax(amount: packagingFee.toString(), taxModel: t);
      entries.add(_BreakdownEntry(label: _taxLabel(t, "Packaging Tax".tr), amount: amount));
    }
    for (final t in (order.deliveryTaxList ?? [])) {
      final amount = Constant.calculateTax(amount: deliveryCharge.toString(), taxModel: t);
      entries.add(_BreakdownEntry(label: _taxLabel(t, "Delivery Tax".tr), amount: amount));
    }
    if (packagingFee > 0) {
      entries.add(_BreakdownEntry(label: "Packaging Fee".tr, amount: packagingFee));
    }
    if (platformFee > 0) {
      entries.add(_BreakdownEntry(label: "Platform Fee".tr, amount: platformFee));
    }
    return entries;
  }

  String _taxLabel(TaxModel t, String fallbackSection) {
    final taxValue = t.value ?? '0';
    final base = t.name ?? fallbackSection;
    return t.isFix == true ? "$base (${Constant.amountShow(amount: taxValue)})" : "$base ($taxValue%)";
  }

  void _showBreakdownDialog(
    BuildContext context,
    bool isDark,
    List<_BreakdownEntry> entries,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: isDark ? AppThemeData.lynch950 : AppThemeData.primaryWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppThemeData.primary500,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      TextCustom(
                        title: "Tax & Other Breakdown".tr,
                        fontSize: 16,
                        fontFamily: FontFamily.bold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: TextCustom(
                        title: "No tax or fee components on this order.".tr,
                        fontSize: 13,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                      ),
                    )
                  else
                    for (final e in entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextCustom(
                                title: e.label,
                                fontSize: 13,
                                color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch700,
                              ),
                            ),
                            TextCustom(
                              title: Constant.amountShow(amount: e.amount.toStringAsFixed(2)),
                              fontSize: 13,
                              fontFamily: FontFamily.medium,
                              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: TextCustom(
                        title: "Close".tr,
                        fontSize: 13,
                        fontFamily: FontFamily.bold,
                        color: AppThemeData.primary500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ====================================================================
  //  EXTRAS  —  coupon, OTP, cancellation, admin commission
  // ====================================================================
  Widget _extrasCard(BuildContext context, bool isDark, OrderDetailController c) {
    final order = c.bookingModel.value;
    final tiles = <Widget>[];
    if (order.coupon != null && (order.coupon?.id ?? '').isNotEmpty) {
      final coupon = order.coupon!;
      // `isFix == true` → fixed-amount coupon (₹50 off);
      // `isFix == false` (or null) → percentage coupon (10% off).
      final off = coupon.isFix == true ? "${Constant.amountShow(amount: coupon.amount ?? '0')} ${'off'.tr}" : "${coupon.amount ?? '0'}% ${'off'.tr}";
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.local_offer_rounded,
        tone: const Color(0xff7338B3),
        label: "Coupon Applied".tr,
        primary: coupon.code ?? coupon.title ?? '—',
        secondary: off,
      ));
    }
    if ((order.otp ?? '').isNotEmpty) {
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.lock_rounded,
        tone: const Color(0xff0479C7),
        label: "Delivery OTP".tr,
        primary: order.otp!,
        secondary: "Share with the driver to confirm hand-off".tr,
      ));
    }
    if (c.isCancelled) {
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.cancel_rounded,
        tone: AppThemeData.danger300,
        label: order.orderStatus == OrderStatus.orderRejected ? "Rejected".tr : "Cancelled".tr,
        primary: (order.cancelledBy ?? '').isNotEmpty ? "${'By'.tr} ${order.cancelledBy}" : "—",
        secondary: (order.cancelledReason ?? '').isNotEmpty ? order.cancelledReason : null,
      ));
    }
    final ven = order.adminCommissionVendor;
    if (ven != null && ven.active == true) {
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.account_balance_rounded,
        tone: const Color(0xffF87626),
        label: "Vendor Commission".tr,
        primary: ven.isFix == true ? Constant.amountShow(amount: ven.value ?? '0') : "${ven.value ?? '0'}%",
        secondary: ven.isFix == true ? "Fixed".tr : "Percentage".tr,
      ));
    }
    final drv = order.adminCommissionDriver;
    if (drv != null && drv.active == true) {
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.account_balance_wallet_rounded,
        tone: const Color(0xff0CB9C1),
        label: "Driver Commission".tr,
        primary: drv.isFix == true ? Constant.amountShow(amount: drv.value ?? '0') : "${drv.value ?? '0'}%",
        secondary: drv.isFix == true ? "Fixed".tr : "Percentage".tr,
      ));
    }
    if ((order.transactionPaymentId ?? '').isNotEmpty) {
      tiles.add(_extraTile(
        isDark: isDark,
        icon: Icons.qr_code_2_rounded,
        tone: const Color(0xff16A34A),
        label: "Transaction ID".tr,
        primary: order.transactionPaymentId!,
        secondary: c.paymentTypeLabel,
      ));
    }

    return SectionCard(
      title: "Additional Information".tr,
      child: LayoutBuilder(builder: (context, constraints) {
        final cols = constraints.maxWidth < 600
            ? 1
            : constraints.maxWidth < 1000
                ? 2
                : 3;
        const gap = 12.0;
        final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: tiles.map((t) => SizedBox(width: w, child: t)).toList(),
        );
      }),
    );
  }

  Widget _extraTile({
    required bool isDark,
    required IconData icon,
    required Color tone,
    required String label,
    required String primary,
    String? secondary,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withOpacity(isDark ? 0.30 : 0.18)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tone.withOpacity(isDark ? 0.22 : 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: tone, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: label,
                  fontSize: 11,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
                const SizedBox(height: 2),
                TextCustom(
                  title: primary,
                  fontSize: 14,
                  fontFamily: FontFamily.bold,
                  color: tone,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                if ((secondary ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  TextCustom(
                    title: secondary!,
                    fontSize: 11,
                    color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch600,
                    maxLine: 2,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  //  HELPERS
  // ====================================================================
  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
      boxShadow: [
        if (!isDark)
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
      ],
    );
  }
}

// =====================================================================
//  Small value-objects used by the helper methods above.
// =====================================================================

class _KpiSpec {
  final String label;
  final String value;
  final String? sub;
  final IconData icon;
  final Color tone;

  const _KpiSpec({
    required this.label,
    required this.value,
    this.sub,
    required this.icon,
    required this.tone,
  });
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  final bool multiLine;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.multiLine = false,
  });
}

class _TimelineStage {
  final String title;
  final IconData icon;
  final bool reached;
  final bool isFailure;

  const _TimelineStage({
    required this.title,
    required this.icon,
    required this.reached,
    this.isFailure = false,
  });
}

/// Pretty label for a CartModel.variation. Joins the variation name
/// with each of its option name/price pairs for inline display next to
/// the item in the items table.
String _variationLabel(dynamic v) {
  final name = v?.name as String?;
  final options = (v?.optionList as List?) ?? const [];
  final parts = <String>[];
  if ((name ?? '').isNotEmpty) parts.add(name!);
  for (final o in options) {
    final n = o?.name as String?;
    if ((n ?? '').isNotEmpty) parts.add(n!);
  }
  return parts.join(' · ');
}

/// Single entry in the "Tax & Other" tooltip popup that opens when the
/// admin taps the (i) icon next to that line in the payment summary.
class _BreakdownEntry {
  final String label;
  final double amount;

  const _BreakdownEntry({required this.label, required this.amount});
}

/// A horizontal dashed divider used between rows in the payment
/// summary card. Adapts dash density to the available width via a
/// CustomPainter.
class _DashedDivider extends StatelessWidget {
  final Color color;
  final double height;
  final double dashWidth;
  final double dashSpace;

  const _DashedDivider({
    required this.color,
    this.height = 1,
    this.dashWidth = 4,
    this.dashSpace = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _DashedLinePainter(
          color: color,
          dashWidth: dashWidth,
          dashSpace: dashSpace,
          strokeWidth: height,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  _DashedLinePainter({
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      color != oldDelegate.color || dashWidth != oldDelegate.dashWidth || dashSpace != oldDelegate.dashSpace || strokeWidth != oldDelegate.strokeWidth;
}
