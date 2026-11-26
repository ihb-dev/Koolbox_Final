// ignore_for_file: depend_on_referenced_packages

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:admin_panel/app/constant/show_toast.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../models/driver_user_model.dart';
import 'package:web/web.dart' as web;

Future<void> generateDeliveryBoyExcelWeb(List<DriverUserModel> deliveryBoyList, DateTimeRange selectedDateRange) async {
  if (deliveryBoyList.isEmpty) {
    ShowToastDialog.errorToast('No data found for the selected date range.');
    return;
  }
  String formattedStartDate = DateFormat('dd-MM-yyyy').format(selectedDateRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedDateRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'DeliveryBoy_History';
  // Styles
  final headerStyle = workbook.styles.add('headerStyle');
  headerStyle.bold = true;
  headerStyle.hAlign = xlsio.HAlignType.center;
  headerStyle.vAlign = xlsio.VAlignType.center;

  final dataStyle = workbook.styles.add('dataStyle');
  dataStyle.hAlign = xlsio.HAlignType.center;
  dataStyle.vAlign = xlsio.VAlignType.center;

  // Add Header Row
  final headers = [
    "ID",
    "Email",
    "First Name",
    "Last Name",
    "Phone Number",
    "Vehicle Type Name",
    "Vehicle Number",
    "Created At",
  ];

  // Add headers
  for (int col = 0; col < headers.length; col++) {
    final cell = sheet.getRangeByIndex(1, col + 1);
    cell.setText(headers[col]);
    cell.cellStyle = headerStyle;
  }

  int rowIndex = 3;

  // Add Data Rows
  for (var e in deliveryBoyList) {
    final rowData = [
      e.driverId?.substring(0, 5) ?? '-',
      e.email ?? '-',
      e.firstName ?? '-',
      e.lastName ?? '-',
      e.phoneNumber?.toString() ?? '-',
      e.driverVehicleDetails?.vehicleTypeName ?? '-',
      e.driverVehicleDetails?.vehicleNumber ?? '-',
      e.createdAt != null ? DateFormat('yyyy-MM-dd HH:mm').format(e.createdAt!.toDate()) : '-',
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
  anchor.download = "DeliveryBoy_History_${formattedStartDate}_to_$formattedEndDate.xlsx";
  anchor.click();

  // 6. Cleanup
  web.URL.revokeObjectURL(url);
}
