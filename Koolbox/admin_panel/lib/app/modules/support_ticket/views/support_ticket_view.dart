import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/chat_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutterflow_paginate_firestore/paginate_firestore.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '../controllers/support_ticket_controller.dart';

class SupportTicketView extends GetView<SupportTicketController> {
  const SupportTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: SupportTicketController(),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScreenHeaderCard(
                        icon: Icons.confirmation_number_rounded,
                        title: controller.title.value.tr,
                        trailing: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            NumberOfRowsDropDown(controller: controller),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: "Tickets".tr,
                        child: Column(
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: Constant.tableWidth(context),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: controller.isLoading.value
                                      ? Padding(padding: paddingEdgeInsets(), child: Constant.loader())
                                      : controller.currentPageTickets.isEmpty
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
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "User Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Employee Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.03),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Issue".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "CreatedAt".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                if (Constant.checkPermission("Help & Support", "isView") || Constant.checkPermission("Help & Support", "isDelete"))
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                              ],
                                              rows: controller.currentPageTickets
                                                  .map((ticket) => DataRow(cells: [
                                                        DataCell(FutureBuilder(
                                                          future: ticket.type == Constant.user
                                                              ? FireStoreUtils.getCustomerByCustomerID(ticket.userId.toString())
                                                              : ticket.type == Constant.owner
                                                                  ? FireStoreUtils.getOwnerByOwnerId(ticket.userId.toString())
                                                                  : FireStoreUtils.getDriverByDriverID(ticket.userId.toString()),
                                                          builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                                            switch (snapshot.connectionState) {
                                                              case ConnectionState.waiting:
                                                                return const SizedBox();
                                                              default:
                                                                if (snapshot.hasError) {
                                                                  return TextCustom(title: "Error ; ${snapshot.error}");
                                                                } else {
                                                                  var userName = (ticket.type == Constant.user
                                                                      ? (snapshot.data as UserModel).fullNameString()
                                                                      : (ticket.type == Constant.owner)
                                                                          ? (snapshot.data as OwnerModel).fullNameString()
                                                                          : (snapshot.data as DriverUserModel).fullNameString());
                                                                  return TextCustom(title: userName.isEmpty ? "N/A" : userName.toString());
                                                                }
                                                            }
                                                          },
                                                        )),
                                                        DataCell(
                                                          ticket.status == Constant.ticketPending
                                                              ? TextCustom(title: "-")
                                                              : FutureBuilder<EmployeeModel?>(
                                                                  future: FireStoreUtils.getEmployeeByEmployeeId(ticket.employeeId.toString()),
                                                                  builder: (context, snapshot) {
                                                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                                                      return TextCustom(title: "Loading...".tr);
                                                                    } else if (snapshot.hasError) {
                                                                      return TextCustom(title: "Error");
                                                                    } else {
                                                                      return InkWell(
                                                                          onTap: () {
                                                                            showDialog(
                                                                              context: context,
                                                                              builder: (context) => ticketDetailsDialog(context, ticket, controller),
                                                                            );
                                                                          },
                                                                          child: TextCustom(title: snapshot.data?.fullNameString() ?? "Unknown"));
                                                                    }
                                                                  },
                                                                ),
                                                        ),
                                                        DataCell(Container(
                                                            width: 250,
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: TextCustom(
                                                                title: ticket.type == Constant.user
                                                                    ? "Customer".tr
                                                                    : ticket.type == Constant.owner
                                                                        ? "Owner"
                                                                        : ticket.type == Constant.driver
                                                                            ? "Driver"
                                                                            : "",
                                                                maxLine: 3,
                                                                textOverflow: TextOverflow.ellipsis,
                                                                textAlign: TextAlign.start))),
                                                        DataCell(Container(
                                                            width: 250,
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: TextCustom(
                                                                title: ticket.issue.toString(), maxLine: 3, textOverflow: TextOverflow.ellipsis, textAlign: TextAlign.start))),
                                                        DataCell(TextCustom(
                                                          title: ticket.openAt == null ? "-" : Constant.timestampToDateTime(ticket.openAt!),
                                                        )),
                                                        DataCell(Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                          decoration: BoxDecoration(
                                                            color: Constant().getStatusContainerColor(ticket.status, themeChange.isDarkTheme()),
                                                            borderRadius: BorderRadius.circular(20),
                                                          ),
                                                          child: TextCustom(
                                                            title: Constant().getStatusText(ticket.status),
                                                            fontSize: 12,
                                                            fontFamily: FontFamily.medium,
                                                            color: Constant().getStatusColor(ticket.status),
                                                          ),
                                                        )),
                                                        if (Constant.checkPermission("Help & Support", "isView") || Constant.checkPermission("Help & Support", "isDelete"))
                                                          DataCell(ticket.status == Constant.ticketPending
                                                              ? CustomButtonWidget(
                                                                  title: "Accept".tr,
                                                                  height: 40,
                                                                  width: 100,
                                                                  onPress: () async {
                                                                    if (Constant.isDemo) {
                                                                      DialogBox.demoDialogBox();
                                                                    } else {
                                                                      if (controller.hasOtherActiveTickets(ticket.id!)) {
                                                                        ShowToastDialog.errorToast("You can handle only one active ticket at a time.".tr);
                                                                        return;
                                                                      }
                                                                      try {
                                                                        Constant.waitingLoader();
                                                                        ticket.employeeId = FireStoreUtils.getCurrentUid();
                                                                        ticket.status = Constant.ticketActive;
                                                                        await FireStoreUtils.updateTicket(ticket);
                                                                        if (ticket.type == Constant.user) {
                                                                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticket.userId!);
                                                                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                                                                            await SendNotification.sendOneNotification(
                                                                              isSaveNotification: true,
                                                                              isNewOrder: false,
                                                                              token: customer.fcmToken!,
                                                                              title: "Support Ticket Accepted",
                                                                              body: "Your support ticket has been accepted by our team.",
                                                                              payload: {
                                                                                "ticketId": ticket.id,
                                                                                "orderId": ticket.orderId,
                                                                                "customerId": customer.id,
                                                                                "senderId": FireStoreUtils.getCurrentUid(),
                                                                                "type": "support",
                                                                                'userType': Constant.user
                                                                              },
                                                                            );
                                                                          }
                                                                        } else if (ticket.type == Constant.owner) {
                                                                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticket.userId!);
                                                                          if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                                                                            await SendNotification.sendOneNotification(
                                                                              isSaveNotification: true,
                                                                              isNewOrder: false,
                                                                              token: owner.fcmToken!,
                                                                              title: "Support Ticket Accepted",
                                                                              body: "Your support ticket has been accepted by our team.",
                                                                              payload: {
                                                                                "ticketId": ticket.id,
                                                                                "orderId": ticket.orderId,
                                                                                "ownerId": owner.id,
                                                                                "senderId": FireStoreUtils.getCurrentUid(),
                                                                                "type": "support",
                                                                                'userType': Constant.restaurant
                                                                              },
                                                                            );
                                                                          }
                                                                        } else if (ticket.type == Constant.driver) {
                                                                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticket.userId!);
                                                                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                                                                            await SendNotification.sendOneNotification(
                                                                              isSaveNotification: true,
                                                                              isNewOrder: false,
                                                                              token: driver.fcmToken!,
                                                                              title: "Support Ticket Accepted",
                                                                              body: "Your support ticket has been accepted by our team.",
                                                                              payload: {
                                                                                "ticketId": ticket.id,
                                                                                "orderId": ticket.orderId,
                                                                                "driverId": driver.driverId,
                                                                                "senderId": FireStoreUtils.getCurrentUid(),
                                                                                "type": "support",
                                                                                'userType': Constant.driver
                                                                              },
                                                                            );
                                                                          }
                                                                        } else {}
                                                                        controller.supportTicketList.refresh();
                                                                        Get.back();
                                                                        showDialog(context: context, builder: (context) => helpSupportChatDialog(context, ticket, controller));
                                                                      } catch (e) {
                                                                        Get.back();
                                                                        ShowToastDialog.errorToast("Failed to accept ticket".tr);
                                                                      }
                                                                    }
                                                                  },
                                                                )
                                                              : Row(
                                                                  children: [
                                                                    if (Constant.checkPermission("Help & Support", "isView"))
                                                                      InkWell(
                                                                        onTap: () {
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (context) => ticketDetailsDialog(context, ticket, controller),
                                                                          );
                                                                        },
                                                                        child: SvgPicture.asset(
                                                                          "assets/icons/ic_eye.svg",
                                                                          height: 16,
                                                                          width: 16,
                                                                          colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
                                                                        ),
                                                                      ).paddingOnly(right: 10),
                                                                    // if (ticket.status == Constant.ticketActive)
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        if (Constant.isDemo) {
                                                                          DialogBox.demoDialogBox();
                                                                        } else {
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (context) => helpSupportChatDialog(context, ticket, controller),
                                                                          );
                                                                        }
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ChatText.svg",
                                                                        height: 18,
                                                                        width: 18,
                                                                        colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
                                                                      ),
                                                                    ).paddingOnly(right: 10),
                                                                    if (Constant.checkPermission("Help & Support", "isDelete"))
                                                                      InkWell(
                                                                        onTap: () async {
                                                                          if (Constant.isDemo) {
                                                                            DialogBox.demoDialogBox();
                                                                          } else {
                                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                            if (confirmDelete) {
                                                                              await controller.removeTicket(ticket);
                                                                            }
                                                                          }
                                                                        },
                                                                        child: SvgPicture.asset(
                                                                          "assets/icons/ic_delete.svg",
                                                                          height: 16,
                                                                          width: 16,
                                                                        ),
                                                                      )
                                                                  ],
                                                                )),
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
                                                displayItemCount: controller.pageValue("5"),
                                                onPageChanged: (page) {
                                                  controller.currentPage.value = page;
                                                  controller.setPagination(controller.totalItemPerPage.value);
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
                                              displayItemCount: controller.pageValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setPagination(controller.totalItemPerPage.value);
                                              }),
                                        ),
                                      ],
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ))
            ],
          ),
        );
      },
    );
  }
}

Dialog ticketDetailsDialog(BuildContext context, HelpSupportModel ticketModel, SupportTicketController controller) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isPending = ticketModel.status == Constant.ticketPending;
  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextCustom(title: '${controller.titleDialog}'.tr, fontSize: 18),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                child: TextCustom(
                                  title: ticketModel.type == Constant.user
                                      ? "Customer Details".tr
                                      : ticketModel.type == Constant.owner
                                          ? "Owner Details"
                                          : "Driver Details",
                                  fontSize: 16,
                                  textAlign: TextAlign.start,
                                  fontFamily: FontFamily.bold,
                                  color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Name :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var userName = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).fullNameString()
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).fullNameString()
                                                  : (snapshot.data as DriverUserModel).fullNameString());
                                          return TextCustom(title: userName.isEmpty ? "N/A" : userName.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "Email :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var email = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).email
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).email
                                                  : (snapshot.data as DriverUserModel).email);
                                          return TextCustom(title: email!.isEmpty ? "N/A" : email.toString());
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              children: [
                                TextCustom(
                                        textAlign: TextAlign.start,
                                        title: "PhoneNumber :".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                        fontFamily: FontFamily.medium)
                                    .expand(),
                                FutureBuilder(
                                  future: ticketModel.type == Constant.user
                                      ? FireStoreUtils.getCustomerByCustomerID(ticketModel.userId.toString())
                                      : ticketModel.type == Constant.owner
                                          ? FireStoreUtils.getOwnerByOwnerId(ticketModel.userId.toString())
                                          : FireStoreUtils.getDriverByDriverID(ticketModel.userId.toString()),
                                  builder: (BuildContext context, AsyncSnapshot<Object?> snapshot) {
                                    switch (snapshot.connectionState) {
                                      case ConnectionState.waiting:
                                        return const SizedBox();
                                      default:
                                        if (snapshot.hasError) {
                                          return TextCustom(title: "Error ; ${snapshot.error}");
                                        } else {
                                          var countryCode = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).countryCode
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).countryCode
                                                  : (snapshot.data as DriverUserModel).countryCode);
                                          var phoneNumber = (ticketModel.type == Constant.user
                                              ? (snapshot.data as UserModel).phoneNumber
                                              : (ticketModel.type == Constant.owner)
                                                  ? (snapshot.data as OwnerModel).phoneNumber
                                                  : (snapshot.data as DriverUserModel).phoneNumber);
                                          return TextCustom(title: "$countryCode $phoneNumber");
                                        }
                                    }
                                  },
                                )
                              ],
                            ),
                          ),
                          10.height
                        ],
                      ),
                    ),
                    if (!isPending) ...[
                      12.height,
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                            border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                  child: TextCustom(
                                    title: "Employee Details".tr,
                                    fontSize: 16,
                                    textAlign: TextAlign.start,
                                    fontFamily: FontFamily.bold,
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Name :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "Employee Deleted".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.fullNameString(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "Email :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: snapshot.data!.email.toString(),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              child: Row(
                                children: [
                                  TextCustom(
                                          textAlign: TextAlign.start,
                                          title: "PhoneNumber :".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch600,
                                          fontFamily: FontFamily.medium)
                                      .expand(),
                                  FutureBuilder<EmployeeModel?>(
                                    future: FireStoreUtils.getEmployeeByEmployeeId(ticketModel.employeeId!),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const SizedBox();
                                      }
                                      if (!snapshot.hasData) {
                                        return TextCustom(title: "-".tr);
                                      }
                                      return TextCustom(
                                        title: "${snapshot.data!.countryCode.toString()} ${snapshot.data!.phoneNumber.toString()}",
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            10.height
                          ],
                        ),
                      ),
                    ],
                    12.height,
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                          border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextCustom(
                                        title: ticketModel.issue.toString(),
                                        fontSize: 16,
                                        fontFamily: FontFamily.bold,
                                        textAlign: TextAlign.start,
                                        color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                      ),
                                    ),
                                    8.width,
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Constant().getStatusContainerColor(ticketModel.status, themeChange.isDarkTheme()),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: TextCustom(
                                        title: Constant().getStatusText(ticketModel.status),
                                        fontSize: 12,
                                        fontFamily: FontFamily.medium,
                                        color: Constant().getStatusColor(ticketModel.status),
                                      ),
                                    )
                                  ],
                                ),
                                8.height,
                                TextCustom(
                                  title: controller.getIssueDescription(ticketModel.issue),
                                  fontSize: 14,
                                  maxLine: 5,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch700,
                                ),
                              ],
                            ),
                          ),
                          if (ticketModel.photo != null && ticketModel.photo!.isNotEmpty) ...[
                            Container(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                border: Border.all(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200,
                                ),
                              ),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: ticketModel.photo!.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemBuilder: (context, index) {
                                  return NetworkImageWidget(
                                    borderRadius: 12,
                                    imageUrl: ticketModel.photo![index],
                                    fit: BoxFit.cover,
                                    errorWidget: Image.asset(
                                      "assets/image/ads_img.png",
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CustomButtonWidget(
                buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                title: "Close".tr,
                onPress: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(width: 8),
              if (ticketModel.status == Constant.ticketPending)
                CustomButtonWidget(
                  title: "Accept".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.hasOtherActiveTickets(ticketModel.id!)) {
                        ShowToastDialog.errorToast("You can handle only one active ticketModel at a time.".tr);
                        return;
                      }
                      try {
                        Constant.waitingLoader();
                        ticketModel.status = Constant.ticketActive;
                        await FireStoreUtils.updateTicket(ticketModel);
                        if (ticketModel.type == Constant.user) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.user
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.owner) {
                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                          if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: owner.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "ownerId": owner.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.restaurant
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.driver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Accepted",
                              body: "Your support ticket has been accepted by our team.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "driverId": driver.driverId,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.driver
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        Get.back();
                        showDialog(context: context, builder: (context) => helpSupportChatDialog(context, ticketModel, controller));
                      } catch (e) {
                        Get.back();
                        ShowToastDialog.errorToast("Failed to accept ticket".tr);
                      }
                    }
                  },
                ),
              if (ticketModel.status == Constant.ticketActive)
                CustomButtonWidget(
                  title: "Complete".tr,
                  onPress: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      try {
                        Constant.waitingLoader();
                        ticketModel.status = Constant.ticketComplete;
                        ticketModel.closeAt = Timestamp.now();
                        await FireStoreUtils.updateTicket(ticketModel);
                        if (ticketModel.type == Constant.user) {
                          UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                          if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: customer.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "customerId": customer.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.user
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.owner) {
                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                          if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: owner.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "ownerId": owner.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.restaurant
                              },
                            );
                          }
                        } else if (ticketModel.type == Constant.driver) {
                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                          if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                            await SendNotification.sendOneNotification(
                              isSaveNotification: true,
                              isNewOrder: false,
                              token: driver.fcmToken!,
                              title: "Support Ticket Completed",
                              body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                              payload: {
                                "ticketId": ticketModel.id,
                                "orderId": ticketModel.orderId,
                                "driverId": driver.driverId,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "type": "support",
                                'userType': Constant.driver
                              },
                            );
                          }
                        } else {}
                        controller.supportTicketList.refresh();
                        Get.back();
                        Navigator.pop(context);
                      } catch (e) {
                        Get.back();
                        ShowToastDialog.errorToast("Failed to complete ticket".tr);
                      }
                    }
                  },
                ),
            ],
          ).paddingOnly(bottom: 12, right: 12),
        ],
      ),
    ),
  );
}

Dialog helpSupportChatDialog(
  BuildContext context,
  HelpSupportModel ticketModel,
  SupportTicketController controller,
) {
  controller.supportTicketModel.value = ticketModel;
  final themeChange = Provider.of<DarkThemeProvider>(context);
  bool isComplete = ticketModel.status == Constant.ticketComplete;

  return Dialog(
    backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
    alignment: Alignment.topCenter,
    child: SizedBox(
      width: 500,
      height: 600,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
            ),
            child: Row(
              children: [
                TextCustom(
                  title: "Support Chat".tr,
                  fontSize: 18,
                ),
                const Spacer(),
                if (ticketModel.status == Constant.ticketActive)
                  CustomButtonWidget(
                    buttonColor: AppThemeData.primary500,
                    title: "Complete".tr,
                    onPress: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        try {
                          Constant.waitingLoader();
                          ticketModel.status = Constant.ticketComplete;
                          ticketModel.closeAt = Timestamp.now();
                          await FireStoreUtils.updateTicket(ticketModel);
                          if (ticketModel.type == Constant.user) {
                            UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(ticketModel.userId!);
                            if (customer != null && customer.fcmToken != null && customer.fcmToken!.isNotEmpty) {
                              await SendNotification.sendOneNotification(
                                isSaveNotification: true,
                                isNewOrder: false,
                                token: customer.fcmToken!,
                                title: "Support Ticket Completed",
                                body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                payload: {
                                  "ticketId": ticketModel.id,
                                  "orderId": ticketModel.orderId,
                                  "customerId": customer.id,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "type": "support",
                                  'userType': Constant.user
                                },
                              );
                            }
                          } else if (ticketModel.type == Constant.owner) {
                            OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ticketModel.userId!);
                            if (owner != null && owner.fcmToken != null && owner.fcmToken!.isNotEmpty) {
                              await SendNotification.sendOneNotification(
                                isSaveNotification: true,
                                isNewOrder: false,
                                token: owner.fcmToken!,
                                title: "Support Ticket Completed",
                                body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                payload: {
                                  "ticketId": ticketModel.id,
                                  "orderId": ticketModel.orderId,
                                  "ownerId": owner.id,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "type": "support",
                                  'userType': Constant.restaurant
                                },
                              );
                            }
                          } else if (ticketModel.type == Constant.driver) {
                            DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(ticketModel.userId!);
                            if (driver != null && driver.fcmToken != null && driver.fcmToken!.isNotEmpty) {
                              await SendNotification.sendOneNotification(
                                isSaveNotification: true,
                                isNewOrder: false,
                                token: driver.fcmToken!,
                                title: "Support Ticket Completed",
                                body: "Your support ticket has been successfully resolved. Thank you for contacting us.",
                                payload: {
                                  "ticketId": ticketModel.id,
                                  "orderId": ticketModel.orderId,
                                  "driverId": driver.driverId,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "type": "support",
                                  'userType': Constant.driver
                                },
                              );
                            }
                          } else {}
                          controller.supportTicketList.refresh();
                          Get.back();
                          Navigator.pop(context);
                        } catch (e) {
                          Get.back();
                          ShowToastDialog.errorToast("Failed to complete ticket".tr);
                        }
                      }
                    },
                  ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 25,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                  ),
                ),
              ],
            ),
          ),
          spaceH(),
          Expanded(
            child: PaginateFirestore(
              scrollDirection: Axis.vertical,
              query: FireStoreUtils.fireStore.collection(CollectionName.helpSupportChat).doc(ticketModel.id).collection("chats").orderBy("timestamp", descending: true),
              itemBuilderType: PaginateBuilderType.listView,
              isLive: true,
              reverse: true,
              physics: const BouncingScrollPhysics(),
              onEmpty: Center(child: TextCustom(title: "No conversation found".tr)),
              itemBuilder: (context, documentSnapshots, index) {
                ChatModel chatModel = ChatModel.fromJson(documentSnapshots[index].data() as Map<String, dynamic>);
                bool isMe = chatModel.senderId == ticketModel.employeeId;
                print("");
                return chatBubbles(isMe, chatModel, themeChange);
              },
            ),
          ),
          if (!isComplete)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextFormField(
                hintText: "Type Message Here..",
                title: "",
                controller: controller.messageController.value,
                suffix: InkWell(
                  onTap: () {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.messageController.value.text.trim().isNotEmpty) {
                        controller.sendMessage();
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
                    child: SvgPicture.asset(
                      "assets/icons/ic_send.svg",
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(
                        AppThemeData.primary300,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

Row chatBubbles(bool isMe, ChatModel chatModel, themeChange) {
  return Row(
    mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
    children: [
      Flexible(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isMe
                ? AppThemeData.primary100
                : themeChange.isDarkTheme()
                    ? AppThemeData.lynch800
                    : AppThemeData.lynch200,
            borderRadius: isMe
                ? const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  )
                : const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
          ),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              TextCustom(
                title: chatModel.message ?? "",
                fontSize: 14,
                color: isMe
                    ? AppThemeData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemeData.primaryWhite
                        : AppThemeData.primaryBlack,
              ),
              const SizedBox(height: 10),
              TextCustom(
                title: "${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                fontSize: 12,
                color: isMe
                    ? AppThemeData.primaryBlack
                    : themeChange.isDarkTheme()
                        ? AppThemeData.primaryWhite
                        : AppThemeData.primaryBlack,
              ),
            ],
          ),
        ).paddingOnly(left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
      ),
    ],
  );
}
