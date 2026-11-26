// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/chat_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutterflow_paginate_firestore/paginate_firestore.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '../../../routes/app_pages.dart';
import '../controllers/support_user_dashboard_controller.dart';

/// Support agent dashboard.
///
/// Standardised to match the admin-panel detail-screen pattern used by
/// the Customer / Owner / Driver / Restaurant detail views:
///
///   1. Breadcrumb header card (title + path + online/offline toggle)
///   2. KPI stats row — four info tiles with brand-toned icon halos
///   3. Section card — title + rows-per-page dropdown + DataTable + pagination
///   4. EmptyStateView when no tickets are open today
class SupportUserDashboardView extends GetView<SupportUserDashboardController> {
  const SupportUserDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: SupportUserDashboardController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
            width: 270,
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(isDrawer: true),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
              Expanded(
                child: Padding(
                  padding: paddingEdgeInsets(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _headerCard(context, themeChange, controller),
                        const SizedBox(height: 16),
                        _statsRow(context, themeChange, controller),
                        const SizedBox(height: 16),
                        _ticketsCard(context, themeChange, controller),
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
  //  HEADER  CARD  —  title + breadcrumb + online toggle
  // ====================================================================
  Widget _headerCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    SupportUserDashboardController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        ),
        boxShadow: [
          if (!isDark)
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
          // Brand-toned icon halo — same pattern as the detail-screen
          // headers; reads as a section badge so the title doesn't sit
          // alone on the page.
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.support_agent_rounded,
              color: AppThemeData.primary500,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: controller.title.value.tr,
                  fontSize: 20,
                  fontFamily: FontFamily.bold,
                ),
                const SizedBox(height: 4),
                Row(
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
                    const TextCustom(
                      title: ' / ',
                      fontSize: 13,
                      fontFamily: FontFamily.medium,
                      color: AppThemeData.lynch500,
                    ),
                    TextCustom(
                      title: controller.title.value.tr,
                      fontSize: 13,
                      fontFamily: FontFamily.medium,
                      color: AppThemeData.primary500,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Online/offline pill — only support-role agents can flip their
          // own status. Hidden for admins, who simply view the queue.
          if (controller.employeeModel.value.roleId == Constant.supportRoleId)
            Obx(() => _onlinePill(controller, isDark)),
        ],
      ),
    );
  }

  Widget _onlinePill(SupportUserDashboardController controller, bool isDark) {
    final bool online = controller.isOnline.value;
    return GestureDetector(
      onTap: () {
        if (Constant.isDemo) {
          DialogBox.demoDialogBox();
        } else {
          controller.toggleOnlineStatus();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        height: 38,
        width: 110,
        decoration: BoxDecoration(
          color: online ? AppThemeData.success300 : AppThemeData.danger300,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: (online ? AppThemeData.success300 : AppThemeData.danger300).withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: online ? Alignment.centerLeft : Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextCustom(
                  title: online ? "Online".tr : "Offline".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.bold,
                  color: AppThemeData.primaryWhite,
                ),
              ),
            ),
            AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              alignment: online ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppThemeData.primaryWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Icon(
                  online ? Icons.check_rounded : Icons.close_rounded,
                  color: online ? AppThemeData.success300 : AppThemeData.danger300,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ====================================================================
  //  KPI  STATS  ROW
  // ====================================================================
  //
  // Four info-only tiles. Unlike the customer / owner / driver detail
  // screens, the Support Dashboard has a single section below (today's
  // tickets), so these tiles don't drive section navigation — they're
  // pure summaries of the agent's queue.
  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    SupportUserDashboardController controller,
  ) {
    final tiles = [
      _KpiTile(
        label: "All Tickets".tr,
        value: () => "${controller.allTickets.value}",
        icon: Icons.confirmation_number_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        label: "All Pending".tr,
        value: () => "${controller.allPending.value}",
        icon: Icons.pending_actions_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiTile(
        label: "Today's Pending".tr,
        value: () => "${controller.todayPending.value}",
        icon: Icons.hourglass_top_rounded,
        tone: const Color(0xff0479C7),
      ),
      _KpiTile(
        label: "Today's Active".tr,
        value: () => "${controller.todayActive.value}",
        icon: Icons.headset_mic_rounded,
        tone: const Color(0xffF85A40),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid: 1 col on mobile, 2 on tablet, 4 on desktop.
        final int cols = ResponsiveWidget.isMobile(context)
            ? 1
            : ResponsiveWidget.isTablet(context)
                ? 2
                : 4;
        const double gap = 16;
        final double itemWidth =
            (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: tiles
              .map(
                (t) => SizedBox(
                  width: itemWidth,
                  child: _kpiTileWidget(themeChange, t),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _kpiTileWidget(DarkThemeProvider themeChange, _KpiTile tile) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        ),
        boxShadow: [
          if (!isDark)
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
              color: tile.tone.withOpacity(isDark ? 0.20 : 0.12),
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
                const SizedBox(height: 4),
                Obx(
                  () => TextCustom(
                    title: tile.value(),
                    fontSize: 22,
                    fontFamily: FontFamily.bold,
                    color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                    maxLine: 1,
                    textOverflow: TextOverflow.ellipsis,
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
  //  TICKETS  SECTION  CARD
  // ====================================================================
  Widget _ticketsCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    SupportUserDashboardController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        ),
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
        children: [
          // Section header — title + subtitle on the left, rows-per-page
          // dropdown on the right. Wraps gracefully on narrow screens.
          LayoutBuilder(
            builder: (context, c) {
              final bool tight = c.maxWidth < 540;
              final titleBlock = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(
                    title: "Today's Tickets".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.bold,
                    color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                  ),
                  const SizedBox(height: 2),
                  Obx(
                    () => TextCustom(
                      title: "${controller.supportTicketList.length} ${'open today'.tr}",
                      fontSize: 12,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    ),
                  ),
                ],
              );
              final rowsControl = NumberOfRowsDropDown(controller: controller);

              if (tight) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titleBlock,
                    const SizedBox(height: 12),
                    Align(alignment: Alignment.centerLeft, child: rowsControl),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: titleBlock),
                  const SizedBox(width: 12),
                  rowsControl,
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Body — loader, empty state, or paginated table.
          Obx(() {
            if (controller.isLoading.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Center(child: Constant.loader()),
              );
            }
            if (controller.supportTicketList.isEmpty) {
              return EmptyStateView(
                icon: Icons.support_agent_rounded,
                title: "No Open Tickets".tr,
                subtitle:
                    "You're all caught up — no pending or active tickets are waiting on you today. New tickets will show up here as customers, owners and drivers reach out.".tr,
                tone: AppThemeData.primary500,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: Constant.tableWidth(context),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _ticketsTable(context, themeChange, controller),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Pagination footer — right-aligned, hidden for single-page lists.
                Obx(
                  () => Visibility(
                    visible: controller.totalPage.value > 1,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: WebPagination(
                          currentPage: controller.currentPage.value,
                          totalPage: controller.totalPage.value,
                          displayItemCount: controller.pageValue("5"),
                          onPageChanged: (page) {
                            controller.currentPage.value = page;
                            controller.setPagination(controller.totalItemPerPage.value);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _ticketsTable(
    BuildContext context,
    DarkThemeProvider themeChange,
    SupportUserDashboardController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    if (controller.currentPageTickets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: TextCustom(
          title: "No Data available".tr,
          textAlign: TextAlign.center,
        ),
      );
    }
    return DataTable(
      horizontalMargin: 20,
      columnSpacing: 30,
      dataRowMaxHeight: 65,
      headingRowHeight: 60,
      border: TableBorder.all(
        color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        borderRadius: BorderRadius.circular(12),
      ),
      headingRowColor: WidgetStateColor.resolveWith(
        (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
      ),
      columns: [
        CommonUI.dataColumnWidget(context,
            columnTitle: "User Name".tr,
            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
        CommonUI.dataColumnWidget(context,
            columnTitle: "Employee Name".tr,
            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
        CommonUI.dataColumnWidget(context,
            columnTitle: "Type".tr,
            width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06),
        CommonUI.dataColumnWidget(context,
            columnTitle: "Issue".tr,
            width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.16),
        CommonUI.dataColumnWidget(context,
            columnTitle: "CreatedAt".tr,
            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
        CommonUI.dataColumnWidget(context,
            columnTitle: "Status".tr,
            width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.08),
        if (Constant.checkPermission("Help & Support", "isView") || Constant.checkPermission("Help & Support", "isDelete"))
          CommonUI.dataColumnWidget(context,
              columnTitle: "Actions".tr,
              width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
      ],
      rows: controller.currentPageTickets.map((ticket) => _ticketRow(context, themeChange, controller, ticket)).toList(),
    );
  }

  DataRow _ticketRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    SupportUserDashboardController controller,
    HelpSupportModel ticket,
  ) {
    final isDark = themeChange.isDarkTheme();
    return DataRow(
      cells: [
        // ── User name (looked up by ticket.type) ────────────────────────
        DataCell(
          FutureBuilder(
            future: ticket.type == Constant.user
                ? FireStoreUtils.getCustomerByCustomerID(ticket.userId.toString())
                : ticket.type == Constant.owner
                    ? FireStoreUtils.getOwnerByOwnerId(ticket.userId.toString())
                    : FireStoreUtils.getDriverByDriverID(ticket.userId.toString()),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox();
              }
              if (snapshot.hasError) {
                return TextCustom(title: "Error ; ${snapshot.error}");
              }
              final userName = ticket.type == Constant.user
                  ? (snapshot.data as UserModel).fullNameString()
                  : ticket.type == Constant.owner
                      ? (snapshot.data as OwnerModel).fullNameString()
                      : (snapshot.data as DriverUserModel).fullNameString();
              return TextCustom(title: userName.isEmpty ? "N/A" : userName);
            },
          ),
        ),
        // ── Employee assigned ───────────────────────────────────────────
        DataCell(
          ticket.status == Constant.ticketPending
              ? const TextCustom(title: "-")
              : FutureBuilder<EmployeeModel?>(
                  future: FireStoreUtils.getEmployeeByEmployeeId(ticket.employeeId.toString()),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return TextCustom(title: "Loading...".tr);
                    }
                    if (snapshot.hasError) {
                      return const TextCustom(title: "Error");
                    }
                    return InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => ticketDetailsDialog(context, ticket, controller),
                        );
                      },
                      child: TextCustom(title: snapshot.data?.fullNameString() ?? "Unknown"),
                    );
                  },
                ),
        ),
        // ── Type chip ───────────────────────────────────────────────────
        DataCell(_typeChip(ticket.type, isDark)),
        // ── Issue summary ───────────────────────────────────────────────
        DataCell(
          Container(
            width: 250,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: TextCustom(
              title: ticket.issue.toString(),
              maxLine: 3,
              textOverflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
            ),
          ),
        ),
        // ── Created at ──────────────────────────────────────────────────
        DataCell(
          TextCustom(
            title: ticket.openAt == null ? "-" : Constant.timestampToDateTime(ticket.openAt!),
          ),
        ),
        // ── Status chip ─────────────────────────────────────────────────
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Constant().getStatusContainerColor(ticket.status, isDark),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextCustom(
              title: Constant().getStatusText(ticket.status),
              fontSize: 12,
              fontFamily: FontFamily.medium,
              color: Constant().getStatusColor(ticket.status),
            ),
          ),
        ),
        // ── Actions ─────────────────────────────────────────────────────
        if (Constant.checkPermission("Help & Support", "isView") ||
            Constant.checkPermission("Help & Support", "isDelete") ||
            Constant.checkPermission("Help & Support", "isUpdate"))
          DataCell(_ticketRowActions(context, controller, ticket)),
      ],
    );
  }

  Widget _typeChip(String? type, bool isDark) {
    String label;
    Color tone;
    IconData icon;
    if (type == Constant.user) {
      label = "Customer".tr;
      tone = const Color(0xff0479C7);
      icon = Icons.person_rounded;
    } else if (type == Constant.owner) {
      label = "Owner".tr;
      tone = const Color(0xff7338B3);
      icon = Icons.storefront_rounded;
    } else if (type == Constant.driver) {
      label = "Driver".tr;
      tone = const Color(0xff0CB9C1);
      icon = Icons.delivery_dining_rounded;
    } else {
      label = "—";
      tone = AppThemeData.lynch400;
      icon = Icons.help_outline_rounded;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tone),
          const SizedBox(width: 6),
          TextCustom(
            title: label,
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: tone,
          ),
        ],
      ),
    );
  }

  Widget _ticketRowActions(
    BuildContext context,
    SupportUserDashboardController controller,
    HelpSupportModel ticket,
  ) {
    if (ticket.status == Constant.ticketPending) {
      return CustomButtonWidget(
        title: "Accept".tr,
        height: 40,
        width: 100,
        onPress: () => _acceptTicket(context, controller, ticket),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Constant.checkPermission("Help & Support", "isView"))
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => ticketDetailsDialog(context, ticket, controller),
              );
            },
            child: SvgPicture.asset(
              "assets/icons/ic_eye.svg",
              height: 16,
              width: 16,
              colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
            ),
          ).paddingOnly(right: 10),
        if (Constant.checkPermission("Help & Support", "isUpdate"))
          InkWell(
            onTap: () async {
              if (Constant.isDemo) {
                DialogBox.demoDialogBox();
              } else {
                showDialog(
                  context: context,
                  builder: (context) => helpSupportChatDialog(context, ticket, controller),
                );
              }
            },
            child: SvgPicture.asset(
              "assets/icons/ChatText.svg",
              height: 18,
              width: 18,
              colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
            ),
          ).paddingOnly(right: 10),
        if (Constant.checkPermission("Help & Support", "isDelete"))
          InkWell(
            onTap: () async {
              if (Constant.isDemo) {
                DialogBox.demoDialogBox();
              } else {
                bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                if (confirmDelete) {
                  await controller.removeTicket(ticket);
                }
              }
            },
            child: SvgPicture.asset(
              "assets/icons/ic_delete.svg",
              height: 16,
              width: 16,
            ),
          ),
      ],
    );
  }

  Future<void> _acceptTicket(
    BuildContext context,
    SupportUserDashboardController controller,
    HelpSupportModel ticket,
  ) async {
    if (Constant.isDemo) {
      DialogBox.demoDialogBox();
      return;
    }
    if (controller.hasOtherActiveTickets(ticket.id!)) {
      ShowToastDialog.errorToast("You can handle only one active ticket at a time.".tr);
      return;
    }
    try {
      Constant.waitingLoader();
      ticket.employeeId = FireStoreUtils.getCurrentUid();
      ticket.status = Constant.ticketActive;
      await FireStoreUtils.updateTicket(ticket);
      await _notifyAcceptance(ticket);
      controller.supportTicketList.refresh();
      Get.back();
      showDialog(
        context: context,
        builder: (context) => helpSupportChatDialog(context, ticket, controller),
      );
    } catch (e) {
      Get.back();
      ShowToastDialog.errorToast("Failed to accept ticket".tr);
    }
  }

  Future<void> _notifyAcceptance(HelpSupportModel ticket) async {
    if (ticket.type == Constant.user) {
      final customer = await FireStoreUtils.getCustomerByCustomerID(ticket.userId!);
      if (customer != null && (customer.fcmToken ?? '').isNotEmpty) {
        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          isNewOrder: false,
          token: customer.fcmToken!,
          title: "Support Ticket Accepted",
          body: "Your support ticket has been accepted by our team.",
          payload: {
            "ticketId": ticket.id,
            "orderId": ticket.orderId,
            "customerId": customer.id,
            "senderId": FireStoreUtils.getCurrentUid(),
            "type": "support",
            'userType': Constant.user,
          },
        );
      }
    } else if (ticket.type == Constant.owner) {
      final owner = await FireStoreUtils.getOwnerByOwnerId(ticket.userId!);
      if (owner != null && (owner.fcmToken ?? '').isNotEmpty) {
        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          isNewOrder: false,
          token: owner.fcmToken!,
          title: "Support Ticket Accepted",
          body: "Your support ticket has been accepted by our team.",
          payload: {
            "ticketId": ticket.id,
            "orderId": ticket.orderId,
            "ownerId": owner.id,
            "senderId": FireStoreUtils.getCurrentUid(),
            "type": "support",
            'userType': Constant.restaurant,
          },
        );
      }
    } else if (ticket.type == Constant.driver) {
      final driver = await FireStoreUtils.getDriverByDriverID(ticket.userId!);
      if (driver != null && (driver.fcmToken ?? '').isNotEmpty) {
        await SendNotification.sendOneNotification(
          isSaveNotification: true,
          isNewOrder: false,
          token: driver.fcmToken!,
          title: "Support Ticket Accepted",
          body: "Your support ticket has been accepted by our team.",
          payload: {
            "ticketId": ticket.id,
            "orderId": ticket.orderId,
            "driverId": driver.driverId,
            "senderId": FireStoreUtils.getCurrentUid(),
            "type": "support",
            'userType': Constant.driver,
          },
        );
      }
    }
  }
}

/// Small value-object for the KPI tile row.
class _KpiTile {
  final String label;
  final String Function() value;
  final IconData icon;
  final Color tone;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
  });
}

// ======================================================================
//  TICKET  DETAILS  DIALOG
// ======================================================================
Dialog ticketDetailsDialog(BuildContext context, HelpSupportModel ticketModel, SupportUserDashboardController controller) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isPending = ticketModel.status == Constant.ticketPending;
  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextCustom(title: '${controller.titleDialog}'.tr, fontSize: 18),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                child: TextCustom(
                                  title: ticketModel.type == Constant.user
                                      ? "Customer Details".tr
                                      : ticketModel.type == Constant.owner
                                          ? "Owner Details"
                                          : "Driver Details",
                                  fontSize: 16,
                                  textAlign: TextAlign.start,
                                  fontFamily: FontFamily.bold,
                                  color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Name :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var userName = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).fullNameString()
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).fullNameString()
                                                  : (snapshot.data as DriverUserModel).fullNameString());
                                          return TextCustom(title: userName.isEmpty ? "N/A" : userName.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Email :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var email = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).email
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).email
                                                  : (snapshot.data as DriverUserModel).email);
                                          return TextCustom(title: email!.isEmpty ? "N/A" : email.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "PhoneNumber :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var countryCode = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).countryCode
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).countryCode
                                                  : (snapshot.data as DriverUserModel).countryCode);
                                          var phoneNumber = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).phoneNumber
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).phoneNumber
                                                  : (snapshot.data as DriverUserModel).phoneNumber);
                                          return TextCustom(title: "$countryCode $phoneNumber");
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          10.height
                        ],
                      ),
                    ),
                    if (!isPending) ...[
                      12.height,
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                            border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                  child: TextCustom(
                                    title: "Employee Details".tr,
                                    fontSize: 16,
                                    textAlign: TextAlign.start,
                                    fontFamily: FontFamily.bold,
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Name :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "Employee Deleted".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.fullNameString(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Email :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.email.toString(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "PhoneNumber :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: "${snapshot.data!.countryCode.toString()} ${snapshot.data!.phoneNumber.toString()}",
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            10.height
                          ],
                        ),
                      ),
                    ],
                    12.height,
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextCustom(
                                        title: ticketModel.issue.toString(),
                                        fontSize: 16,
                                        fontFamily: FontFamily.bold,
                                        textAlign: TextAlign.start,
                                        color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                      ),
                                    ),
                                    8.width,
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Constant().getStatusContainerColor(ticketModel.status, themeChange.isDarkTheme()),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: TextCustom(
                                        title: Constant().getStatusText(ticketModel.status),
                                        fontSize: 12,
                                        fontFamily: FontFamily.medium,
                                        color: Constant().getStatusColor(ticketModel.status),
                                      ),
                                    )
                                  ],
                                ),
                                8.height,
                                TextCustom(
                                  title: controller.getIssueDescription(ticketModel.issue),
                                  fontSize: 14,
                                  maxLine: 5,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch700,
                                ),
                              ],
                            ),
                          ),
                          if (ticketModel.photo != null && ticketModel.photo!.isNotEmpty) ...[
                            Container(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                border: Border.all(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200,
                                ),
                              ),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: ticketModel.photo!.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemBuilder: (context, index) {
                                  return NetworkImageWidget(
                                    borderRadius: 12,
                                    imageUrl: ticketModel.photo![index],
                                    fit: BoxFit.cover,
                                    errorWidget: Image.asset(
                                      "assets/image/ads_img.png",
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButtonWidget(
                buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                title: "Close".tr,
                onPress: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(width: 8),
              if (ticketModel.status == Constant.ticketPending)
                CustomButtonWidget(
                  title: "Accept".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.hasOtherActiveTickets(ticketModel.id!)) {
                        ShowToastDialog.errorToast(
                          "You can handle only one active ticketModel at a time.".tr,
                        );
                        return;
                      }
                      try {
                        Constant.waitingLoader();
                        ticketModel.status = Constant.ticketActive;
                        await FireStoreUtils.updateTicket(ticketModel);
                        if (ticketModel.type == Constant.user) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.user
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.owner) {
                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                          if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: owner.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "ownerId": owner.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.restaurant
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.driver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "driverId": driver.driverId,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.driver
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        Get.back();
                        showDialog(context: context, builder: (context) => helpSupportChatDialog(context, ticketModel, controller));
                      } catch (e) {
                        Get.back();
                        ShowToastDialog.errorToast("Failed to accept ticket".tr);
                      }
                    }
                  },
                ),
              if (ticketModel.status == Constant.ticketActive)
                CustomButtonWidget(
                  title: "Complete".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      try {
                        Constant.waitingLoader();
                        ticketModel.status = Constant.ticketComplete;
                        ticketModel.closeAt = Timestamp.now();
                        await FireStoreUtils.updateTicket(ticketModel);
                        if (ticketModel.type == Constant.user) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "orderId": ticketModel.orderId,
                                "ticketId": ticketModel.id,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.user
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.owner) {
                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                          if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: owner.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "ownerId": owner.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.restaurant
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.driver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "driverId": driver.driverId,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.driver
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        Get.back();
                        Navigator.pop(context);
                      } catch (e) {
                        Get.back();
                        ShowToastDialog.errorToast("Failed to complete ticket".tr);
                      }
                    }
                  },
                ),
            ],
          ).paddingOnly(bottom: 12, right: 12),
        ],
      ),
    ),
  );
}

// ======================================================================
//  HELP / SUPPORT  CHAT  DIALOG
// ======================================================================
Dialog helpSupportChatDialog(BuildContext context, HelpSupportModel ticketModel, SupportUserDashboardController controller) {
  controller.supportTicketModel.value = ticketModel;
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isComplete = ticketModel.status == Constant.ticketComplete;

  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      height: 600,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
            ),
            child: Row(
              children: [
                TextCustom(
                  title: "Support Chat".tr,
                  fontSize: 18,
                ),
                const Spacer(),
                if (Constant.checkPermission("Help & Support", "isUpdate"))
                  if (ticketModel.status == Constant.ticketActive)
                    CustomButtonWidget(
                      buttonColor: AppThemeData.primary500,
                      title: "Complete".tr,
                      onPress: () async {
                        if (Constant.isDemo) {
                          DialogBox.demoDialogBox();
                        } else {
                          try {
                            Constant.waitingLoader();
                            ticketModel.status = Constant.ticketComplete;
                            ticketModel.closeAt = Timestamp.now();
                            await FireStoreUtils.updateTicket(ticketModel);
                            if (ticketModel.type == Constant.user) {
                              UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                              if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                                await SendNotification.sendOneNotification(
                                  isSaveNotification: true,
                                  isNewOrder: false,
                                  token: customer.fcmToken!,
                                  title: "Support Ticket Completed",
                                  body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                  payload: {
                                    "ticketId": ticketModel.id,
                                    "orderId": ticketModel.orderId,
                                    "customerId": customer.id,
                                    "senderId": FireStoreUtils.getCurrentUid(),
                                    "type": "support",
                                    'userType': Constant.user
                                  },
                                );
                              }
                            } else if (ticketModel.type == Constant.owner) {
                              OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                              if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                                await SendNotification.sendOneNotification(
                                  isSaveNotification: true,
                                  isNewOrder: false,
                                  token: owner.fcmToken!,
                                  title: "Support Ticket Completed",
                                  body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                  payload: {
                                    "ticketId": ticketModel.id,
                                    "orderId": ticketModel.orderId,
                                    "ownerId": owner.id,
                                    "senderId": FireStoreUtils.getCurrentUid(),
                                    "type": "support",
                                    'userType': Constant.restaurant
                                  },
                                );
                              }
                            } else if (ticketModel.type == Constant.driver) {
                              DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                              if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                                await SendNotification.sendOneNotification(
                                  isSaveNotification: true,
                                  isNewOrder: false,
                                  token: driver.fcmToken!,
                                  title: "Support Ticket Completed",
                                  body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                  payload: {
                                    "ticketId": ticketModel.id,
                                    "orderId": ticketModel.orderId,
                                    "driverId": driver.driverId,
                                    "senderId": FireStoreUtils.getCurrentUid(),
                                    "type": "support",
                                    'userType': Constant.driver
                                  },
                                );
                              }
                            } else {}
                            controller.supportTicketList.refresh();
                            Get.back();
                            Navigator.pop(context);
                          } catch (e) {
                            Get.back();
                            ShowToastDialog.errorToast("Failed to complete ticket".tr);
                          }
                        }
                      },
                    ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          spaceH(),
          Expanded(
            child: PaginateFirestore(
              scrollDirection: Axis.vertical,
              query: FireStoreUtils.fireStore.collection(CollectionName.helpSupportChat).doc(ticketModel.id).collection("chats").orderBy("timestamp", descending: true),
              itemBuilderType: PaginateBuilderType.listView,
              reverse: true,
              isLive: true,
              physics: const BouncingScrollPhysics(),
              onEmpty: Center(child: TextCustom(title: "No conversation found".tr)),
              itemBuilder: (context, documentSnapshots, index) {
                ChatModel chatModel = ChatModel.fromJson(documentSnapshots[index].data() as Map<String, dynamic>);
                bool isMe = chatModel.senderId == ticketModel.employeeId;
                return chatBubbles(isMe, chatModel, themeChange);
              },
            ),
          ),
          if (!isComplete)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextFormField(
                hintText: "Type Message Here..".tr,
                title: "",
                controller: controller.messageController.value,
                suffix: InkWell(
                  onTap: () {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.messageController.value.text.trim().isNotEmpty) {
                        controller.sendMessage();
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
                    child: SvgPicture.asset(
                      "assets/icons/ic_send.svg",
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(
                        AppThemeData.primary300,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Row chatBubbles(bool isMe, ChatModel chatModel, themeChange) {
  return Row(
    mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
    children: [
      Flexible(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isMe
                ? AppThemeData.primary100
                : themeChange.isDarkTheme()
                    ? AppThemeData.lynch800
                    : AppThemeData.lynch200,
            borderRadius: isMe
                ? const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  )
                : const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
          ),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              TextCustom(
                title: chatModel.message ?? "",
                fontSize: 14,
                color: isMe
                    ? AppThemeData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemeData.primaryWhite
                        : AppThemeData.primaryBlack,
              ),
              const SizedBox(height: 10),
              TextCustom(
                title: "${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                fontSize: 12,
                color: isMe
                    ? AppThemeData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemeData.primaryWhite
                        : AppThemeData.primaryBlack,
              ),
            ],
          ),
        ).paddingOnly(left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
      ),
    ],
  );
}
