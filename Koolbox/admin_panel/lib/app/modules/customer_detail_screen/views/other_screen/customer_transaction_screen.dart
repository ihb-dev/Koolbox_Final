import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/customer_detail_screen/controllers/customer_detail_screen_controller.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/container_custom.dart';
import '../../../../../widget/global_widgets.dart';
import '../../../../../widget/text_widget.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/dark_theme_provider.dart';

class CustomerTransactionScreen extends StatelessWidget {
  const CustomerTransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: CustomerDetailScreenController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: WidgetStateColor.transparent,
            body: SingleChildScrollView(
              child: ContainerCustom(
                color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => controller.currentPageWalletTransactions.isEmpty
                                ? EmptyStateView(
                                    icon: Icons.account_balance_wallet_rounded,
                                    title: "No Wallet Transactions".tr,
                                    subtitle:
                                        "This customer's wallet hasn't been credited or debited yet. Top-ups, refunds and admin adjustments will all show up here once they happen.".tr,
                                    tone: const Color(0xff0CB9C1),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: Constant.tableWidth(context),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: DataTable(
                                            horizontalMargin: 20,
                                            columnSpacing: 30,
                                            dataRowMaxHeight: 70,
                                            headingRowHeight: 65,
                                            border: TableBorder.all(
                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                            columns: [
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Note".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.03),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Amount".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.05),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Payment Type".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.05),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Created Date".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.05),
                                            ],
                                            rows: controller.currentPageWalletTransactions
                                                .map(
                                                  (transaction) => DataRow(
                                                    cells: [
                                                      DataCell(Container(
                                                        width: 250,
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                        child: TextCustom(
                                                          title: transaction.note.toString(),
                                                          maxLine: 2,
                                                        ),
                                                      )),
                                                      DataCell(TextCustom(
                                                        title: Constant.amountShow(amount: transaction.amount.toString()),
                                                        color: transaction.isCredit == true ? AppThemeData.success300 : AppThemeData.danger300,
                                                      )),
                                                      DataCell(TextCustom(
                                                        title: transaction.paymentType.toString(),
                                                      )),
                                                      DataCell(TextCustom(
                                                        title: Constant.timestampToDateTime(transaction.createdDate!),
                                                      ))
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
                          spaceH(),
                          ResponsiveWidget.isMobile(context)
                              ? Visibility(
                                  visible: controller.walletTotalPage.value > 1,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        WebPagination(
                                          currentPage: controller.walletCurrentPage.value,
                                          totalPage: controller.walletTotalPage.value,
                                          displayItemCount: controller.pageWalletValue("5"),
                                          onPageChanged: (page) {
                                            controller.walletCurrentPage.value = page;
                                            controller.setWalletPagination(controller.walletTotalItemPerPage.value);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Visibility(
                                  visible: controller.walletTotalPage.value > 1,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: WebPagination(
                                            currentPage: controller.walletCurrentPage.value,
                                            totalPage: controller.walletTotalPage.value,
                                            displayItemCount: controller.pageWalletValue("5"),
                                            onPageChanged: (page) {
                                              controller.walletCurrentPage.value = page;
                                              controller.setWalletPagination(controller.walletTotalItemPerPage.value);
                                            }),
                                      )
                                    ],
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}
