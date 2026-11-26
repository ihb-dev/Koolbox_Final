// ignore_for_file: depend_on_referenced_packages

import 'dart:js_interop';
import 'dart:typed_data';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../models/user_model.dart';
import 'package:web/web.dart' as web;

Future<void> generateCustomerDataExcelWeb(List<UserModel> userList, DateTimeRange selectedDateRange) async {
  if (userList.isEmpty) {
    ShowToastDialog.errorToast('No data found for the selected date range.');
    return;
  }

  String formattedStartDate = DateFormat('dd-MM-yyyy').format(selectedDateRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedDateRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'Customer_History';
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
  for (var user in userList) {
    final rowData = [
      user.id?.substring(0, 5) ?? '-',
      user.email ?? '-',
      user.firstName ?? '-',
      user.lastName ?? '-',
      user.phoneNumber?.toString() ?? '-',
      user.createdAt != null ? DateFormat('yyyy-MM-dd HH:mm').format(user.createdAt!.toDate()) : '-',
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
  anchor.download = "Customer_History_${formattedStartDate}_to_$formattedEndDate.xlsx";
  anchor.click();

  // 6. Cleanup
  web.URL.revokeObjectURL(url);
}
