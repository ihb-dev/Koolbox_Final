import 'dart:developer' as developer;

import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrderStatus {
  static const String orderPending = "order_pending";
  static const String orderAccepted = "order_accepted";
  static const String orderRejected = "order_rejected";
  static const String orderComplete = "order_complete";
  static const String orderCancel = "order_cancel";
  static const String orderOnReady = "order_on_ready";
  static const String driverAssigned = "driver_assigned";
  static const String driverAccepted = "driver_accepted";
  static const String driverRejected = "driver_rejected";
  static const String driverPickup = "driver_picked";

  // Raw public lifecycle states stored by Cloud Functions. Queries must use
  // these values because the legacy display mapping only runs after fetching.
  static const String lifecyclePending = "pending";
  static const String lifecyclePreparing = "preparing";
  static const String lifecycleOnTheWay = "on_the_way";
  static const String lifecycleCompleted = "completed";
  static const String lifecycleCancelled = "cancelled";

  static String getOrderStatusTitle(String status) {
    try {
      String bookingStatus = '';

      if (status == orderPending) {
        bookingStatus = 'Pending';
      } else if (status == orderAccepted || status == driverAssigned) {
        bookingStatus = 'Accepted';
      } else if (status == orderCancel) {
        bookingStatus = 'Cancelled';
      } else if (status == orderComplete) {
        bookingStatus = 'Completed';
      } else if (status == orderRejected) {
        bookingStatus = 'Rejected';
      } else if (status == driverAccepted) {
        bookingStatus = 'Driver Accepted';
      } else if (status == orderOnReady) {
        bookingStatus = 'On Ready';
      } else if (status == driverPickup) {
        bookingStatus = 'Picked';
      } else if (status == 'pending') {
        bookingStatus = 'Pending';
      } else if (status == 'preparing') {
        bookingStatus = 'Preparing';
      } else if (status == 'on_the_way') {
        bookingStatus = 'On the way';
      } else if (status == 'completed') {
        bookingStatus = 'Completed';
      } else if (status == 'cancelled') {
        bookingStatus = 'Cancelled';
      }

      return bookingStatus;
    } catch (e) {
      developer.log("Error in getOrderStatusTitle for status '$status': $e");
      return 'Unknown';
    }
  }

  static Color getOrderStatusTitleColor(String status, BuildContext context) {
    try {
      Color color = AppThemeData.grey500;
      final themeChange =
          Provider.of<DarkThemeProvider>(context, listen: false);

      if (status == orderPending) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending200
            : AppThemeData.pending500;
      } else if (status == orderAccepted || status == driverAssigned) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending200
            : AppThemeData.pending500;
      } else if (status == orderCancel) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger200
            : AppThemeData.danger400;
      } else if (status == orderComplete) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.success200
            : AppThemeData.success400;
      } else if (status == orderRejected) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger200
            : AppThemeData.danger400;
      } else if (status == driverAccepted) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending200
            : AppThemeData.pending500;
      } else if (status == orderOnReady || status == driverPickup) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.info200
            : AppThemeData.info400;
      } else if (status == 'pending') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending200
            : AppThemeData.pending500;
      } else if (status == 'preparing' || status == 'on_the_way') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending200
            : AppThemeData.pending500;
      } else if (status == 'completed') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.success200
            : AppThemeData.success400;
      } else if (status == 'cancelled') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger200
            : AppThemeData.danger400;
      }

      return color;
    } catch (e) {
      developer
          .log("Error in getOrderStatusTitleColor for status '$status': $e");
      return AppThemeData.grey500;
    }
  }

  static Color getOrderStatusBackgroundColor(
      String status, BuildContext context) {
    try {
      Color color = AppThemeData.info50;
      final themeChange =
          Provider.of<DarkThemeProvider>(context, listen: false);

      if (status == orderPending) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending600
            : AppThemeData.pending50;
      } else if (status == orderAccepted || status == driverAssigned) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending600
            : AppThemeData.pending50;
      } else if (status == orderCancel) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger600
            : AppThemeData.danger50;
      } else if (status == orderComplete) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.success600
            : AppThemeData.success50;
      } else if (status == orderRejected) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger600
            : AppThemeData.danger50;
      } else if (status == driverAccepted) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending600
            : AppThemeData.pending50;
      } else if (status == orderOnReady || status == driverPickup) {
        color = themeChange.isDarkTheme()
            ? AppThemeData.info600
            : AppThemeData.info50;
      } else if (status == 'pending') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending600
            : AppThemeData.pending50;
      } else if (status == 'preparing' || status == 'on_the_way') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.pending600
            : AppThemeData.pending50;
      } else if (status == 'completed') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.success600
            : AppThemeData.success50;
      } else if (status == 'cancelled') {
        color = themeChange.isDarkTheme()
            ? AppThemeData.danger600
            : AppThemeData.danger50;
      }

      return color;
    } catch (e) {
      developer.log(
          "Error in getOrderStatusBackgroundColor for status '$status': $e");
      return AppThemeData.info50;
    }
  }
}
