// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/reward_transaction_model.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/no_data_view.dart';
import 'package:customer/extension/date_time_extension.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/my_rewards_controller.dart';
import 'widgets/redeem_dialog.dart';

class MyRewardsView extends StatelessWidget {
  const MyRewardsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<MyRewardsController>(
      init: MyRewardsController(),
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              stops: const [0.1, 0.3],
              colors: themeChange.isDarkTheme()
                  ? [AppThemeData.darkBackground, AppThemeData.darkSurface]
                  : [AppThemeData.lightBackground, AppThemeData.lightSurface],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: UiInterface.customAppBar(context, themeChange, "".tr,
                backgroundColor: Colors.transparent),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "My Rewards".tr,
                    fontSize: 28,
                    maxLine: 2,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey100
                        : AppThemeData.grey1000,
                    fontFamily: FontFamily.bold,
                    textAlign: TextAlign.start,
                  ),
                  spaceH(height: 2),
                  TextCustom(
                    title:
                        "Earn reward points on every completed order and convert them into wallet balance for future purchases."
                            .tr,
                    fontSize: 16,
                    maxLine: 2,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey400
                        : AppThemeData.grey600,
                    fontFamily: FontFamily.regular,
                    textAlign: TextAlign.start,
                  ),
                  spaceH(height: 16),
                  _balanceCard(context, controller, themeChange),
                  const SizedBox(height: 16),
                  _summaryRow(context, controller, themeChange),
                  const SizedBox(height: 20),
                  TextCustom(
                    title: "Points History".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.bold,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey50
                        : AppThemeData.grey1000,
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: controller.isLoading.value
                        ? Constant.loader()
                        : controller.transactions.isEmpty
                            ? NoDataView(
                                themeChange: themeChange,
                                title: "No Points History".tr)
                            : ListView.builder(
                                itemCount: controller.transactions.length,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) {
                                  return _historyTile(themeChange,
                                      controller.transactions[index]);
                                },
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

  /// Compact horizontal balance card: points + value on the left,
  /// Convert button on the right.
  Widget _balanceCard(BuildContext context, MyRewardsController controller,
      DarkThemeProvider themeChange) {
    final disabled = !controller.isRewardEnabled;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppThemeData.primary500, AppThemeData.primary300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppThemeData.primaryWhite.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.stars_rounded,
                color: AppThemeData.primaryWhite, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: "Reward Balance".tr,
                  fontSize: 11,
                  fontFamily: FontFamily.regular,
                  color: AppThemeData.grey50,
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextCustom(
                      title: "${controller.currentPoints}",
                      fontSize: 22,
                      fontFamily: FontFamily.bold,
                      color: AppThemeData.primaryWhite,
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: TextCustom(
                        title: "pts",
                        fontSize: 11,
                        fontFamily: FontFamily.medium,
                        color: AppThemeData.grey50,
                      ),
                    ),
                  ],
                ),
                TextCustom(
                  title:
                      "≈ ${Constant.amountShow(amount: controller.equivalentAmount.toStringAsFixed(2))}",
                  fontSize: 11,
                  fontFamily: FontFamily.medium,
                  color: AppThemeData.grey50,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey50
                : AppThemeData.grey1000,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: disabled
                  ? null
                  : () {
                      if (!controller.canRedeem) {
                        final min =
                            controller.rewardSetting.value.minRedemptionInt;
                        ShowToastDialog.showToast(
                            "You need at least $min points to redeem.");
                        return;
                      }
                      showDialog(
                        context: context,
                        builder: (_) => RedeemDialog(controller: controller),
                      );
                    },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: TextCustom(
                  title: disabled ? "Disabled".tr : "Redeem".tr,
                  fontSize: 13,
                  fontFamily: FontFamily.bold,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey1000
                      : AppThemeData.grey50,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(BuildContext context, MyRewardsController controller,
      DarkThemeProvider themeChange) {
    final setting = controller.rewardSetting.value;
    return Row(
      children: [
        Expanded(
          child: _summaryTile(
            themeChange: themeChange,
            label: "Per Order".tr,
            value: "${setting.pointsPerOrderInt} pts",
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryTile(
            themeChange: themeChange,
            label: "Min Redeem".tr,
            value: "${setting.minRedemptionInt} pts",
          ),
        ),
      ],
    );
  }

  Widget _summaryTile({
    required DarkThemeProvider themeChange,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey900
            : AppThemeData.grey50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey800
              : AppThemeData.grey200,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded,
              color: AppThemeData.primary500, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: label,
                  fontSize: 11,
                  fontFamily: FontFamily.regular,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey400
                      : AppThemeData.grey500,
                ),
                TextCustom(
                  title: value,
                  fontSize: 13,
                  fontFamily: FontFamily.bold,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey50
                      : AppThemeData.grey1000,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyTile(
      DarkThemeProvider themeChange, RewardTransactionModel txn) {
    final credit = txn.isCredit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: credit
                  ? (themeChange.isDarkTheme()
                      ? AppThemeData.success600
                      : AppThemeData.success50)
                  : (themeChange.isDarkTheme()
                      ? AppThemeData.danger600
                      : AppThemeData.danger50),
            ),
            child: Center(
              child: SvgPicture.asset(
                credit
                    ? "assets/icons/ic_arrow_down.svg"
                    : "assets/icons/ic_arrow_up.svg",
                color: credit
                    ? (themeChange.isDarkTheme()
                        ? AppThemeData.success200
                        : AppThemeData.success500)
                    : (themeChange.isDarkTheme()
                        ? AppThemeData.danger200
                        : AppThemeData.danger400),
                width: 18,
                height: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  title: txn.note ?? (credit ? "Earned" : "Redeemed"),
                  fontFamily: FontFamily.medium,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey100
                      : AppThemeData.grey900,
                  fontSize: 14,
                ),
                const SizedBox(height: 2),
                TextCustom(
                  title:
                      "${(txn.createdAt ?? Timestamp.now()).toDate().dateMonthYear()} • ${(txn.createdAt ?? Timestamp.now()).toDate().time()}",
                  fontFamily: FontFamily.regular,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey400
                      : AppThemeData.grey500,
                  fontSize: 12,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextCustom(
            title: "${credit ? '+' : '-'}${txn.points ?? 0} pts",
            textAlign: TextAlign.right,
            fontFamily: FontFamily.bold,
            color: credit
                ? (themeChange.isDarkTheme()
                    ? AppThemeData.success200
                    : AppThemeData.success500)
                : (themeChange.isDarkTheme()
                    ? AppThemeData.danger200
                    : AppThemeData.danger400),
            fontSize: 15,
          ),
        ],
      ),
    );
  }
}
