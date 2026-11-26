import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/notification_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/payout_request_model.dart';
import 'package:admin_panel/app/modules/new_join_restaurant_screen/controllers/new_restaurant_join_request_controller.dart';
import 'package:admin_panel/app/modules/new_join_restaurant_screen/views/new_restaurant_join_request_view.dart';
import 'package:admin_panel/app/modules/pauout_request/views/payout_request_view.dart';
import 'package:admin_panel/app/modules/support_ticket/controllers/support_ticket_controller.dart';
import 'package:admin_panel/app/modules/support_ticket/views/support_ticket_view.dart';
import 'package:admin_panel/app/modules/verify_delivery_boy/controllers/verify_delivery_boy_controller.dart';
import 'package:admin_panel/app/modules/verify_delivery_boy/views/verify_delivery_boy_view.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../routes/app_pages.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: NotificationsController(),
      builder: (controller) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 700,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                            TextCustom(title: controller.title.value, fontSize: 18),
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Icon(
                                Icons.close,
                                color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                size: 25,
                              ),
                            )
                          ],
                        )).expand(),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: controller.isLoading.value
                          ? Constant.loader()
                          : controller.notificationList.isEmpty
                              ? Center(
                                  child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 100),
                                  child: TextCustom(title: "No Notification Available"),
                                ))
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    controller.notificationList.any((notification) => notification.isRead == false)
                                        ? Align(
                                            alignment: AlignmentGeometry.centerRight,
                                            child: InkWell(
                                                onTap: () {
                                                  controller.markAsaRead();
                                                },
                                                child: TextCustom(
                                                  title: "Mark As All Read",
                                                  isUnderLine: true,
                                                  color: Colors.indigoAccent,
                                                  textAlign: TextAlign.right,
                                                )),
                                          )
                                        : SizedBox(),
                                    ListView.builder(
                                      physics: const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: controller.groupedNotifications.length,
                                      itemBuilder: (context, index) {
                                        String date = controller.groupedNotifications.keys.elementAt(index);
                                        List<NotificationModel> notifications = controller.groupedNotifications[date]!;

                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: TextCustom(
                                                  title: date,
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.medium,
                                                )),
                                            ListView.builder(
                                              shrinkWrap: true,
                                              physics: const NeverScrollableScrollPhysics(),
                                              itemCount: notifications.length,
                                              itemBuilder: (context, subIndex) {
                                                NotificationModel notification = notifications[subIndex];
                                                return InkWell(
                                                  onTap: () async {
                                                    if (Constant.isDemo) {
                                                      DialogBox.demoDialogBox();
                                                    } else {
                                                      if (notification.type == "support") {
                                                        HelpSupportModel? ticket = await FireStoreUtils.getTicketByTicketId(notification.orderId.toString());
                                                        if (ticket != null) {
                                                          final supportController = Get.put(SupportTicketController());
                                                          Get.toNamed(Routes.SUPPORT_TICKET);
                                                          showDialog(
                                                            context: context,
                                                            builder: (context) => ticketDetailsDialog(context, ticket, supportController),
                                                          );
                                                        }
                                                      } else if (notification.type == "document") {
                                                        if (notification.driverId != null && notification.driverId!.isNotEmpty) {
                                                          DriverUserModel? driver = await FireStoreUtils.getDriverByDriverID(notification.driverId.toString());

                                                          if (driver != null) {
                                                            final controller = Get.put(VerifyDeliveryBoyController());

                                                            controller.driverUserDetails.value = driver;

                                                            controller.verifyDocumentList.value = driver.verifyDocument ?? [];

                                                            Get.toNamed(Routes.VERIFY_DELIVERY_BOY);

                                                            showDialog(
                                                              context: context,
                                                              barrierDismissible: false,
                                                              builder: (context) => const VerifyDriverDialog(),
                                                            );
                                                          }
                                                        } else if (notification.ownerId != null && notification.ownerId!.isNotEmpty) {
                                                          OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(notification.ownerId.toString());

                                                          if (owner != null) {
                                                            final controller = Get.put(NewRestaurantJoinRequestController());

                                                            controller.ownerModel.value = owner;

                                                            controller.verifyDocumentList.value = owner.verifyDocument ?? [];

                                                            Get.toNamed(Routes.NEW_RESTAURANT_JOIN_REQUEST);

                                                            showDialog(
                                                              context: context,
                                                              barrierDismissible: false,
                                                              builder: (context) => const VerifyRestaurantDialog(),
                                                            );
                                                          }
                                                        }
                                                      } else if (notification.type == "withdraw") {
                                                        WithdrawModel? withdraw = await FireStoreUtils.getWithdrawRequestById(notification.orderId.toString());

                                                        if (withdraw != null) {
                                                          Get.toNamed(Routes.PAYOUT_REQUEST_SCREEN);
                                                          showDialog(
                                                            context: context,
                                                            barrierDismissible: false,
                                                            builder: (context) => PayoutRequestDialog(payoutRequest: withdraw),
                                                          );
                                                        }
                                                      } else {}
                                                      notification.isRead = true;
                                                      await FireStoreUtils.setNotification(notification);
                                                    }
                                                  },
                                                  child: Container(
                                                      padding: EdgeInsets.all(10),
                                                      margin: EdgeInsets.only(bottom: 12),
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(8),
                                                        color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.lynch100,
                                                      ),
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                TextCustom(
                                                                  title: notification.title!,
                                                                  fontFamily: FontFamily.medium,
                                                                  fontSize: 16,
                                                                  maxLine: 2,
                                                                ),
                                                                spaceH(height: 2),
                                                                TextCustom(
                                                                  title: notification.description!,
                                                                  fontFamily: FontFamily.medium,
                                                                  fontSize: 14,
                                                                  textAlign: TextAlign.start,
                                                                  maxLine: 2,
                                                                  color: AppThemeData.lynch600,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          Row(
                                                            children: [
                                                              TextCustom(
                                                                title: Constant.timestampToTime12Hour(notification.createdAt!),
                                                                color: AppThemeData.lynch500,
                                                              ),
                                                              if (notification.isRead == false)
                                                                Padding(
                                                                  padding: const EdgeInsets.only(left: 8),
                                                                  child: Container(
                                                                    width: 10,
                                                                    height: 10,
                                                                    decoration: const BoxDecoration(
                                                                      shape: BoxShape.circle,
                                                                      color: AppThemeData.danger300,
                                                                    ),
                                                                  ),
                                                                ),
                                                            ],
                                                          )
                                                        ],
                                                      )),
                                                );
                                              },
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
