// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/controllers/delivery_boy_details_controller.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/text_widget.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_them_data.dart';
import '../../../../utils/dark_theme_provider.dart';

/// Delivery Boy — Wallet Transactions section.
///
/// Lives inside `DeliveryBoyDetailsView`'s IndexedStack at index 1.
/// Reads paginated transactions from the shared controller.
class DeliveryBoyWalletScreen extends GetView<DeliveryBoyDetailsController> {
  const DeliveryBoyWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        return controller.walletTransactionList.isEmpty
            ? EmptyStateView(
                icon: Icons.account_balance_wallet_rounded,
                title: "No Wallet Transactions".tr,
                subtitle:
                    "This driver's wallet hasn't been credited or debited yet. Top-ups, payouts and admin adjustments will all show up here once they happen.".tr,
                tone: const Color(0xff0CB9C1),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextCustom(
                            title: "${controller.walletTransactionList.length} ${'transactions'.tr}",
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
                                  columnTitle: "note".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.15,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "amount".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Payment Type".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "created Date".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.14,
                                ),
                              ],
                              rows: controller.currentPageWalletTransactions
                                  .map(
                                    (transaction) => DataRow(
                                      cells: [
                                        DataCell(TextCustom(title: transaction.note.toString())),
                                        DataCell(
                                          TextCustom(
                                            title: Constant.amountShow(amount: transaction.amount.toString()),
                                            color: transaction.isCredit == true
                                                ? AppThemeData.success300
                                                : AppThemeData.danger300,
                                          ),
                                        ),
                                        DataCell(TextCustom(title: transaction.paymentType.toString())),
                                        DataCell(
                                          TextCustom(
                                            title: transaction.createdDate == null
                                                ? "—"
                                                : Constant.timestampToDateTime(transaction.createdDate!),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: controller.walletTotalPage.value > 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WebPagination(
                            currentPage: controller.walletCurrentPage.value,
                            totalPage: controller.walletTotalPage.value,
                            displayItemCount: controller.pageWalletValue("5"),
                            onPageChanged: (page) {
                              controller.walletCurrentPage.value = page;
                              controller.setWalletPagination(controller.walletTotalItemPerPage.value);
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

  Widget _rowsPerPageDropdown(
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
          value: controller.walletTotalItemPerPage.value,
          onChanged: (String? newValue) {
            if (newValue == null) return;
            controller.walletCurrentPage.value = 1;
            controller.setWalletPagination(newValue);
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
