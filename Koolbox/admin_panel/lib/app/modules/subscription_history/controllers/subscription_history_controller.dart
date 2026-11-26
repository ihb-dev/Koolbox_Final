// ignore_for_file: body_might_complete_normally_catch_error

import 'dart:developer';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/subscription_history_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import '../../../constant/constants.dart';
import 'package:web/web.dart' as web;

class SubscriptionHistoryController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxBool isLoading = true.obs;
  RxString title = "Subscription History".tr.obs;

  RxList<SubscriptionHistoryModel> subscriptionHistoryList = <SubscriptionHistoryModel>[].obs;
  RxList<SubscriptionHistoryModel> currentPageHistory = <SubscriptionHistoryModel>[].obs;

  RxString ownerId = "".obs;
  RxList<OwnerModel> allOwnerList = <OwnerModel>[].obs;
  Rx<OwnerModel?> selectedOwner = Rx<OwnerModel?>(OwnerModel(id: 'All'));

  RxString selectedDateOption = "All".obs;
  List<String> dateOption = ["All", "Last Month", "Last 6 Months", "Last Year", "Custom"];
  DateTime? startDate;
  DateTime? endDate;
  Rx<DateTimeRange> selectedDateRange = (DateTimeRange(
    start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1),
    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999),
  )).obs;

  RxBool isCustomVisible = false.obs;
  RxBool isHistoryDownload = false.obs;

  RxString selectedDateOptionForPdf = "All".obs;
  Rx<TextEditingController> dateRangeController = TextEditingController().obs;
  DateTime? startDateForPdf;
  DateTime? endDateForPdf;
  Rx<DateTimeRange> selectedDateRangeForPdf =
      (DateTimeRange(start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0))).obs;

  var currentPage = 1.obs;
  var startIndex = 1.obs;
  var endIndex = 1.obs;
  var totalPage = 1.obs;
  RxString totalItemPerPage = '0'.obs;

  @override
  void onInit() {
    super.onInit();
    totalItemPerPage.value = Constant.numOfPageIemList.first;
    getData();
    getAllOwner();
  }

  Future<void> getData() async {
    await FireStoreUtils.countSubscriptionHistory();
    await setPagination(totalItemPerPage.value);
    isLoading.value = false;
  }

  Future<void> getAllOwner() async {
    await FireStoreUtils.getAllOwner().then((value) {
      value.insert(0, OwnerModel(id: "All", firstName: 'All', lastName: "Owner"));
      allOwnerList.addAll(value);
      return value;
    }).catchError((error) {
      log('==================> get error $error');
    });
  }

  Future<void> setPagination(String page) async {
    totalItemPerPage.value = page;
    int itemPerPage = pageValue(page);
    totalPage.value = (Constant.subscriptionHistoryLength! / itemPerPage).ceil();
    startIndex.value = (currentPage.value - 1) * itemPerPage;
    endIndex.value = (currentPage.value * itemPerPage) > Constant.subscriptionHistoryLength! ? Constant.subscriptionHistoryLength! : (currentPage.value * itemPerPage);
    if (endIndex.value < startIndex.value) {
      currentPage.value = 1;
      setPagination(page);
    } else {
      try {
        List<SubscriptionHistoryModel> currentPageBookingData = await FireStoreUtils.getSubscriptionHistory(
          ownerId.value,
          currentPage.value,
          itemPerPage,
          selectedDateRange.value,
        );

        currentPageHistory.value = currentPageBookingData;
      } catch (error) {
        log(error.toString());
      }
    }
    update();
  }

  int pageValue(String data) {
    if (data == 'All') {
      return subscriptionHistoryList.length;
    } else {
      return int.parse(data);
    }
  }

  List<SubscriptionHistoryModel> pdfSubscriptionHistoryList = [];

  Future<void> downloadSubscriptionHistoryPdf(BuildContext context) async {
    isHistoryDownload(true);
    pdfSubscriptionHistoryList = await FireStoreUtils.dataForSubscriptionHistoryPdf(selectedDateRangeForPdf.value, selectedOwner.value!.id.toString(), selectedDateOption.value);
    log("Pdf Data :: ${pdfSubscriptionHistoryList.length}");
    await generateSubscriptionHistoryDataPdf(pdfSubscriptionHistoryList, selectedDateRangeForPdf.value);
    Navigator.pop(context);
    isHistoryDownload(false);
  }

  Future<void> generateSubscriptionHistoryDataPdf(List<SubscriptionHistoryModel> subHistoryList, DateTimeRange selectedRange) async {
    if (subHistoryList.isEmpty) {
      ShowToastDialog.errorToast("No data found for the selected date range.".tr);
      return;
    }
    String formattedStartDate = "${selectedRange.start.day}-${selectedRange.start.month}-${selectedRange.start.year}";
    String formattedEndDate = "${selectedRange.end.day}-${selectedRange.end.month}-${selectedRange.end.year}";

    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = 'Subscription_History';
    // Styles
    final headerStyle = workbook.styles.add('headerStyle');
    headerStyle.bold = true;
    headerStyle.hAlign = xlsio.HAlignType.center;
    headerStyle.vAlign = xlsio.VAlignType.center;

    final dataStyle = workbook.styles.add('dataStyle');
    dataStyle.hAlign = xlsio.HAlignType.center;
    dataStyle.vAlign = xlsio.VAlignType.center;

    final headers = [
      "Id",
      "Title",
      "Description",
      "Price",
      "Plan Type",
      "ExpireDays",
      "Total Orders",
      "Total Products",
      "Self Delivery",
      "Admin Commission",
      "ExpireDate",
      "Created At",
    ];

    // Add headers
    for (int col = 0; col < headers.length; col++) {
      final cell = sheet.getRangeByIndex(1, col + 1);
      cell.setText(headers[col]);
      cell.cellStyle = headerStyle;
    }

    int rowIndex = 3;
    for (var history in subHistoryList) {
      final rowData = [
        history.id?.substring(0, 4) ?? "",
        history.subscriptionPlan!.title ?? "",
        history.subscriptionPlan!.description ?? "",
        history.subscriptionPlan!.price ?? "",
        history.subscriptionPlan!.type ?? "",
        history.subscriptionPlan!.expireDays ?? "",
        history.subscriptionPlan!.totalOrders ?? "",
        history.subscriptionPlan!.totalProducts ?? "",
        history.subscriptionPlan!.isSelfDelivery == true ? "Yes" : "No",
        history.subscriptionPlan!.isAdminCommissionDeduct == true ? "Yes" : "No",
        history.expireDate != null ? DateFormat('dd MMM, yyyy  hh:mm a').format(history.expireDate!.toDate()) : "Unlimited Days",
        history.createdAt != null ? DateFormat('dd MMM, yyyy  hh:mm a').format(history.createdAt!.toDate()) : "N/A",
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
    anchor.download = "Subscription_History_${formattedStartDate}_to_$formattedEndDate.xlsx";
    anchor.click();

    // 6. Cleanup
    web.URL.revokeObjectURL(url);
  }
}
