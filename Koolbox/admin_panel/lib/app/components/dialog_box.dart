// ignore_for_file: depend_on_referenced_packages

import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';

class DialogBox {
  static void demoDialogBox() {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          title: TextCustom(title: "Alert..!".tr, fontFamily: FontFamily.bold, fontSize: 18, color: AppThemeData.primaryBlack),
          content: TextCustom(title: "You have no right to add, edit and delete.".tr, fontFamily: FontFamily.medium, fontSize: 16, color: AppThemeData.textGrey),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child:  TextCustom(title: "Ok".tr, fontSize: 14, fontFamily: FontFamily.medium, color: AppThemeData.appColor),
            ),
          ],
        );
      },
    );
  }

  static void commonDialogBox({required BuildContext context, required String description, required VoidCallback? deleteOnPress}) {
    showDialog<bool>(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: TextCustom(
          title: "Are you sure?".tr,
          fontFamily: FontFamily.bold,
          fontSize: 18,
          color: AppThemeData.primaryBlack,
        ),
        content: TextCustom(
          title: description,
          fontFamily: FontFamily.medium,
          fontSize: 16,
          color: AppThemeData.textGrey,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: TextCustom(
              title: "Cancel".tr,
              fontFamily: FontFamily.medium,
              fontSize: 14,
              color: AppThemeData.textBlack,
            ),
          ),
          TextButton(
            onPressed: deleteOnPress,
            child: TextCustom(
              title: "Delete".tr,
              fontFamily: FontFamily.medium,
              fontSize: 14,
              color: AppThemeData.red800,
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool> showConfirmationDeleteDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: TextCustom(
                title: "Are you sure?".tr,
                fontFamily: FontFamily.bold,
                fontSize: 18,
                color: AppThemeData.textGrey,
              ),
              content: TextCustom(
                title: "Do you really want to delete this data?".tr,
                fontFamily: FontFamily.medium,
                fontSize: 16,
                color: AppThemeData.textGrey,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Get.back(result: false);
                  },
                  child: TextCustom(
                    title: "No".tr,
                    fontSize: 14,
                    fontFamily: FontFamily.bold,
                    color: AppThemeData.textBlack,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Get.back(result: true);
                  },
                  child: TextCustom(
                    title: "Yes".tr,
                    fontSize: 14,
                    fontFamily: FontFamily.bold,
                    color: AppThemeData.textBlack,
                  ),
                ),
              ],
            );
          },
        ) ??
        false; // If the dialog is dismissed, return false
  }
}
