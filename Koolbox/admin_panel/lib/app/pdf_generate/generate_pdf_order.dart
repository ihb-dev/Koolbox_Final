// ignore_for_file: depend_on_referenced_packages

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/order_model.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../models/cart_model.dart';
import 'package:web/web.dart' as web;

Future<void> generateOrdersExcelWeb(List<OrderModel> orderList, DateTimeRange selectedRange) async {
  if (orderList.isEmpty) {
    ShowToastDialog.errorToast('No data found for the selected date range.');
    return;
  }

  String formattedStartDate = DateFormat('dd-MM-yyyy').format(selectedRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'Orders_History';
  // Styles
  final headerStyle = workbook.styles.add('headerStyle');
  headerStyle.bold = true;
  headerStyle.hAlign = xlsio.HAlignType.center;
  headerStyle.vAlign = xlsio.VAlignType.center;

  final dataStyle = workbook.styles.add('dataStyle');
  dataStyle.hAlign = xlsio.HAlignType.center;
  dataStyle.vAlign = xlsio.VAlignType.center;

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

  String formatItems(List<CartModel>? items) {
    if (items == null || items.isEmpty) return '-';
    return items.map((item) => "${item.productName ?? 'Unknown'} (${item.quantity ?? 0})").join("\n");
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

  // Add headers
  for (int col = 0; col < headers.length; col++) {
    final cell = sheet.getRangeByIndex(1, col + 1);
    cell.setText(headers[col]);
    cell.cellStyle = headerStyle;
  }

  int rowIndex = 3;
  for (var order in orderList) {
    final rowData = [
      order.id?.substring(0, 5) ?? '-',
      order.vendorAddress?.address ?? '-',
      order.customerAddress?.address ?? '-',
      order.totalAmount ?? '-',
      order.paymentType ?? '-',
      order.paymentStatus == true ? "Paid" : "Unpaid",
      order.deliveryCharge ?? '-',
      formatItems(order.items),
      formatCartIds(order.items),
      formatAddOns(order.items),
      order.createdAt != null ? DateFormat('dd MMM, yyyy  hh:mm a').format(order.createdAt!.toDate()) : "-",
    ];
    for (int col = 0; col < rowData.length; col++) {
      final cell = sheet.getRangeByIndex(rowIndex, col + 1);
      cell.setText(rowData[col]);
      cell.cellStyle = dataStyle;
    }

    rowIndex++;
  }

  // Auto fit columns
  for (int i = 1; i <= headers.length; i++) {
    sheet.autoFitColumn(i);
  }

  final List<int> bytes = workbook.saveAsStream();
  workbook.dispose();

  // 2. Convert bytes to a JS Uint8Array
  final uint8List = Uint8List.fromList(bytes);
  final jsArray = uint8List.toJS;

  // 3. Create a Blob using package:web
  final blob = web.Blob([jsArray].toJS, web.BlobPropertyBag(type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'));

  // 4. Create an Object URL
  final url = web.URL.createObjectURL(blob);

  // 5. Create an Anchor element and trigger download
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = "Orders_History_${formattedStartDate}_to_$formattedEndDate.xlsx";
  anchor.click();

  // 6. Cleanup
  web.URL.revokeObjectURL(url);
}
