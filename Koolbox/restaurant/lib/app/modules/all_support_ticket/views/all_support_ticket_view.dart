import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/chat_screen_support/views/chat_screen_support_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import '../../../../themes/app_fonts.dart';
import '../controllers/all_support_ticket_controller.dart';

class AllSupportTicketView extends GetView<AllSupportTicketController> {
  const AllSupportTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: AllSupportTicketController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.1, 0.3],
                    colors: themeChange.isDarkTheme()
                        ? [const Color(0xff1C1C22), const Color(0xff1C1C22)]
                        : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: UiInterface.customAppBar(
                    backgroundColor: Colors.transparent,
                    context,
                    themeChange,
                    "".tr,
                    actions: []),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextCustom(
                            title: "All Support Tickets".tr,
                            fontSize: 28,
                            fontFamily: FontFamily.bold,
                          ),
                          spaceH(height: 4),
                          TextCustom(
                            title:
                                "View and manage all your support conversations in one place."
                                    .tr,
                            fontSize: 16,
                            maxLine: 2,
                            textAlign: TextAlign.start,
                          ),
                        ],
                      ),
                    ),
                    spaceH(height: 20),
                    Expanded(
                      child: Obx(() {
                        if (controller.isLoading.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        if (controller.ticketCompletedList.isEmpty) {
                          return NoDataView(
                              themeChange: themeChange,
                              title: "No support tickets found".tr);
                        }

                        return ListView.builder(
                          // shrinkWrap: true,
                          // physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.ticketCompletedList.length,
                          itemBuilder: (context, index) {
                            final chat = controller.ticketCompletedList[index];

                            return GestureDetector(
                              onTap: () {
                                Get.to(
                                  () => ChatScreenSupportView(),
                                  arguments: {"HelpSupportModel": chat},
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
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
                                        color: AppThemeData.primary300
                                            .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.support_agent,
                                        color: AppThemeData.primary300,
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
                                            children: [
                                              Expanded(
                                                child: TextCustom(
                                                  title: chat.issue.toString(),
                                                  fontSize: 14,
                                                  fontFamily: FontFamily.bold,
                                                  maxLine: 3,
                                                  textAlign: TextAlign.start,
                                                ),
                                              ),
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
                                                          chat.status),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Padding(
                                            padding: paddingEdgeInsets(
                                                vertical: 12, horizontal: 12),
                                            child: LayoutBuilder(
                                              builder: (context, constraints) {
                                                return Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: List.generate(
                                                    (constraints.constrainWidth() /
                                                            6)
                                                        .floor(),
                                                    (index) => SizedBox(
                                                      width: 3,
                                                      height: 1,
                                                      child: DecoratedBox(
                                                        decoration:
                                                            BoxDecoration(
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey700
                                                              : AppThemeData
                                                                  .grey300,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          if (chat.openAt != null &&
                                              chat.openAt
                                                  .toString()
                                                  .isNotEmpty) ...[
                                            Row(
                                              children: [
                                                TextCustom(
                                                  title: "Open At: ".tr,
                                                  fontSize: 12,
                                                ),
                                                TextCustom(
                                                  title: Constant
                                                      .timestampToDateWithTime(
                                                          chat.openAt!),
                                                  fontSize: 12,
                                                  color: AppThemeData.grey500,
                                                  textAlign: TextAlign.start,
                                                ),
                                              ],
                                            ),
                                          ],
                                          if (chat.closeAt != null &&
                                              chat.closeAt
                                                  .toString()
                                                  .isNotEmpty) ...[
                                            spaceH(height: 4),
                                            Row(
                                              children: [
                                                TextCustom(
                                                  title: "Close At: ".tr,
                                                  fontSize: 12,
                                                ),
                                                TextCustom(
                                                  title: Constant
                                                      .timestampToDateWithTime(
                                                          chat.closeAt!),
                                                  fontSize: 12,
                                                  color: AppThemeData.grey500,
                                                  textAlign: TextAlign.start,
                                                ),
                                              ],
                                            ),
                                          ],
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
                    ),
                  ],
                )),
          );
        });
  }
}
