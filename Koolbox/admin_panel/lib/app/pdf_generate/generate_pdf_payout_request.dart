// ignore_for_file: depend_on_referenced_packages

import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

import 'package:admin_panel/app/constant/show_toast.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:admin_panel/app/models/payout_request_model.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

Future<void> generatePayoutRequestExcelWeb(List<WithdrawModel> payoutRequestList, DateTimeRange selectedRange) async {
  if (payoutRequestList.isEmpty) {
    ShowToastDialog.errorToast('No data found for the selected date range.');
    return;
  }
  String formattedStartDate = DateFormat('dd-MM-yyyy').format(selectedRange.start);
  String formattedEndDate = DateFormat('dd-MM-yyyy').format(selectedRange.end);

  final workbook = xlsio.Workbook();
  final sheet = workbook.worksheets[0];
  sheet.name = 'Payout_Request_History';
  // Styles
  final headerStyle = workbook.styles.add('headerStyle');
  headerStyle.bold = true;
  headerStyle.hAlign = xlsio.HAlignType.center;
  headerStyle.vAlign = xlsio.VAlignType.center;

  final dataStyle = workbook.styles.add('dataStyle');
  dataStyle.hAlign = xlsio.HAlignType.center;
  dataStyle.vAlign = xlsio.VAlignType.center;

  final headers = [
    "ID",
    "Amount",
    "Admin Note",
    "Payment Status",
    "Holder Name",
    "Account Number",
    "Bank Name",
    "IFSC Code",
    "Swift Code",
    "Branch Country",
    "Date",
  ];

  // Add headers
  for (int col = 0; col < headers.length; col++) {
    final cell = sheet.getRangeByIndex(1, col + 1);
    cell.setText(headers[col]);
    cell.cellStyle = headerStyle;
  }

  int rowIndex = 3;
  for (var payout in payoutRequestList) {
    final rowData = [
      payout.id?.substring(0, 5) ?? '-',
      payout.amount ?? '-',
      payout.adminNote ?? '-',
      payout.paymentStatus ?? '-',
      payout.bankDetails?.holderName ?? '-',
      payout.bankDetails?.accountNumber ?? '-',
      payout.bankDetails?.bankName ?? '-',
      payout.bankDetails?.ifscCode ?? '-',
      payout.bankDetails?.swiftCode ?? '-',
      payout.bankDetails?.branchCountry ?? '-',
      payout.createdDate != null ? DateFormat('yyyy-MM-dd HH:mm').format(payout.createdDate!.toDate()) : '-',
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
