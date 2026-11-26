// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/controllers/delivery_boy_details_controller.dart';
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

/// Delivery Boy — Withdraw Requests section.
///
/// Embedded in `DeliveryBoyDetailsView`'s IndexedStack at index 3. Reads
/// paginated withdraw requests from the shared controller.
class DeliveryBoyWithdrawWidget extends GetView<DeliveryBoyDetailsController> {
  const DeliveryBoyWithdrawWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        return controller.withdrawRequestList.isEmpty
            ? EmptyStateView(
                icon: Icons.payments_rounded,
                title: "No Withdraw Requests".tr,
                subtitle:
                    "This driver hasn't requested any payouts yet. Once they raise a withdraw request from the driver app, every request will appear here with its status, amount and bank details.".tr,
                tone: const Color(0xffE65A1A),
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
                            title: "${controller.withdrawRequestList.length} ${'requests'.tr}",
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
                                  columnTitle: "Amount".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.07,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Status".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.08,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Bank".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 180 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Account".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 160 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Note".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Requested".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 170 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Paid On".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 170 : MediaQuery.of(context).size.width * 0.10,
                                ),
                              ],
                              rows: controller.currentPageWithdrawRequests
                                  .map((req) => _buildRow(context, isDark, req))
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: controller.withdrawTotalPage.value > 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WebPagination(
                            currentPage: controller.withdrawCurrentPage.value,
                            totalPage: controller.withdrawTotalPage.value,
                            displayItemCount: controller.pageWithdrawValue("5"),
                            onPageChanged: (page) {
                              controller.withdrawCurrentPage.value = page;
                              controller.setWithdrawPagination(controller.withdrawTotalItemPerPage.value);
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

  // ---------------------------------------------------------------------
  //  Withdraw row
  // ---------------------------------------------------------------------
  DataRow _buildRow(BuildContext context, bool isDark, dynamic req) {
    final String amount = (req.amount?.toString() ?? "").isEmpty
        ? "—"
        : Constant.amountShow(amount: req.amount.toString());

    final String status = (req.paymentStatus?.toString() ?? "").isEmpty
        ? "Pending"
        : req.paymentStatus.toString();

    final String bankName = (req.bankDetails?.bankName ?? "").toString().isEmpty
        ? "—"
        : req.bankDetails!.bankName!;
    final String holder = (req.bankDetails?.holderName ?? "").toString().isEmpty
        ? "—"
        : req.bankDetails!.holderName!;
    final String acc = (req.bankDetails?.accountNumber ?? "").toString().isEmpty
        ? "—"
        : _maskAccount(req.bankDetails!.accountNumber!);

    final String note = (req.note?.toString() ?? "").isEmpty ? "—" : req.note.toString();

    final String requestedOn = req.createdDate == null
        ? "—"
        : DateFormat('dd MMM yyyy, hh:mm a').format(req.createdDate!.toDate());
    final String paidOn = req.paymentDate == null
        ? "—"
        : DateFormat('dd MMM yyyy, hh:mm a').format(req.paymentDate!.toDate());

    return DataRow(cells: [
      DataCell(
        TextCustom(
          title: amount,
          fontSize: 14,
          fontFamily: FontFamily.bold,
          color: AppThemeData.primary500,
        ),
      ),
      DataCell(_statusChip(status: status, isDark: isDark)),
      DataCell(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextCustom(title: bankName, fontSize: 14, fontFamily: FontFamily.medium, maxLine: 1),
            const SizedBox(height: 2),
            TextCustom(
              title: holder,
              fontSize: 12,
              fontFamily: FontFamily.regular,
              color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
              maxLine: 1,
            ),
          ],
        ),
      ),
      DataCell(
        TextCustom(
          title: acc,
          fontSize: 14,
          fontFamily: FontFamily.medium,
        ),
      ),
      DataCell(
        TextCustom(title: note, fontSize: 13, fontFamily: FontFamily.regular, maxLine: 2),
      ),
      DataCell(TextCustom(title: requestedOn, fontSize: 13, fontFamily: FontFamily.regular)),
      DataCell(TextCustom(title: paidOn, fontSize: 13, fontFamily: FontFamily.regular)),
    ]);
  }

  /// Coloured pill for the four common withdraw states. Falls back to a
  /// neutral lynch tone for any unrecognised status string so we don't
  /// crash if the backend introduces a new value.
  Widget _statusChip({required String status, required bool isDark}) {
    final String s = status.toLowerCase();
    Color tone;
    if (s.contains('paid') || s.contains('approve') || s.contains('complete') || s.contains('success')) {
      tone = AppThemeData.success300;
    } else if (s.contains('reject') || s.contains('cancel') || s.contains('fail')) {
      tone = AppThemeData.danger300;
    } else if (s.contains('pending') || s.contains('process')) {
      tone = const Color(0xffE6A700);
    } else {
      tone = AppThemeData.lynch500;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tone.withOpacity(0.30), width: 1),
      ),
      child: TextCustom(
        title: status,
        fontSize: 12,
        fontFamily: FontFamily.bold,
        color: tone,
      ),
    );
  }

  /// Mask all but the last four digits of the account number so the
  /// admin can identify the account without exposing the full number.
  String _maskAccount(String acc) {
    if (acc.length <= 4) return acc;
    final tail = acc.substring(acc.length - 4);
    return "•••• •••• $tail";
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
          value: controller.withdrawTotalItemPerPage.value,
          onChanged: (String? newValue) {
            if (newValue == null) return;
            controller.withdrawCurrentPage.value = 1;
            controller.setWithdrawPagination(newValue);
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
