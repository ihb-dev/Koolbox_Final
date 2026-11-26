import 'dart:io';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../routes/app_pages.dart';
import '../controllers/subscription_plans_controller.dart';

class SubscriptionPlansView extends GetView<SubscriptionPlansController> {
  const SubscriptionPlansView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: SubscriptionPlansController(),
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
                        spaceH(height: 16),
                        _statsRow(context, themeChange, controller),
                        spaceH(height: 16),
                        _plansCard(context, themeChange, controller),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  HEADER  CARD  —  title + breadcrumb + "Add" CTA
  // ────────────────────────────────────────────────────────────────────
  Widget _headerCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    SubscriptionPlansController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.workspace_premium_rounded, color: AppThemeData.primary500, size: 24),
          ),
          spaceW(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: FontFamily.bold),
                spaceH(height: 4),
                Row(children: [
                  InkWell(
                    onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                    child: TextCustom(
                      title: "Dashboard".tr,
                      fontSize: 13,
                      fontFamily: FontFamily.medium,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    ),
                  ),
                  const TextCustom(title: ' / ', fontSize: 13, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                  TextCustom(title: controller.title.value.tr, fontSize: 13, fontFamily: FontFamily.medium, color: AppThemeData.primary500),
                ]),
              ],
            ),
          ),
          if (Constant.checkPermission("Subscription Plans", "isCreate"))
            CustomButtonWidget(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              title: "+ Add Subscription Plan".tr,
              onPress: () {
                controller.setDefaultData();
                showDialog(context: context, builder: (context) => const AddSubscriptionDialog());
              },
            ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  KPI  STATS  ROW  —  one tile per plan
  //
  //  Each tile is a per-plan summary card showing the plan's title and
  //  two metrics: how many people purchased it and the total revenue
  //  earned from those purchases. Free plans omit the revenue value.
  //
  //  Tones rotate from a small palette so adjacent tiles visually
  //  differ — the colour itself is purely decorative, it doesn't carry
  //  status meaning.
  // ────────────────────────────────────────────────────────────────────
  static const List<Color> _planTones = [
    Color(0xff7338B3), // purple
    Color(0xff0CB9C1), // teal
    Color(0xff0479C7), // blue
    Color(0xffF85A40), // orange-red
    Color(0xffF87626), // amber-orange
    Color(0xff16A34A), // green
  ];

  Widget _statsRow(
    BuildContext context,
    DarkThemeProvider themeChange,
    SubscriptionPlansController controller,
  ) {
    final isDark = themeChange.isDarkTheme();

    // No plans yet → don't render an empty row of tiles.
    if (controller.subscriptionPlanList.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(builder: (context, constraints) {
      // Per-plan tiles are denser than the global stats tiles, so use
      // the same responsive column count as before.
      final int cols = ResponsiveWidget.isMobile(context)
          ? 1
          : ResponsiveWidget.isTablet(context)
              ? 2
              : 4;
      const double gap = 16;
      final double itemWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;

      final children = <Widget>[];
      for (int i = 0; i < controller.subscriptionPlanList.length; i++) {
        final plan = controller.subscriptionPlanList[i];
        final tone = _planTones[i % _planTones.length];
        children.add(
          SizedBox(
            width: itemWidth,
            child: _planKpiTile(controller, themeChange, plan, tone, isDark),
          ),
        );
      }
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: children,
      );
    });
  }

  /// Per-plan KPI card. Renders the plan's icon + title + a status pill,
  /// followed by two stacked metrics — Subscribers and Revenue.
  Widget _planKpiTile(
    SubscriptionPlansController controller,
    DarkThemeProvider themeChange,
    dynamic plan,
    Color tone,
    bool isDark,
  ) {
    final bool isFree = plan.type == "free";
    final bool isActive = plan.status == true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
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
          // Top row: plan thumbnail + plan title + status pill.
          //
          // We render the plan's own image inside a tinted halo so each
          // tile is visually identifiable at a glance. If the plan
          // hasn't uploaded an image yet, fall back to the generic
          // workspace_premium icon in the brand tone.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: tone.withOpacity(isDark ? 0.20 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ((plan.image as String?)?.isNotEmpty ?? false)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: NetworkImageWidget(
                          imageUrl: plan.image,
                          fit: BoxFit.cover,
                          height: 36,
                          width: 36,
                        ),
                      )
                    : Icon(Icons.workspace_premium_rounded, color: tone, size: 22),
              ),
              spaceW(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextCustom(
                      title: plan.title ?? "Untitled Plan".tr,
                      fontSize: 14,
                      fontFamily: FontFamily.bold,
                      color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                      maxLine: 1,
                      textOverflow: TextOverflow.ellipsis,
                    ),
                    spaceH(height: 2),
                    TextCustom(
                      title: isFree ? "Free".tr : "Paid".tr,
                      fontSize: 11,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    ),
                  ],
                ),
              ),
              // Tiny active/inactive dot — easier to scan at a glance
              // than reading the row's switch in the table below.
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppThemeData.success300 : AppThemeData.lynch400,
                ),
              ),
            ],
          ),
          spaceH(height: 14),
          // Metrics row: Subscribers | divider | Revenue.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _planMetric(
                  isDark: isDark,
                  label: "Subscribers".tr,
                  valueBuilder: () => Obx(() {
                    if (controller.isOverviewLoading.value) {
                      return _metricValueText("—", isDark);
                    }
                    return _metricValueText(
                      "${controller.subscribersFor(plan.id)}",
                      isDark,
                    );
                  }),
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
              ),
              Expanded(
                child: _planMetric(
                  isDark: isDark,
                  label: "Revenue".tr,
                  valueBuilder: () => Obx(() {
                    if (controller.isOverviewLoading.value) {
                      return _metricValueText("—", isDark);
                    }
                    if (isFree) {
                      return _metricValueText("-", isDark);
                    }
                    final rev = controller.revenueFor(plan.id);
                    return TextCustom(
                      title: Constant.amountShow(amount: rev.toStringAsFixed(2)),
                      fontSize: 16,
                      fontFamily: FontFamily.bold,
                      color: AppThemeData.success300,
                      maxLine: 1,
                      textOverflow: TextOverflow.ellipsis,
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _planMetric({
    required bool isDark,
    required String label,
    required Widget Function() valueBuilder,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextCustom(
            title: label,
            fontSize: 12,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
          spaceH(height: 4),
          valueBuilder(),
        ],
      ),
    );
  }

  Widget _metricValueText(String text, bool isDark) {
    return TextCustom(
      title: text,
      fontSize: 16,
      fontFamily: FontFamily.bold,
      color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
      maxLine: 1,
      textOverflow: TextOverflow.ellipsis,
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  PLANS  TABLE  CARD
  // ────────────────────────────────────────────────────────────────────
  Widget _plansCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    SubscriptionPlansController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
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
        children: [
          // Section header — title + subtitle on the left, rows-per-page on the right.
          LayoutBuilder(builder: (context, c) {
            final bool tight = c.maxWidth < 540;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: "All Plans".tr,
                  fontSize: 16,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                ),
                spaceH(height: 2),
                Obx(() => TextCustom(
                      title: "${controller.subscriptionPlanList.length} ${'plans'.tr}",
                      fontSize: 12,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    )),
              ],
            );
            final rowsControl = NumberOfRowsDropDown(controller: controller);
            if (tight) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBlock,
                  spaceH(height: 12),
                  Align(alignment: Alignment.centerLeft, child: rowsControl),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: titleBlock),
                spaceW(width: 12),
                rowsControl,
              ],
            );
          }),
          spaceH(height: 16),
          if (controller.isLoading.value)
            Padding(
              padding: paddingEdgeInsets(),
              child: Constant.loader(),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: Constant.tableWidth(context)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: controller.subscriptionPlanList.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: TextCustom(
                              title: "No Subscription Plan available".tr,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : DataTable(
                          horizontalMargin: 20,
                          columnSpacing: 30,
                          dataRowMaxHeight: 65,
                          headingRowHeight: 65,
                          border: TableBorder.all(
                            color: isDark ? AppThemeData.lynch900 : AppThemeData.lynch100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          headingRowColor: WidgetStateColor.resolveWith((states) => isDark ? AppThemeData.lynch900 : AppThemeData.lynch100),
                          columns: [
                            CommonUI.dataColumnWidget(context, columnTitle: "Image".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.08),
                            CommonUI.dataColumnWidget(context, columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.10),
                            CommonUI.dataColumnWidget(context,
                                columnTitle: "Description".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.16),
                            CommonUI.dataColumnWidget(context, columnTitle: "Price".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.08),
                            CommonUI.dataColumnWidget(context,
                                columnTitle: "Subscribers".tr, width: ResponsiveWidget.isMobile(context) ? 130 : Constant.tableWidth(context) * 0.09),
                            CommonUI.dataColumnWidget(context, columnTitle: "Revenue".tr, width: ResponsiveWidget.isMobile(context) ? 140 : Constant.tableWidth(context) * 0.10),
                            CommonUI.dataColumnWidget(context,
                                columnTitle: "Expire Days".tr, width: ResponsiveWidget.isMobile(context) ? 130 : Constant.tableWidth(context) * 0.08),
                            CommonUI.dataColumnWidget(context,
                                columnTitle: "Total Orders".tr, width: ResponsiveWidget.isMobile(context) ? 130 : Constant.tableWidth(context) * 0.08),
                            CommonUI.dataColumnWidget(context,
                                columnTitle: "Total Products".tr, width: ResponsiveWidget.isMobile(context) ? 130 : Constant.tableWidth(context) * 0.08),
                            CommonUI.dataColumnWidget(context, columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.06),
                            CommonUI.dataColumnWidget(context, columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.06),
                            if (Constant.checkPermission("Subscription Plans", "isUpdate") || Constant.checkPermission("Subscription Plans", "isDelete"))
                              CommonUI.dataColumnWidget(context, columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : Constant.tableWidth(context) * 0.06),
                          ],
                          rows: controller.subscriptionPlanList
                              .map(
                                (subscription) => DataRow(cells: [
                                  DataCell(
                                    Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      child: NetworkImageWidget(
                                        fit: BoxFit.fill,
                                        imageUrl: '${subscription.image}',
                                        borderRadius: 10,
                                        height: 40,
                                        width: 60,
                                      ),
                                    ),
                                  ),
                                  DataCell(SizedBox(
                                    width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.2,
                                    child: TextCustom(title: subscription.title ?? "N/A".tr, maxLine: 2),
                                  )),
                                  DataCell(SizedBox(
                                    width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.2,
                                    child: TextCustom(title: subscription.description ?? "N/A".tr, maxLine: 2),
                                  )),
                                  DataCell(TextCustom(
                                    title: subscription.type == "free" ? "-" : Constant.amountShow(amount: subscription.price),
                                  )),
                                  // ── Subscribers count for THIS plan ──
                                  // Pull the count out of the controller's
                                  // map by plan id. Reactive (Obx) so it
                                  // fills in from "—" once the aggregate
                                  // load finishes.
                                  DataCell(Obx(() {
                                    if (controller.isOverviewLoading.value) {
                                      return const TextCustom(title: "—");
                                    }
                                    final count = controller.subscribersFor(subscription.id);
                                    return _subscribersChip(count, themeChange);
                                  })),
                                  // ── Revenue earned by THIS plan ──
                                  DataCell(Obx(() {
                                    if (controller.isOverviewLoading.value) {
                                      return const TextCustom(title: "—");
                                    }
                                    final revenue = controller.revenueFor(subscription.id);
                                    if (subscription.type == "free" || revenue <= 0) {
                                      return const TextCustom(title: "-");
                                    }
                                    return TextCustom(
                                      title: Constant.amountShow(amount: revenue.toStringAsFixed(2)),
                                      fontFamily: FontFamily.bold,
                                      color: AppThemeData.success300,
                                    );
                                  })),
                                  DataCell(TextCustom(title: subscription.expireDays ?? "N/A".tr)),
                                  DataCell(TextCustom(title: subscription.totalOrders ?? "N/A".tr)),
                                  DataCell(TextCustom(title: subscription.totalProducts ?? "N/A".tr)),
                                  DataCell(TextCustom(
                                    title: subscription.type == "free"
                                        ? "Free".tr
                                        : subscription.type == "paid"
                                            ? "Paid".tr
                                            : "-",
                                  )),
                                  DataCell(
                                    Transform.scale(
                                      scale: 0.8,
                                      child: CupertinoSwitch(
                                        activeTrackColor: AppThemeData.primary500,
                                        value: subscription.status!,
                                        onChanged: (value) async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            if (Constant.checkPermission("Subscription Plans", "isUpdate") == false) {
                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                              return;
                                            }
                                            subscription.status = value;
                                            await FireStoreUtils.updateSubscriptionPlan(subscription);
                                            controller.getData();
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                  if (Constant.checkPermission("Subscription Plans", "isUpdate") || Constant.checkPermission("Subscription Plans", "isDelete"))
                                    DataCell(
                                      Container(
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                controller.getArgument(subscription);
                                                showDialog(context: context, builder: (context) => AddSubscriptionDialog(isEditing: true));
                                              },
                                              child: SvgPicture.asset(
                                                "assets/icons/ic_edit.svg",
                                                colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
                                                height: 16,
                                                width: 16,
                                              ),
                                            ),
                                            spaceW(width: 20),
                                            InkWell(
                                              onTap: () async {
                                                if (Constant.isDemo) {
                                                  DialogBox.demoDialogBox();
                                                } else {
                                                  bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                  if (confirmDelete) {
                                                    await controller.removeSubscriptionPlan(subscription);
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
                                        ),
                                      ),
                                    ),
                                ]),
                              )
                              .toList(),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Pill-style "N subscribers" chip used in the Subscribers column.
  Widget _subscribersChip(int count, DarkThemeProvider themeChange) {
    final isDark = themeChange.isDarkTheme();
    final tone = count > 0 ? const Color(0xff0479C7) : AppThemeData.lynch400;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_alt_rounded, size: 14, color: tone),
          spaceW(width: 6),
          TextCustom(
            title: "$count",
            fontSize: 12,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }
}

class AddSubscriptionDialog extends StatelessWidget {
  final bool isEditing;

  const AddSubscriptionDialog({super.key, this.isEditing = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: SubscriptionPlansController(),
        builder: (controller) {
          return CustomDialog(
            controller: controller,
            title: controller.title.value,
            widgetList: [
              Visibility(
                visible: controller.isEditing.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "✍ Edit your Subscription Plan here".tr,
                      style: TextStyle(
                        fontFamily: FontFamily.bold,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.primaryBlack,
                      ),
                    ),
                  ],
                ).paddingOnly(bottom: 16),
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: themeChange.isDarkTheme() ? AppThemeData.danger600 : AppThemeData.danger50, borderRadius: BorderRadius.circular(10)),
                child: TextCustom(
                  title: "If -1 is added, the Products, Orders and Expiry Days will be set to unlimited.".tr,
                  fontSize: 16,
                  color: AppThemeData.danger300,
                ),
              ),
              spaceH(height: 16),
              controller.isEditing.value == true
                  ? InkWell(
                      onTap: () async {
                        if (Constant.isDemo) {
                          DialogBox.demoDialogBox();
                        } else {
                          ImagePicker picker = ImagePicker();
                          final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                          if (img != null) {
                            final allowedExtensions = ['jpg', 'jpeg', 'png'];
                            String fileExtension = img.name.split('.').last.toLowerCase();

                            if (!allowedExtensions.contains(fileExtension)) {
                              ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                              return;
                            }
                            File imageFile = File(img.path);
                            controller.imageController.value.text = img.name;
                            controller.imageFile.value = imageFile;
                            controller.mimeType.value = "${img.mimeType}";
                          }
                        }
                      },
                      child: DottedBorder(
                        options: RoundedRectDottedBorderOptions(
                          dashPattern: const [6, 6, 6, 6],
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                          radius: const Radius.circular(12),
                        ),
                        child: Container(
                            height: 124.h,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: NetworkImageWidget(
                                imageUrl: controller.imageFile.value.path.isEmpty ? controller.imageURL.value : controller.imageFile.value.path,
                                height: 124.h,
                                fit: BoxFit.contain,
                              ),
                            )),
                      ),
                    )
                  : InkWell(
                      onTap: () async {
                        if (Constant.isDemo) {
                          DialogBox.demoDialogBox();
                        } else {
                          ImagePicker picker = ImagePicker();
                          final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                          if (img != null) {
                            final allowedExtensions = ['jpg', 'jpeg', 'png'];
                            String fileExtension = img.name.split('.').last.toLowerCase();

                            if (!allowedExtensions.contains(fileExtension)) {
                              ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                              return;
                            }
                            File imageFile = File(img.path);
                            controller.imageController.value.text = img.name;
                            controller.imageFile.value = imageFile;
                            controller.mimeType.value = "${img.mimeType}";
                          }
                        }
                      },
                      child: DottedBorder(
                        options: RoundedRectDottedBorderOptions(
                          dashPattern: const [6, 6, 6, 6],
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                          radius: const Radius.circular(12),
                        ),
                        child: Container(
                            height: 124.h,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                            child: controller.imageFile.value.path.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: controller.imageFile.value.path,
                                      height: 124.h,
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : Padding(
                                    padding: paddingEdgeInsets(),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                            "assets/icons/ic_upload.svg",
                                            colorFilter: ColorFilter.mode(AppThemeData.lynch500, BlendMode.srcIn),
                                          ),
                                          spaceH(height: 16),
                                          TextCustom(
                                            title: "Upload the Image".tr,
                                            maxLine: 2,
                                            color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                            fontFamily: FontFamily.regular,
                                          ),
                                          TextCustom(
                                            title: "image must be a .jpg, .jpeg".tr,
                                            maxLine: 1,
                                            fontSize: 12,
                                            color: AppThemeData.secondary300,
                                            fontFamily: FontFamily.light,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )),
                      ),
                    ),
              spaceH(height: 16),
              CustomTextFormField(hintText: "Enter Title".tr, title: "Title".tr, controller: controller.titleController.value),
              spaceH(height: 16),
              CustomTextFormField(
                hintText: "Enter Description".tr,
                title: "Description".tr,
                controller: controller.descriptionController.value,
                maxLine: 2,
              ),
              spaceH(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Type".tr,
                          fontSize: 14,
                        ),
                        spaceH(height: 10),
                        RadioGroup<String>(
                          groupValue: controller.subscriptionType.value,
                          onChanged: (value) {
                            controller.subscriptionType.value = value!;
                          },
                          child: Row(
                            children: [
                              Radio<String>(
                                value: "free",
                                activeColor: AppThemeData.primary500,
                              ),
                              TextCustom(
                                title: "Free".tr,
                                fontSize: 16,
                                color: AppThemeData.textGrey,
                              ),
                              spaceW(width: 12),
                              Radio<String>(
                                value: "paid",
                                activeColor: AppThemeData.primary500,
                              ),
                              TextCustom(
                                title: "Paid".tr,
                                fontSize: 16,
                                color: AppThemeData.textGrey,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.subscriptionType.value == "paid") spaceW(width: 16),
                  if (controller.subscriptionType.value == "paid")
                    Expanded(
                      child: CustomTextFormField(
                        title: "Price".tr,
                        hintText: "e.g. 200, 500".tr,
                        controller: controller.priceController.value,
                        textInputType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                ],
              ),
              spaceH(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      hintText: "ex. 30 or -1".tr,
                      title: "Total Products".tr,
                      controller: controller.totalProductController.value,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^-?$|^-1$|^[1-9]\d*$')),
                      ],
                    ),
                  ),
                  spaceW(width: 16),
                  Expanded(
                    child: CustomTextFormField(
                      hintText: "ex. 50 or -1".tr,
                      title: "Total Orders".tr,
                      controller: controller.totalOrdersController.value,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^-?$|^-1$|^[1-9]\d*$')),
                      ],
                    ),
                  ),
                ],
              ),
              spaceH(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      hintText: "ex. 60 or -1".tr,
                      title: "Expire Days".tr,
                      controller: controller.expireDaysController.value,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^-?$|^-1$|^[1-9]\d*$')),
                      ],
                    ),
                  ),
                  spaceW(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Self Delivery".tr,
                          fontSize: 14,
                        ),
                        Transform.scale(
                          scale: 0.8,
                          child: CupertinoSwitch(
                            activeTrackColor: AppThemeData.primary500,
                            value: controller.isSelfDelivery.value,
                            onChanged: (value) {
                              if (Constant.isSelfDelivery == false && value == true) {
                                ShowToastDialog.errorToast("Self Delivery Main Setting is disabled, so you can't enable it.".tr);
                                return;
                              }
                              controller.isSelfDelivery.value = value;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              spaceH(height: 16),
              Row(
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Admin Commission Deduction".tr,
                        fontSize: 14,
                      ),
                      Transform.scale(
                        scale: 0.8,
                        child: CupertinoSwitch(
                          activeTrackColor: AppThemeData.primary500,
                          value: controller.isAdminCommissionDeduct.value,
                          onChanged: (value) {
                            if (Constant.adminCommission!.vendor!.active! == false && value == true) {
                              return ShowToastDialog.errorToast("Please First Enable it from Admin Commission Setting.".tr);
                            }
                            controller.isAdminCommissionDeduct.value = value;
                          },
                        ),
                      ),
                    ],
                  )),
                ],
              ),
              spaceH(),
            ],
            bottomWidgetList: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtonWidget(
                    title: "Close".tr,
                    buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                    onPress: () {
                      controller.setDefaultData();
                      Navigator.pop(context);
                    },
                  ),
                  spaceW(),
                  CustomButtonWidget(
                    title: "Save".tr,
                    onPress: () {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        if (controller.titleController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Subscription Title is Required.".tr);
                        }
                        if (controller.descriptionController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Subscription Description is Required.".tr);
                        }
                        if (controller.totalProductController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Total Products is Required.".tr);
                        }
                        if (controller.totalOrdersController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Total Orders is Required.".tr);
                        }
                        if (controller.expireDaysController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Expire Days is Required.".tr);
                        }
                        if (controller.subscriptionType.value == "paid" && controller.priceController.value.text.isEmpty) {
                          return ShowToastDialog.errorToast("Price is Required.".tr);
                        }
                        controller.isEditing.value == true ? controller.updateSubscriptionPlan() : controller.addSubscriptionPlan();
                      }
                    },
                  ),
                ],
              ),
            ],
          );
        });
  }
}
