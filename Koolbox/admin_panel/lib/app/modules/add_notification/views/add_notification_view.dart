// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/push_notification_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/add_notification_controller.dart';

class AddNotificationView extends GetView<AddNotificationController> {
  const AddNotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: AddNotificationController(),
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
                        child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          ScreenHeaderCard(
                            icon: Icons.notifications_active_rounded,
                            title: controller.title.value.tr,
                            trailing: Constant.checkPermission("Push Notifications", "isCreate")
                                ? CustomButtonWidget(
                                    padding: const EdgeInsets.symmetric(horizontal: 22),
                                    title: "+ Add Notification".tr,
                                    onPress: () {
                                      controller.setDefaultData();
                                      showDialog(context: context, builder: (context) => const AddNotificationDialog());
                                    },
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          SectionCard(
                            title: "All Notifications".tr,
                            child: Column(children: [
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: Constant.tableWidth(context),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: controller.isLoading.value
                                        ? Padding(
                                            padding: paddingEdgeInsets(),
                                            child: Constant.loader(),
                                          )
                                        : controller.currentPageNotifications.isEmpty
                                            ? TextCustom(
                                                title: "No Data available".tr,
                                                textAlign: TextAlign.center,
                                              )
                                            : DataTable(
                                                horizontalMargin: 20,
                                                columnSpacing: 30,
                                                dataRowMaxHeight: 65,
                                                headingRowHeight: 65,
                                                border: TableBorder.all(
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                headingRowColor:
                                                    WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                columns: [
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.14),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Description".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.20),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.08),
                                                  if (Constant.checkPermission("Push Notifications", "isUpdate") || Constant.checkPermission("Push Notifications", "isDelete"))
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 90 : Constant.tableWidth(context) * 0.06),
                                                ],
                                                rows: controller.currentPageNotifications
                                                    .map((notification) => DataRow(cells: [
                                                          DataCell(Container(
                                                            width: 240,
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: TextCustom(
                                                              title: notification.title ?? "N/A".tr,
                                                              maxLine: 2,
                                                            ),
                                                          )),
                                                          DataCell(Container(
                                                            width: 240,
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: TextCustom(
                                                              title: notification.description ?? "N/A".tr,
                                                              maxLine: 2,
                                                            ),
                                                          )),
                                                          DataCell(TextCustom(
                                                            title: notification.type == "customer"
                                                                ? "Customer".tr
                                                                : notification.type == "driver"
                                                                    ? "Driver".tr
                                                                    : "Vendor".tr,
                                                          )),
                                                          if (Constant.checkPermission("Push Notifications", "isUpdate") ||
                                                              Constant.checkPermission("Push Notifications", "isDelete"))
                                                            DataCell(
                                                              Container(
                                                                alignment: Alignment.center,
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                child: Row(
                                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                                  children: [
                                                                    if (Constant.checkPermission("Push Notifications", "isDelete"))
                                                                      InkWell(
                                                                        onTap: () async {
                                                                          if (Constant.isDemo) {
                                                                            DialogBox.demoDialogBox();
                                                                          } else {
                                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                            if (confirmDelete) {
                                                                              await controller.removeNotification(notification);
                                                                            }
                                                                          }
                                                                        },
                                                                        child: SvgPicture.asset(
                                                                          "assets/icons/ic_delete.svg",
                                                                          height: 16,
                                                                          width: 16,
                                                                        ),
                                                                      ),
                                                                    spaceW(),
                                                                    if (Constant.checkPermission("Push Notifications", "isUpdate"))
                                                                      CustomButtonWidget(
                                                                          padding: const EdgeInsets.symmetric(horizontal: 22),
                                                                          height: 35,
                                                                          width: 90,
                                                                          title: "Resend".tr,
                                                                          onPress: () {
                                                                            if (Constant.isDemo) {
                                                                              DialogBox.demoDialogBox();
                                                                            } else {
                                                                              controller.resendNotification(notification);
                                                                            }
                                                                          })
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                        ]))
                                                    .toList()),
                                  ),
                                ),
                              ),
                              spaceH(),
                              ResponsiveWidget.isMobile(context)
                                  ? SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Visibility(
                                        visible: controller.totalPage.value > 1,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: WebPagination(
                                                  currentPage: controller.currentPage.value,
                                                  totalPage: controller.totalPage.value,
                                                  displayItemCount: controller.pageNotificationValue("5"),
                                                  onPageChanged: (page) {
                                                    controller.currentPage.value = page;
                                                    controller.setNotificationPagination(controller.totalItemPerPage.value);
                                                  }),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : Visibility(
                                      visible: controller.totalPage.value > 1,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: WebPagination(
                                                currentPage: controller.currentPage.value,
                                                totalPage: controller.totalPage.value,
                                                displayItemCount: controller.pageNotificationValue("5"),
                                                onPageChanged: (page) {
                                                  controller.currentPage.value = page;
                                                  controller.setNotificationPagination(controller.totalItemPerPage.value);
                                                }),
                                          ),
                                        ],
                                      ),
                                    ),
                            ]),
                          )
                        ]),
                      )),
                ),
              ],
            ),
          );
        });
  }
}

class AddNotificationDialog extends StatelessWidget {
  final PushNotificationModel? notificationScreenModel;

  const AddNotificationDialog({super.key, this.notificationScreenModel});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: AddNotificationController(),
        builder: (controller) {
          return CustomDialog(
            controller: controller,
            title: controller.title.value,
            widgetList: [
              Row(
                children: [
                  Expanded(child: CustomTextFormField(hintText: "Enter Title".tr, title: "Title".tr, controller: controller.titleController.value)),
                  spaceW(width: 12),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "User Type".tr,
                        fontSize: 14,
                      ),
                      spaceH(height: 10),
                      Obx(
                        () => DropdownButtonFormField(
                          isExpanded: true,
                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                          style: TextStyle(
                            fontFamily: FontFamily.medium,
                            color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack,
                          ),
                          hint: TextCustom(
                              title: "Select User Type".tr,
                              fontSize: 14,
                              fontFamily: FontFamily.regular,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400),
                          onChanged: (String? userType) {
                            controller.selectedUserType.value = userType ?? "Customer";
                          },
                          value: controller.selectedUserType.value,
                          icon: const Icon(Icons.keyboard_arrow_down_outlined),
                          items: controller.userType.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem(
                              value: value,
                              child: TextCustom(
                                title: value,
                                fontFamily: FontFamily.regular,
                                fontSize: 14,
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
                              ),
                            );
                          }).toList(),
                          decoration: Constant.DefaultInputDecoration(context),
                        ),
                      ),
                    ],
                  )),
                ],
              ),
              spaceH(height: 20),
              CustomTextFormField(
                hintText: "Enter Description".tr,
                title: "Description".tr,
                controller: controller.descriptionController.value,
                maxLine: 2,
              ),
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
                    title: "Send".tr,
                    onPress: () {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        if (controller.titleController.value.text.isNotEmpty && controller.descriptionController.value.text.isNotEmpty) {
                          controller.addNotificationScreen();
                        } else {
                          ShowToastDialog.errorToast("All fields are required.".tr);
                        }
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
