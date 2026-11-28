// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/wallet_transaction_model.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant_widgets/login_dialog.dart';
import 'package:customer/constant_widgets/no_data_view.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/extension/date_time_extension.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/my_wallet_controller.dart';
import 'widgets/add_money_dialog_view.dart';

class MyWalletView extends StatelessWidget {
  const MyWalletView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<MyWalletController>(
        init: MyWalletController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.1, 0.3],
                    colors: themeChange.isDarkTheme()
                        ? [
                            AppThemeData.darkBackground,
                            AppThemeData.darkSurface
                          ]
                        : [
                            AppThemeData.lightBackground,
                            AppThemeData.lightSurface
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: false,
                forceMaterialTransparency: true,
                title: Row(
                  children: [
                    Image.asset(
                      "assets/images/koolbox_symbol.png",
                      width: 32,
                      height: 32,
                    ),
                    spaceW(width: 4),
                    TextCustom(
                      title: Constant.displayName.tr,
                      fontSize: 20,
                      color: AppThemeData.accessibleBrandAccent(isDarkTheme: themeChange.isDarkTheme()),
                      fontFamily: FontFamily.bold,
                    ),
                  ],
                ),
              ),
              body: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTopWidget(
                        context,
                        "My Wallet".tr,
                        "Manage your personal information and settings here."
                            .tr),
                    spaceH(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(children: [
                        Positioned.fill(
                          child: SvgPicture.asset(
                            "assets/images/wallet_banner.svg",
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              TextCustom(
                                title: "Total Amount".tr,
                                fontSize: 12,
                                fontFamily: FontFamily.light,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey1000
                                    : AppThemeData.grey50,
                              ),
                              spaceH(height: 2),
                              Obx(
                                () => TextCustom(
                                  title: Constant.amountShow(
                                      amount: controller
                                              .userModel.value.walletAmount ??
                                          '0.0'),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.primaryWhite,
                                  fontSize: 28,
                                  fontFamily: FontFamily.medium,
                                ),
                              ),
                              spaceH(height: 26),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  RoundShapeButton(
                                      title: "Add Money".tr,
                                      buttonColor: themeChange.isDarkTheme()
                                          ? AppThemeData.grey50
                                          : AppThemeData.grey1000,
                                      buttonTextColor: themeChange.isDarkTheme()
                                          ? AppThemeData.grey1000
                                          : AppThemeData.grey50,
                                      onTap: () {
                                        if (FireStoreUtils.getCurrentUid() !=
                                            null) {
                                          Get.to(
                                              () => const AddMoneyDialogView());
                                        } else {
                                          showDialog(
                                              context: context,
                                              builder: (context) {
                                                return Dialog(
                                                  child: LoginDialog(),
                                                );
                                              });
                                        }
                                      },
                                      size: Size(150, 50)),
                                  const SizedBox(width: 12),
                                  RoundShapeButton(
                                    title: "Transfer".tr,
                                    buttonColor: themeChange.isDarkTheme()
                                        ? AppThemeData.grey50
                                        : AppThemeData.grey1000,
                                    buttonTextColor: themeChange.isDarkTheme()
                                        ? AppThemeData.grey1000
                                        : AppThemeData.grey50,
                                    onTap: () {
                                      if (FireStoreUtils.getCurrentUid() ==
                                          null) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => Dialog(
                                            child: LoginDialog(),
                                          ),
                                        );
                                        return;
                                      }
                                      _showTransferDialog(context, controller);
                                    },
                                    size: const Size(150, 50),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ]),
                    ),
                    spaceH(height: 32),
                    TextCustom(
                      title: "Transaction History".tr,
                      fontSize: 16,
                      fontFamily: FontFamily.medium,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey50
                          : AppThemeData.grey1000,
                    ),
                    controller.isLoading.value
                        ? Constant.loader()
                        : controller.walletTransactionList.isEmpty
                            ? NoDataView(
                                themeChange: themeChange,
                                title: "No Transaction History".tr)
                            : Expanded(
                                child: SingleChildScrollView(
                                  child: ListView.builder(
                                    itemCount:
                                        controller.walletTransactionList.length,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) {
                                      WalletTransactionModel
                                          walletTransactionModel = controller
                                              .walletTransactionList[index];
                                      return Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            margin: const EdgeInsets.only(
                                                right: 16),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: (walletTransactionModel
                                                            .isCredit ??
                                                        false)
                                                    ? themeChange.isDarkTheme()
                                                        ? AppThemeData
                                                            .success600
                                                        : AppThemeData.success50
                                                    : themeChange.isDarkTheme()
                                                        ? AppThemeData.danger600
                                                        : AppThemeData
                                                            .danger50),
                                            child: Center(
                                                child: (walletTransactionModel
                                                            .isCredit ??
                                                        false)
                                                    ? SvgPicture.asset(
                                                        "assets/icons/ic_arrow_down.svg",
                                                        color: AppThemeData
                                                            .success300,
                                                      )
                                                    : SvgPicture.asset(
                                                        "assets/icons/ic_arrow_up.svg",
                                                        color: AppThemeData
                                                            .danger300,
                                                      )),
                                          ),
                                          Expanded(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 16),
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                    width: 1,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey800
                                                        : AppThemeData.grey100,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        TextCustom(
                                                          title:
                                                              walletTransactionModel
                                                                      .note ??
                                                                  '',
                                                          fontFamily:
                                                              FontFamily.medium,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey100
                                                              : AppThemeData
                                                                  .grey900,
                                                          fontSize: 16,
                                                        ),
                                                        const SizedBox(
                                                            height: 2),
                                                        Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            TextCustom(
                                                              title: (walletTransactionModel
                                                                          .createdDate ??
                                                                      Timestamp
                                                                          .now())
                                                                  .toDate()
                                                                  .dateMonthYear(),
                                                              fontFamily:
                                                                  FontFamily
                                                                      .regular,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
                                                                  : AppThemeData
                                                                      .grey500,
                                                              fontSize: 14,
                                                            ),
                                                            const SizedBox(
                                                                width: 8),
                                                            Container(
                                                              height: 16,
                                                              decoration:
                                                                  ShapeDecoration(
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  side:
                                                                      BorderSide(
                                                                    width: 1,
                                                                    strokeAlign:
                                                                        BorderSide
                                                                            .strokeAlignCenter,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey800
                                                                        : AppThemeData
                                                                            .grey100,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                width: 6),
                                                            TextCustom(
                                                              title: (walletTransactionModel
                                                                          .createdDate ??
                                                                      Timestamp
                                                                          .now())
                                                                  .toDate()
                                                                  .time(),
                                                              fontFamily:
                                                                  FontFamily
                                                                      .regular,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
                                                                  : AppThemeData
                                                                      .grey500,
                                                              fontSize: 14,
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  spaceW(width: 12),
                                                  TextCustom(
                                                    title: Constant.amountShow(
                                                        amount:
                                                            walletTransactionModel
                                                                    .amount ??
                                                                ''),
                                                    textAlign: TextAlign.right,
                                                    fontFamily:
                                                        FontFamily.medium,
                                                    color:
                                                        (walletTransactionModel
                                                                    .isCredit ??
                                                                false)
                                                            ? AppThemeData
                                                                .success300
                                                            : AppThemeData
                                                                .danger300,
                                                    fontSize: 16,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              )
                  ],
                ),
              ),
            ),
          );
        });
  }

  void _showTransferDialog(
    BuildContext context,
    MyWalletController controller,
  ) {
    Get.dialog(
      AlertDialog(
        title: Text("Send wallet balance".tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller.transferRecipientController,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: "Recipient Koolbox account ID".tr,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.transferAmountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Amount".tr,
                helperText: "Maximum 500 per transfer; 2,000 per day.".tr,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text("Cancel".tr),
          ),
          Obx(
            () => TextButton(
              onPressed: controller.isTransferring.value
                  ? null
                  : () async {
                      if (await controller.transferToCustomer()) Get.back();
                    },
              child: Text("Send".tr),
            ),
          ),
        ],
      ),
    );
  }
}
