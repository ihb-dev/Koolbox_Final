// ignore_for_file: depend_on_referenced_packages

import 'dart:typed_data';

import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/owner_model.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:web/web.dart' as web; // Replaces dart:html
import 'dart:js_interop';

Future<void> generateOwnerExcelWeb(List<OwnerModel> ownerList, DateTimeRange selectedRange) async {
  if (ownerList.isEmpty) {
    ShowToastDialog.errorToast('No data found for the selected date range.');
    return;
  }

  String formattedStartDate = DateFormat('dd-MM-yyyy').format(selectedRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'Owner_History';
  // Styles
  final headerStyle = workbook.styles.add('headerStyle');
  headerStyle.bold = true;
  headerStyle.hAlign = xlsio.HAlignType.center;
  headerStyle.vAlign = xlsio.VAlignType.center;

  final dataStyle = workbook.styles.add('dataStyle');
  dataStyle.hAlign = xlsio.HAlignType.center;
  dataStyle.vAlign = xlsio.VAlignType.center;

  // Add headers
  final headers = [
    "ID",
    "Owner Name",
    "Restaurant Name",
    "Restaurant Type",
    "User Type",
    "Document Verified",
    "Restaurant Address",
    "Created At",
  ];

  // Add headers
  for (int col = 0; col < headers.length; col++) {
    final cell = sheet.getRangeByIndex(1, col + 1);
    cell.setText(headers[col]);
    cell.cellStyle = headerStyle;
  }

  int rowIndex = 3;
  // Add restaurant data
  for (var owner in ownerList) {
    final rowData = [
      owner.id?.substring(0, 5) ?? '-',
      owner.firstName ?? '-',
      owner.lastName ?? '-',
      owner.loginType ?? '-',
      owner.userType ?? '-',
      owner.phoneNumber ?? '-',
      owner.email ?? '-',
      owner.walletAmount ?? '-',
      owner.createdAt != null ? DateFormat('yyyy-MM-dd HH:mm').format(owner.createdAt!.toDate()) : '-',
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

  // Save file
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
