// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/models/notification_model.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/custom_dialog_box.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/utils/dark_theme_provider.dart';
import '../controllers/notification_screen_controller.dart';
import 'widget/notification_widget.dart';

class NotificationScreenView extends StatelessWidget {
  const NotificationScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<NotificationScreenController>(
        init: NotificationScreenController(),
        builder: (controller) {
          return Container(
            width: responsive_ui.Responsive.width(100, context),
            height: responsive_ui.Responsive.height(100, context),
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
                appBar: AppBar(
                  systemOverlayStyle: const SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: Brightness.dark, // Android → black
                    statusBarBrightness: Brightness.light, // iOS → black
                  ),
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  automaticallyImplyLeading: false,
                  leading: GestureDetector(
                    onTap: () {
                      Get.back();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey900
                              : AppThemeData.grey100,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_sharp,
                          size: 20,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                        ),
                      ),
                    ),
                  ),
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Notification".tr,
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
                            "Stay updated with the latest offers, order updates, and important notifications."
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
                      if (controller.notificationList.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return CustomDialogBox(
                                        themeChange: themeChange,
                                        title: "Clear All Notifications".tr,
                                        descriptions:
                                            "Are you sure you want to delete all notifications? This action cannot be undone."
                                                .tr,
                                        positiveString: "Delete".tr,
                                        negativeString: "Cancel".tr,
                                        positiveClick: () async {
                                          Navigator.pop(context);
                                          controller.deleteAllNotification();
                                        },
                                        positiveButtonColor:
                                            AppThemeData.primary300,
                                        positiveButtonTextColor:
                                            AppThemeData.primaryWhite,
                                        negativeButtonColor:
                                            themeChange.isDarkTheme()
                                                ? AppThemeData.grey1000
                                                : AppThemeData.grey50,
                                        negativeButtonTextColor:
                                            themeChange.isDarkTheme()
                                                ? AppThemeData.grey100
                                                : AppThemeData.grey900,
                                        negativeButtonBorderColor:
                                            themeChange.isDarkTheme()
                                                ? AppThemeData.grey600
                                                : AppThemeData.grey400,
                                        negativeClick: () {
                                          Navigator.pop(context);
                                        },
                                        img: Image.asset(
                                          "assets/animation/am_delete.gif",
                                          height: 64,
                                          width: 64,
                                        ));
                                  });
                            },
                            child: TextCustom(
                              title: "Clear All".tr,
                              fontSize: 16,
                              maxLine: 2,
                              color: AppThemeData.primary300,
                              fontFamily: FontFamily.medium,
                              textAlign: TextAlign.end,
                              isUnderLine: true,
                            ),
                          ),
                        ),
                      Expanded(
                        child: controller.isLoading.value
                            ? Constant.loader()
                            : controller.notificationList.isEmpty
                                ? NoDataView(
                                    themeChange: themeChange,
                                    title: "No Available Notification".tr)
                                : SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ListView.builder(
                                          shrinkWrap: true,
                                          controller:
                                              controller.scrollController,
                                          itemCount: controller
                                                  .groupedNotifications.length +
                                              (controller.hasMore.value
                                                  ? 1
                                                  : 0),
                                          itemBuilder: (context, index) {
                                            if (index ==
                                                controller.groupedNotifications
                                                    .length) {
                                              return controller
                                                      .isMoreLoading.value
                                                  ? Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              16),
                                                      child: Center(
                                                          child: Constant
                                                              .loader()),
                                                    )
                                                  : const SizedBox();
                                            }
                                            String date = controller
                                                .groupedNotifications.keys
                                                .elementAt(index);
                                            List<NotificationModel>
                                                notifications =
                                                controller.groupedNotifications[
                                                    date]!;

                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: TextCustom(
                                                    title: date,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                ...notifications.map(
                                                  (notification) =>
                                                      NotificationTile(
                                                    notification: notification,
                                                    onDelete: (value) {
                                                      controller
                                                          .deleteNotification(
                                                              value);
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                      ),
                    ],
                  ),
                )),
          );
        });
  }
}
