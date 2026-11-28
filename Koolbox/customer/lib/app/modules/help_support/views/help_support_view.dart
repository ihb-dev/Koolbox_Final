// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/help_support_model.dart';
import 'package:customer/app/modules/add_chat_with_us/views/add_chat_with_us_view.dart';
import 'package:customer/app/modules/chat_screen_support/views/chat_screen_support_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/dashed_line.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/help_support_controller.dart';

class HelpSupportView extends GetView<HelpSupportController> {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<HelpSupportController>(
        autoRemove: false,
        init: HelpSupportController(),
        builder: (controller) {
          return Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.2, 0.4],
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
              appBar: UiInterface.customAppBar(context, themeChange, "",
                  backgroundColor: Colors.transparent),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Help & Support".tr,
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
                            "We're here to help you with any issues or questions you may have."
                                .tr,
                        fontSize: 16,
                        maxLine: 2,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey400
                            : AppThemeData.grey600,
                        fontFamily: FontFamily.regular,
                        textAlign: TextAlign.start,
                      ),
                      spaceH(height: 22),
                      Obx(() {
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.activeChats.length,
                          itemBuilder: (context, index) {
                            final chat = controller.activeChats[index];
                            return GestureDetector(
                              onTap: () {
                                Get.to(() => ChatScreenSupportView(),
                                    arguments: {"HelpSupportModel": chat});
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 0, vertical: 2),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey900
                                      : AppThemeData.grey100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppThemeData.orange300
                                            .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.support_agent,
                                        color:
                                            AppThemeData.accessibleBrandAccent(
                                                isDarkTheme:
                                                    themeChange.isDarkTheme()),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              TextCustom(
                                                title: "Order ID: ".tr,
                                                fontSize: 12,
                                                textAlign: TextAlign.start,
                                              ),
                                              Expanded(
                                                child: TextCustom(
                                                  title:
                                                      chat.orderId.toString(),
                                                  fontSize: 10,
                                                  maxLine: 1,
                                                  textAlign: TextAlign.start,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: TextCustom(
                                                  title: chat.issue.toString(),
                                                  fontSize: 14,
                                                  fontFamily: FontFamily.bold,
                                                  maxLine: 3,
                                                  textAlign: TextAlign.start,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: Constant()
                                                      .getStatusContainerColor(
                                                          chat.status,
                                                          themeChange
                                                              .isDarkTheme()),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: TextCustom(
                                                  title: Constant()
                                                      .getStatusText(
                                                          chat.status),
                                                  fontSize: 12,
                                                  color: Constant()
                                                      .getStatusColor(
                                                          chat.status,
                                                          isDark: themeChange
                                                              .isDarkTheme()),
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }),
                      spaceH(height: 14),
                      Container(
                        decoration: BoxDecoration(
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey900
                              : AppThemeData.grey100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.helpSupportReason.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            thickness: 1,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey700
                                : AppThemeData.grey300,
                          ),
                          itemBuilder: (context, index) {
                            return Obx(() {
                              final bool isExpanded =
                                  controller.expandedIndexes.contains(index);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.only(
                                      left: 16,
                                      right: 8,
                                    ),
                                    title: TextCustom(
                                      title: controller
                                          .helpSupportReason[index].title
                                          .toString(),
                                      fontSize: 16,
                                      fontFamily: FontFamily.regular,
                                      maxLine: 3,
                                      textAlign: TextAlign.start,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey50
                                          : AppThemeData.grey1000,
                                    ),
                                    trailing: Icon(
                                      isExpanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                    ),
                                    onTap: () {
                                      controller.toggleExpand(index);
                                    },
                                  ),
                                  if (isExpanded)
                                    Container(
                                      margin: const EdgeInsets.fromLTRB(
                                          16, 0, 16, 16),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey800
                                            : AppThemeData.primaryWhite,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                            title: controller
                                                .helpSupportReason[index]
                                                .description
                                                .toString(),
                                            fontSize: 14,
                                            maxLine: 3,
                                            textAlign: TextAlign.start,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                          ),
                                          RoundShapeButton(
                                              title: "CHAT WITH US".tr,
                                              buttonColor: AppThemeData
                                                  .accessibleBrandAccent(
                                                      isDarkTheme: themeChange
                                                          .isDarkTheme()),
                                              buttonTextColor:
                                                  AppThemeData.primaryWhite,
                                              size: const Size(154, 42),
                                              textSize: 14,
                                              borderRadius: 8,
                                              onTap: () async {
                                                final selectedReason =
                                                    controller
                                                            .helpSupportReason[
                                                        index];
                                                final selectedTitle =
                                                    selectedReason.title ?? "";
                                                if (controller.isChatAlreadyOpen
                                                        .value &&
                                                    controller.activeChats
                                                        .isNotEmpty) {
                                                  Get.to(
                                                      () =>
                                                          ChatScreenSupportView(),
                                                      arguments: {
                                                        "HelpSupportModel":
                                                            controller
                                                                .activeChats
                                                                .first,
                                                      });
                                                  return;
                                                }
                                                if (selectedReason
                                                        .allowImageUpload ==
                                                    true) {
                                                  Get.to(
                                                      () => AddChatWithUsView(),
                                                      arguments: {
                                                        "orderId": controller
                                                            .orderId.value,
                                                        "issueTitle":
                                                            selectedTitle
                                                      });
                                                } else {
                                                  ShowToastDialog.showLoader(
                                                      "Please Wait..".tr);
                                                  HelpSupportModel
                                                      chatWithUsModel =
                                                      HelpSupportModel();
                                                  chatWithUsModel.id =
                                                      Constant.getUuid();
                                                  chatWithUsModel.issue =
                                                      selectedTitle;
                                                  chatWithUsModel.orderId =
                                                      controller.orderId.value;
                                                  chatWithUsModel.userId =
                                                      FireStoreUtils
                                                          .getCurrentUid();
                                                  chatWithUsModel.status =
                                                      Constant.ticketPending;
                                                  chatWithUsModel.openAt =
                                                      Timestamp.now();
                                                  chatWithUsModel.type =
                                                      Constant.user;
                                                  try {
                                                    await FireStoreUtils
                                                        .addHelpSupport(
                                                            chatWithUsModel);
                                                    ShowToastDialog
                                                        .closeLoader();
                                                    controller
                                                        .fetchActiveHelpSupportChats(
                                                            Constant.user);
                                                  } catch (error) {
                                                    ShowToastDialog
                                                        .closeLoader();
                                                    ShowToastDialog.showToast(
                                                        "Something Went Wrong!"
                                                            .tr);
                                                  }
                                                  Get.to(
                                                      () =>
                                                          ChatScreenSupportView(),
                                                      arguments: {
                                                        "HelpSupportModel":
                                                            chatWithUsModel,
                                                      });
                                                }
                                              }).paddingOnly(bottom: 10, top: 6),
                                        ],
                                      ),
                                    ),
                                ],
                              );
                            });
                          },
                        ),
                      ),
                      spaceH(height: 14),
                      Obx(
                        () {
                          if (controller.pastChats.isEmpty) {
                            log("PastChat Empty...");
                            return SizedBox();
                          }
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextCustom(
                                title: "PAST CONVERSATIONS".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.bold,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 12),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: controller.pastChats.length,
                                itemBuilder: (context, index) {
                                  final chat = controller.pastChats[index];
                                  return GestureDetector(
                                    onTap: () {
                                      Get.to(() => ChatScreenSupportView(),
                                          arguments: {
                                            "HelpSupportModel": chat
                                          });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey900
                                            : AppThemeData.grey100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextCustom(
                                                  textAlign: TextAlign.start,
                                                  title: chat.issue.toString(),
                                                  fontSize: 14,
                                                  fontFamily: FontFamily.bold,
                                                  maxLine: 3,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                              ),
                                              Icon(
                                                Icons.keyboard_arrow_right,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey600,
                                                size: 22,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          DashedLine(
                                            width: 320,
                                            dashWidth: 6,
                                            dashSpacing: 4,
                                            thickness: 1,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey700
                                                : AppThemeData.grey300,
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              TextCustom(
                                                title: "Order ID: ".tr,
                                                fontSize: 12,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey200
                                                    : AppThemeData.grey800,
                                              ),
                                              TextCustom(
                                                title: controller.orderId.value,
                                                fontSize: 10,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey600,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          DashedLine(
                                            width: 320,
                                            dashWidth: 6,
                                            dashSpacing: 4,
                                            thickness: 1.5,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey700
                                                : AppThemeData.grey300,
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              TextCustom(
                                                title: "Opened At: ".tr,
                                                fontSize: 12,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey200
                                                    : AppThemeData.grey800,
                                              ),
                                              TextCustom(
                                                title:
                                                    "${Constant.timestampToDate(chat.openAt!)} at ${Constant.timestampToTime12Hour(chat.openAt!)}",
                                                fontSize: 10,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey600,
                                              ),
                                            ],
                                          ),
                                          if (chat.closeAt != null) ...[
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                TextCustom(
                                                  title: "Closed At: ".tr,
                                                  fontSize: 12,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey200
                                                      : AppThemeData.grey800,
                                                ),
                                                TextCustom(
                                                  title:
                                                      "${Constant.timestampToDate(chat.closeAt!)} at ${Constant.timestampToTime12Hour(chat.closeAt!)}",
                                                  fontSize: 10,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey400
                                                      : AppThemeData.grey600,
                                                ),
                                              ],
                                            )
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }
}
