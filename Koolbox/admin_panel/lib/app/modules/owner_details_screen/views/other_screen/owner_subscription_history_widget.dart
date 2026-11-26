// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/owner_details_screen/controllers/owner_detail_controller.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/text_widget.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_them_data.dart';
import '../../../../utils/dark_theme_provider.dart';

/// Owner — Subscription History section.
///
/// Embedded in `OwnerDetailsView`'s IndexedStack at index 2. Reads
/// paginated history from the shared `OwnerDetailController` instance.
class OwnerSubscriptionHistoryWidget extends GetView<OwnerDetailController> {
  const OwnerSubscriptionHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<OwnerDetailController>(
      init: OwnerDetailController(),
      builder: (controller) {
        return controller.subscriptionHistoryList.isEmpty
            ? EmptyStateView(
                icon: Icons.workspace_premium_rounded,
                title: "No Subscription History Yet".tr,
                subtitle:
                    "This owner hasn't purchased any subscription plans yet. Once they upgrade their account, every plan they buy will appear here with its dates, payment method and current status.".tr,
                tone: const Color(0xffE65A1A),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar: result count + rows-per-page selector.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextCustom(
                            title: "${controller.subscriptionHistoryList.length} ${'subscriptions'.tr}",
                            fontSize: 12,
                            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                          ),
                        ),
                        _rowsPerPageDropdown(context, themeChange, controller),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: Constant.tableWidth(context),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: DataTable(
                              horizontalMargin: 20,
                              columnSpacing: 30,
                              dataRowMaxHeight: 70,
                              headingRowHeight: 60,
                              border: TableBorder.all(
                                color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              headingRowColor: WidgetStateColor.resolveWith(
                                (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                              ),
                              columns: [
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Plan".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 180 : MediaQuery.of(context).size.width * 0.14,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Type".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.07,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Price".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Payment Type".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 140 : MediaQuery.of(context).size.width * 0.08,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Purchased On".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 170 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Expires".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 170 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Status".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06,
                                ),
                              ],
                              rows: controller.currentPageSubscriptionHistory.map((sub) => _buildRow(context, isDark, sub)).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Pagination footer
                  Visibility(
                    visible: controller.subscriptionTotalPage.value > 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WebPagination(
                            currentPage: controller.subscriptionCurrentPage.value,
                            totalPage: controller.subscriptionTotalPage.value,
                            displayItemCount: controller.pageSubscriptionValue("5"),
                            onPageChanged: (page) {
                              controller.subscriptionCurrentPage.value = page;
                              controller.setSubscriptionPagination(controller.subscriptionTotalItemPerPage.value);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
      },
    );
  }

  DataRow _buildRow(BuildContext context, bool isDark, sub) {
    final plan = sub.subscriptionPlan;
    final String title = (plan?.title?.toString().isNotEmpty ?? false) ? plan!.title.toString() : "—";
    final String type = (plan?.type?.toString().isNotEmpty ?? false) ? plan!.type.toString() : "—";
    final String price = (plan?.price?.toString().isNotEmpty ?? false) ? Constant.amountShow(amount: plan!.price.toString()) : "—";
    final String payment = (sub.paymentType?.toString().isNotEmpty ?? false) ? sub.paymentType.toString() : "—";
    final String purchasedOn = sub.createdAt == null ? "—" : DateFormat('dd MMM yyyy, hh:mm a').format(sub.createdAt!.toDate());
    final String expires = sub.expireDate == null ? "Unlimited".tr : DateFormat('dd MMM yyyy').format(sub.expireDate!.toDate());

    final bool isExpired = sub.expireDate != null && sub.expireDate!.toDate().isBefore(DateTime.now());

    return DataRow(
      cells: [
        DataCell(
          TextCustom(
            title: title,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            maxLine: 1,
          ),
        ),
        DataCell(TextCustom(title: type, fontSize: 14, fontFamily: FontFamily.regular)),
        DataCell(
          TextCustom(
            title: price,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            color: AppThemeData.primary500,
          ),
        ),
        DataCell(TextCustom(title: payment, fontSize: 14, fontFamily: FontFamily.regular)),
        DataCell(TextCustom(title: purchasedOn, fontSize: 13, fontFamily: FontFamily.regular)),
        DataCell(TextCustom(title: expires, fontSize: 13, fontFamily: FontFamily.regular)),
        DataCell(_statusChip(isExpired: isExpired, isDark: isDark)),
      ],
    );
  }

  Widget _statusChip({required bool isExpired, required bool isDark}) {
    final tone = isExpired ? AppThemeData.danger300 : AppThemeData.success300;
    final bg = isExpired ? (isDark ? AppThemeData.danger600 : AppThemeData.danger50) : (isDark ? AppThemeData.success600 : AppThemeData.success50);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextCustom(
        title: isExpired ? "Expired".tr : "Active".tr,
        fontSize: 12,
        fontFamily: FontFamily.medium,
        color: tone,
      ),
    );
  }

  Widget _rowsPerPageDropdown(
    BuildContext context,
    DarkThemeProvider themeChange,
    OwnerDetailController controller,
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
          value: controller.subscriptionTotalItemPerPage.value,
          onChanged: (String? newValue) {
            if (newValue == null) return;
            controller.subscriptionCurrentPage.value = 1;
            controller.setSubscriptionPagination(newValue);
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
}
