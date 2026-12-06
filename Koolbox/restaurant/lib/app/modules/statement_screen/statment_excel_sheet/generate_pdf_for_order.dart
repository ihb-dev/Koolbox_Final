import 'dart:developer' as developer;
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:restaurant/app/models/cart_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

Future<void> generateOrdersExcelSheet(
    List<OrderModel> orderList, DateTimeRange selectedRange) async {
  if (orderList.isEmpty) {
    ShowToastDialog.toast('No data found for the selected date range.'.tr);
    return;
  }

  bool hasPermission = false;
  if (Platform.isAndroid) {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 30) {
      hasPermission = true;
    } else {
      hasPermission = await Constant.requestStoragePermission();
    }
  }

  if (!hasPermission) {
    return;
  }

  String formattedStartDate =
      DateFormat('dd-MM-yyyy').format(selectedRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'Orders_Report';

  final headers = [
    "Order ID",
    "Restaurant Address",
    "Customer Address",
    "Total Amount",
    "Payment Type",
    "Payment Status",
    "Delivery Charge",
    "Items",
    "Cart IDs",
    "Add-Ons",
    "Order Date",
  ];

  for (int i = 0; i < headers.length; i++) {
    var range = sheet.getRangeByIndex(1, i + 1);
    range.setText(headers[i]);
    range.cellStyle.bold = true; // Optional: Makes it look better
  }

  String formatItems(List<CartModel>? items) {
    if (items == null || items.isEmpty) return '-';
    return items
        .map((item) =>
            "${item.productName ?? 'Unknown'} (${item.quantity ?? 0})")
        .join("\n");
  }

  String formatCartIds(List<CartModel>? items) {
    if (items == null || items.isEmpty) return '-';
    return items.map((item) => "ID: ${item.id?.toString() ?? '-'}").join(", ");
  }

  String formatAddOns(List<CartModel>? items) {
    if (items == null || items.isEmpty) return '-';
    return items.map((item) {
      if (item.addOns == null || item.addOns!.isEmpty) return '-';
      return item.addOns!.join(", ");
    }).join("\n");
  }

  int rowIndex = 2;
  for (var order in orderList) {
    sheet
        .getRangeByIndex(rowIndex, 1)
        .setText(order.id?.substring(0, 5) ?? '-');
    sheet
        .getRangeByIndex(rowIndex, 2)
        .setText(order.vendorAddress?.address ?? '-');
    sheet
        .getRangeByIndex(rowIndex, 3)
        .setText(order.customerAddress?.address ?? '-');
    sheet.getRangeByIndex(rowIndex, 4).setText(order.totalAmount ?? '-');
    sheet.getRangeByIndex(rowIndex, 5).setText(order.paymentType ?? '-');
    sheet
        .getRangeByIndex(rowIndex, 6)
        .setText(order.paymentStatus == true ? "Paid" : "Unpaid");
    sheet.getRangeByIndex(rowIndex, 7).setText(order.deliveryCharge ?? '-');
    sheet.getRangeByIndex(rowIndex, 8).setText(formatItems(order.items));
    sheet.getRangeByIndex(rowIndex, 9).setText(formatCartIds(order.items));
    sheet.getRangeByIndex(rowIndex, 10).setText(formatAddOns(order.items));
    sheet.getRangeByIndex(rowIndex, 11).setText(
          order.createdAt != null
              ? DateFormat('dd MMM, yyyy  hh:mm a')
                  .format(order.createdAt!.toDate())
              : "-",
        );

    rowIndex++;
  }

  for (int i = 1; i <= headers.length; i++) {
    sheet.autoFitColumn(i);
  }
  // Save file
  final List<int> bytes = workbook.saveAsStream();
  workbook.dispose();

  try {
    // 3. SAFER PATH HANDLING
    // For production, consider using 'path_provider' to get a valid path
    final directory = Directory('/storage/emulated/0/Download');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final filePath =
        '${directory.path}/Orders_${formattedStartDate}_to_$formattedEndDate.xlsx';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    ShowToastDialog.toast("Excel saved successfully".tr);
    await OpenFile.open(filePath);
  } catch (e) {
    ShowToastDialog.toast("Error saving file: $e");
    developer.log("Excel Error: $e");
  }
}
