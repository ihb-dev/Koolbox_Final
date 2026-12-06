// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/models/vendor_model.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../constant/constant.dart';

class OrderDetailScreenController extends GetxController {
  RxBool restaurantStatus = true.obs;
  RxBool isLoading = false.obs;
  RxList<String> tagsList = <String>[
    "Preparing",
    "Ready",
    "Pickup",
  ].obs;
  RxString selectedTags = "Preparing".obs;

  Rx<OrderModel> bookingModel = OrderModel().obs;
  Rx<UserModel> customerUserModel = UserModel().obs;
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;

  final RxList<dynamic> pairedDevices = <dynamic>[].obs;
  final RxString selectedPrinterMac = ''.obs;

  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    isLoading.value = true;
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData != null) {
        bookingModel.value = argumentData['BookingModel'];
        await getCustomerProfile();
        await getDriver();
        getTotalTax();
        // await getRestaurant();
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log('Error in getArgument: $e\n$stack');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCustomerProfile() async {
    try {
      final profile = await FireStoreUtils.getCustomerUserProfile(
          bookingModel.value.customerId!);
      if (profile != null) {
        customerUserModel.value = profile;
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log('Error in getCustomerProfile: $e\n$stack');
      }
    }
  }

  Future<void> getDriver() async {
    try {
      final driver = await FireStoreUtils.getDriverUserProfile(
          bookingModel.value.driverId.toString());
      if (driver != null) {
        driverModel.value = driver;
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log('Error in getDriver: $e\n$stack');
      }
    }
  }

  Future<void> fetchPairedPrinters() async {
    pairedDevices.clear();
    if (!await requestPermissions()) {
      ShowToastDialog.toast("Bluetooth or Location permission is required.".tr);
      return;
    }
    try {
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      pairedDevices.addAll(devices);
    } catch (e, s) {
      if (kDebugMode) {
        developer.log('Error fetching paired printers:',
            error: e, stackTrace: s);
      }
      ShowToastDialog.toast("Failed to fetch paired Bluetooth printers.".tr);
    }
  }

  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    final allGranted = statuses.values.every((status) => status.isGranted);
    if (!allGranted) {
      debugPrint('Bluetooth or Location permission denied.');
    }
    return allGranted;
  }

  Future<void> printTicket() async {
    try {
      if (!await requestPermissions()) {
        ShowToastDialog.toast(
            "Bluetooth or Location permission is required.".tr);
        return;
      }

      // Step 2: Check if Bluetooth is ON
      bool isBluetoothEnabled = false;
      try {
        isBluetoothEnabled = await PrintBluetoothThermal.bluetoothEnabled;
      } catch (e, s) {
        if (kDebugMode) {
          developer.log('Error checking Bluetooth status:',
              error: e, stackTrace: s);
        }
        ShowToastDialog.toast("Failed to check Bluetooth status.".tr);
        return;
      }
      if (!isBluetoothEnabled) {
        ShowToastDialog.toast("Please turn on Bluetooth to continue.".tr);
        return;
      }

      await fetchPairedPrinters();
      if (pairedDevices.isEmpty) {
        ShowToastDialog.toast("No paired Bluetooth printers found.".tr);
        return;
      }

      final pickedMac = await Get.dialog<String>(
        PrinterSelectionDialog(devices: pairedDevices),
        barrierDismissible: false,
      );

      if (pickedMac == null || pickedMac.isEmpty) {
        if (kDebugMode) debugPrint('No printer selected.');
        return;
      }

      selectedPrinterMac.value = pickedMac;

      bool connected = false;
      try {
        connected =
            await PrintBluetoothThermal.connect(macPrinterAddress: pickedMac);
      } catch (e, s) {
        if (kDebugMode) {
          developer.log('Error connecting to printer:',
              error: e, stackTrace: s);
        }
        ShowToastDialog.toast("Failed to connect to the Bluetooth printer.".tr);
        return;
      }
      if (!connected) {
        ShowToastDialog.toast("Could not connect to the Bluetooth printer.".tr);
        return;
      }

      final buffer = StringBuffer();
      buffer.writeln(Constant.vendorModel?.vendorName ?? 'Vendor');
      buffer.writeln(Constant.vendorModel?.address?.address ?? 'Address');
      buffer.writeln(
          'Phone: ${customerUserModel.value.countryCode ?? ''} ${customerUserModel.value.phoneNumber ?? ''}');
      buffer.writeln('Invoice');
      buffer.writeln(
          'Date: ${Constant.timestampToDateWithTime(bookingModel.value.createdAt!)}');
      buffer.writeln(
          'Customer: ${(customerUserModel.value.firstName ?? '')} ${(customerUserModel.value.lastName ?? '')}');
      buffer.writeln(
          'Bill No: ${Constant.showId(bookingModel.value.id.toString())}');
      buffer
          .writeln('Payment Mode: ${bookingModel.value.paymentType ?? 'Cash'}');
      buffer.writeln('-----------------------------');

      for (var item in bookingModel.value.items ?? []) {
        final name = item.productName ?? "";
        final qty = item.quantity ?? 0;
        final price = item.totalAmount ?? 0.0;
        buffer.writeln("$name x$qty   ₹${price.toStringAsFixed(2)}");
      }

      buffer.writeln('-----------------------------');
      buffer.writeln('Thank You, Visit Again!');

      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));

      try {
        await PrintBluetoothThermal.writeBytes(bytes);
      } catch (e, s) {
        if (kDebugMode) {
          developer.log('Error writing bytes to printer:',
              error: e, stackTrace: s);
        }
        ShowToastDialog.toast("Failed to send receipt to printer.".tr);
        return;
      }

      ShowToastDialog.toast("Receipt sent to printer.".tr);
      if (kDebugMode) debugPrint('Printed successfully on $pickedMac');
    } catch (e, s) {
      if (kDebugMode) {
        developer.log('Print Error:', error: e, stackTrace: s);
      }
      ShowToastDialog.toast("Something went wrong while printing.".tr);
    } finally {
      try {
        await PrintBluetoothThermal.disconnect;
      } catch (e, s) {
        if (kDebugMode) {
          developer.log('Error disconnecting printer:',
              error: e, stackTrace: s);
        }
      }
    }
  }

  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;

  double getTotalTax() {
    // Reset so repeated calls don't double-count.
    restaurantTaxAmount.value = 0.0;
    packagingTaxAmount.value = 0.0;
    deliveryTaxAmount.value = 0.0;

    // RESTAURANT / PRODUCT TAX
    final taxList = bookingModel.value.taxList;
    if (taxList != null && taxList.isNotEmpty) {
      for (var element in taxList) {
        restaurantTaxAmount.value += Constant.calculateTax(
          amount: ((double.parse(bookingModel.value.subTotal ?? '0.0')) -
                  double.parse(
                      (bookingModel.value.discount ?? '0.0').toString()))
              .toString(),
          taxModel: element,
        );
      }
    } else {
      // Legacy product_wise orders saved cartItems with per-item taxes but
      // left the order-level taxList null. Recover the total here so the
      // "Tax & Other" summary and the breakdown popup agree with the bill.
      for (final item in (bookingModel.value.items ?? [])) {
        final itemTaxes = item.taxes;
        if (itemTaxes == null || itemTaxes.isEmpty) continue;
        final base = item.totalAmount ?? 0.0;
        for (final t in itemTaxes) {
          if (t.active != true) continue;
          final rate = double.tryParse(t.value?.toString() ?? '0') ?? 0.0;
          restaurantTaxAmount.value +=
              t.isFix == true ? rate : (base * rate / 100);
        }
      }
    }

    // DELIVERY TAX
    if (Constant.isDeliveryCharge == true &&
        bookingModel.value.deliveryCharge != "0.0" &&
        bookingModel.value.deliveryCharge != "0") {
      for (var element in (bookingModel.value.deliveryTaxList ?? [])) {
        deliveryTaxAmount.value += Constant.calculateTax(
          amount: bookingModel.value.deliveryCharge.toString(),
          taxModel: element,
        );
      }
    } else {
      deliveryTaxAmount.value = 0.0;
    }

    // PACKAGING TAX
    for (var element in (bookingModel.value.packagingTaxList ?? [])) {
      packagingTaxAmount.value += Constant.calculateTax(
        amount: bookingModel.value.packagingFee.toString(),
        taxModel: element,
      );
    }
    log("Restaurant Tax: ${restaurantTaxAmount.value}");
    log("Packaging Tax: ${packagingTaxAmount.value}");
    log("Delivery Tax: ${deliveryTaxAmount.value}");

    return restaurantTaxAmount.value +
        packagingTaxAmount.value +
        deliveryTaxAmount.value;
  }
}

class PrinterSelectionDialog extends StatelessWidget {
  final List<dynamic> devices;

  const PrinterSelectionDialog({super.key, required this.devices});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: TextCustom(title: "Select Bluetooth Printer".tr),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: ListView.builder(
          itemCount: devices.length,
          itemBuilder: (_, index) {
            final device = devices[index];
            return ListTile(
              title: TextCustom(title: device.name ?? 'Unknown'),
              subtitle: TextCustom(title: device.macAdress ?? ''),
              onTap: () => Navigator.of(context).pop(device.macAdress),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: TextCustom(title: "Cancel".tr),
        ),
      ],
    );
  }
}
