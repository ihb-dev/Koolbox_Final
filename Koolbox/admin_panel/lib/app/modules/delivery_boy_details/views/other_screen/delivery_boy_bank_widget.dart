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

/// Delivery Boy — Bank Accounts section.
///
/// Embedded in `DeliveryBoyDetailsView`'s IndexedStack at index 2. Reads
/// paginated bank accounts from the shared `DeliveryBoyDetailsController`.
class DeliveryBoyBankWidget extends GetView<DeliveryBoyDetailsController> {
  const DeliveryBoyBankWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        return controller.bankDetailsList.isEmpty
            ? EmptyStateView(
                icon: Icons.account_balance_rounded,
                title: "No Bank Accounts".tr,
                subtitle:
                    "This driver hasn't saved a bank account yet. Once they add one from the driver app it will appear here so payouts can be processed.".tr,
                tone: const Color(0xff14B8A6),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar: count + rows-per-page selector.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextCustom(
                            title: "${controller.bankDetailsList.length} ${'accounts'.tr}",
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
                                  columnTitle: "Holder Name".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 160 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Bank Name".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 160 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Account Number".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 180 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "IFSC".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.08,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Swift Code".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.08,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Branch".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.12,
                                ),
                              ],
                              rows: controller.currentPageBankDetails.map((bank) {
                                final String holder =
                                    (bank.holderName ?? "").isEmpty ? "—" : bank.holderName!;
                                final String bankName =
                                    (bank.bankName ?? "").isEmpty ? "—" : bank.bankName!;
                                final String acc =
                                    (bank.accountNumber ?? "").isEmpty ? "—" : _maskAccount(bank.accountNumber!);
                                final String ifsc =
                                    (bank.ifscCode ?? "").isEmpty ? "—" : bank.ifscCode!;
                                final String swift =
                                    (bank.swiftCode ?? "").isEmpty ? "—" : bank.swiftCode!;
                                final String branch = [
                                  if ((bank.branchCity ?? "").isNotEmpty) bank.branchCity,
                                  if ((bank.branchCountry ?? "").isNotEmpty) bank.branchCountry,
                                ].where((e) => (e ?? "").isNotEmpty).join(', ');
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      TextCustom(
                                        title: holder,
                                        fontSize: 14,
                                        fontFamily: FontFamily.medium,
                                        maxLine: 1,
                                      ),
                                    ),
                                    DataCell(
                                      TextCustom(
                                        title: bankName,
                                        fontSize: 14,
                                        fontFamily: FontFamily.regular,
                                        maxLine: 1,
                                      ),
                                    ),
                                    DataCell(
                                      TextCustom(
                                        title: acc,
                                        fontSize: 14,
                                        fontFamily: FontFamily.medium,
                                      ),
                                    ),
                                    DataCell(TextCustom(title: ifsc, fontSize: 14, fontFamily: FontFamily.regular)),
                                    DataCell(TextCustom(title: swift, fontSize: 14, fontFamily: FontFamily.regular)),
                                    DataCell(
                                      TextCustom(
                                        title: branch.isEmpty ? "—" : branch,
                                        fontSize: 13,
                                        fontFamily: FontFamily.regular,
                                        maxLine: 1,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: controller.bankTotalPage.value > 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WebPagination(
                            currentPage: controller.bankCurrentPage.value,
                            totalPage: controller.bankTotalPage.value,
                            displayItemCount: controller.pageBankValue("5"),
                            onPageChanged: (page) {
                              controller.bankCurrentPage.value = page;
                              controller.setBankPagination(controller.bankTotalItemPerPage.value);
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
          value: controller.bankTotalItemPerPage.value,
          onChanged: (String? newValue) {
            if (newValue == null) return;
            controller.bankCurrentPage.value = 1;
            controller.setBankPagination(newValue);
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
