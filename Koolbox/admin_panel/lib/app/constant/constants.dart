// ignore_for_file: depend_on_referenced_packages, non_constant_identifier_names, deprecated_member_use
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/models/aI_setting_model.dart';
import 'package:admin_panel/app/models/admin_commission_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/models/currency_model.dart';
import 'package:admin_panel/app/models/language_model.dart';
import 'package:admin_panel/app/models/platform_fee_setting_model.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/models/tax_model.dart';
import 'package:admin_panel/app/services/shared_preferences/app_preference.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart' show ResponsiveWidget;
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

enum Status { active, inactive }

class Constant {
  static bool isDemo = false;

  static Position? currentLocation;
  static const userPlaceHolder = 'assets/image/user_placeholder.png';
  static List<String> numOfPageIemList = ['10', '20', '50', '100'];

  static ConstantModel? constantModel;
  static TypeWiseAdminCommissionModel? adminCommission;
  // Client-side AI API keys are not supported; keep generation disabled unless
  // a trusted server integration explicitly supplies a safe feature flag.
  static AISettingModel? aiSetting = AISettingModel(active: false);
  static PlatFormFeeSettingModel? platFormFeeSettingModel;
  static CurrencyModel? currencyModel;

  /// The configured currency label, preferring its display symbol and falling
  /// back to its ISO code. Null means no active, displayable currency exists.
  static String? get currencySymbolOrCode {
    final symbol = currencyModel?.symbol?.trim();
    if (symbol != null && symbol.isNotEmpty) return symbol;
    final code = currencyModel?.code?.trim();
    if (code != null && code.isNotEmpty) return code;
    return null;
  }

  /// Safe label for UI controls that expect a non-null prefix.
  static String get currencyDisplaySymbol => currencySymbolOrCode ?? '—';
  static EmployeeModel? employeeModel;

  static bool? isSelfDelivery = false;
  static bool isDeliveryCharge = false;
  static bool? isDriverDocumentVerification;
  static String adminRoleId = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";
  static String supportRoleId = "aafd59df-0567-4ac3-8114-aa99d11ad960";
  static RolePermissionModel? currentUserRole;
  static List<HelpReasonModel> helpReasonList = [];

  static String? selectedMap;
  static String emailLoginType = 'email';
  static String restaurant = 'restaurant';
  static String owner = "owner";
  static String user = 'user';
  static String driver = 'driver';
  static String? appName = "Koolbox".tr;
  static String googleMapKey = "";
  static String distanceType = "KM";
  // Firebase VAPID key (public browser key only); no FCM server credential.
  static String webNotificationKey = "";
  static String? countryCode = '+91';
  static String driverRadius = "50";
  static String driverDistanceType = "Km";

  static int? usersLength = 0;
  static int? employeesLength = 0;
  static int? productLength = 0;
  static int? adminProductLength = 0;
  static int? restaurantProductLength = 0;
  static int? restaurantReviewLength = 0;
  static int? orderLength = 0;
  static int? restaurantOrderLength = 0;
  static int? driverOrderLength = 0;
  static int? rejectedOrderLength = 0;
  static int? userOrderLength = 0;
  static int? driverLength = 0;
  static int? ownerLength = 0;
  static int? unVerifiedOwner = 0;
  static int? unVerifiedDriver = 0;
  static int? restaurantLength = 0;
  static int? subscriptionHistoryLength = 0;

  static const _chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  static final Random _rnd = Random();

  static String getRandomString(int length) => String.fromCharCodes(Iterable.generate(length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

  static TextStyle defaultTextStyle({double size = 24.00, Color color = Colors.black}) {
    return TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w600, fontFamily: FontFamily.medium);
  }

  static void isDemoSet(bool? isDemoConstant) {
    if (kDebugMode) {
      Constant.isDemo = false;
    } else {
      Constant.isDemo = isDemoConstant ?? true;
    }
  }

  static Widget loader() {
    return Center(
      child: Image.asset(
        'assets/animation/loader.gif',
        width: 80,
        height: 80,
      ),
    );
  }

  static const String ticketPending = "pending";
  static const String ticketActive = "active";
  static const String ticketComplete = "complete";

  String getStatusText(String? status) {
    switch (status) {
      case Constant.ticketPending:
        return "Pending";
      case Constant.ticketActive:
        return "Active";
      case Constant.ticketComplete:
        return "Completed";
      default:
        return "Unknown";
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case Constant.ticketPending:
        return AppThemeData.blue500;
      case Constant.ticketActive:
        return AppThemeData.yellow600;
      case Constant.ticketComplete:
        return AppThemeData.green500;
      default:
        return Colors.grey;
    }
  }

  Color getStatusContainerColor(String? status, bool isDark) {
    switch (status) {
      case Constant.ticketPending:
        return isDark ? AppThemeData.blue900.withOpacity(0.4) : AppThemeData.blue50;
      case Constant.ticketActive:
        return isDark ? AppThemeData.yellow900.withOpacity(0.4) : AppThemeData.yellow50;
      case Constant.ticketComplete:
        return isDark ? AppThemeData.green900.withOpacity(0.4) : AppThemeData.green50;
      default:
        return isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    }
  }

  static bool checkPermission(String title, String action) {
    if (currentUserRole == null) {
      return false;
    }

    // The project owner's fixed administrator role has full panel access.
    // Other roles continue to use their explicit per-module permissions.
    if (currentUserRole!.id == adminRoleId) {
      return true;
    }
    if (currentUserRole!.permissions == null) {
      return false;
    }

    // Find the specific module (e.g., "Customer", "Driver")
    final module = currentUserRole!.permissions!.firstWhere(
      (element) => element.title?.trim().toLowerCase() == title.toLowerCase(),
      orElse: () => PermissionModel(isView: false, isCreate: false, isUpdate: false, isDelete: false),
    );

    // Return the boolean based on the requested action string
    switch (action) {
      case 'isView':
        return module.isView ?? false;
      case 'isCreate':
        return module.isCreate ?? false;
      case 'isUpdate':
        return module.isUpdate ?? false;
      case 'isDelete':
        return module.isDelete ?? false;
      default:
        return false;
    }
  }

  static Stream<int> getNotificationCount(String id) {
    return FireStoreUtils.fireStore
        .collection(CollectionName.notification)
        .where('isRead', isEqualTo: false)
        .where('employeeId', isEqualTo: id)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  static Widget circularProgressIndicatourLoader() {
    return const Center(
      child: CircularProgressIndicator(color: AppThemeData.primary500),
    );
  }

  static Future<String> uploadImageToFireStorage(dynamic image, String filePath, String fileName) async {
    Reference upload = FirebaseStorage.instance.ref().child('$filePath/$fileName');
    final metadata = SettableMetadata(contentType: 'image/png');
    UploadTask uploadTask;

    if (image is Uint8List) {
      uploadTask = upload.putData(image, metadata);
    } else if (image is File) {
      uploadTask = upload.putFile(image, metadata);
    } else {
      throw UnsupportedError('Unsupported image type');
    }

    var downloadUrl = await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
    return downloadUrl.toString();
  }

  static String calculateReview({required String? reviewCount, required String? reviewSum}) {
    final count = double.tryParse(reviewCount ?? '') ?? 0;
    final sum = double.tryParse(reviewSum ?? '') ?? 0;

    if (count == 0) return "0.0";

    return (sum / count).toStringAsFixed(1);
  }

  static double calculateAdminCommission({String? amount, AdminCommission? adminCommission}) {
    double commissionValue = 0.0;
    if (adminCommission != null && adminCommission.active == true) {
      if (adminCommission.isFix == true) {
        commissionValue = double.parse(adminCommission.value.toString());
      } else {
        commissionValue = (double.parse(amount.toString()) * double.parse(adminCommission.value!.toString())) / 100;
      }
    }
    return commissionValue;
  }

  static void waitingLoader() {
    Get.dialog(const Center(
      child: CircleAvatar(
          maxRadius: 25,
          backgroundColor: AppThemeData.lightGrey01,
          child: CircularProgressIndicator(
            color: AppThemeData.primary500,
          )),
    ));
  }

  static String getUuid() {
    return const Uuid().v4();
  }

  static double tableWidth(BuildContext context) {
    return MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 320 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right;
  }

  static bool hasValidUrl(String value) {
    String pattern = r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
    RegExp regExp = RegExp(pattern);
    if (value.isEmpty) {
      return false;
    } else if (!regExp.hasMatch(value)) {
      return false;
    }
    return true;
  }

  /// Computes the order's final billable amount.
  ///
  /// Hardened against the two failure modes that used to throw
  /// "Unexpected null value":
  ///   1. `currencyModel` not loaded yet — we fall back to 2 decimal
  ///      places so the calculation still completes.
  ///   2. A tax model with `value == null` and `isFix == false`, or
  ///      a numeric field with a malformed string — we treat each
  ///      bucket as 0 and keep going instead of aborting the whole
  ///      total.
  static double calculateFinalAmount(OrderModel bookingModel) {
    try {
      final int decimals = Constant.currencyModel?.decimalDigits ?? 2;
      double taxAmount = 0.0;
      double packagingTaxAmount = 0.0;
      double deliveryTaxAmount = 0.0;

      final double subTotal = double.tryParse(bookingModel.subTotal ?? '0.0') ?? 0.0;
      final double discount = double.tryParse((bookingModel.discount ?? '0.0').toString()) ?? 0.0;

      for (var element in (bookingModel.taxList ?? [])) {
        taxAmount += Constant.calculateTax(
          amount: (subTotal - discount).toString(),
          taxModel: element,
        );
      }
      for (var element in (bookingModel.deliveryTaxList ?? [])) {
        deliveryTaxAmount += Constant.calculateTax(
          amount: bookingModel.deliveryCharge?.toString() ?? '0.0',
          taxModel: element,
        );
      }
      for (var element in (bookingModel.packagingTaxList ?? [])) {
        packagingTaxAmount += Constant.calculateTax(
          amount: bookingModel.packagingFee?.toString() ?? '0.0',
          taxModel: element,
        );
      }

      final double deliveryCharge = double.tryParse(bookingModel.deliveryCharge ?? '0.0') ?? 0.0;
      final double platformFee = double.tryParse(bookingModel.platFormFee ?? '0.0') ?? 0.0;
      final double deliveryTip = double.tryParse(bookingModel.deliveryTip ?? '0.0') ?? 0.0;
      final double packagingFee = double.tryParse(bookingModel.packagingFee ?? '0.0') ?? 0.0;

      // Round each tax bucket to the currency's decimal precision —
      // matches the per-line display values shown on the bill.
      taxAmount = double.parse(taxAmount.toStringAsFixed(decimals));
      packagingTaxAmount = double.parse(packagingTaxAmount.toStringAsFixed(decimals));
      deliveryTaxAmount = double.parse(deliveryTaxAmount.toStringAsFixed(decimals));

      return (subTotal - discount) + taxAmount + deliveryCharge + platformFee + deliveryTip + packagingFee + packagingTaxAmount + deliveryTaxAmount;
    } catch (e) {
      developer.log(
        'Error calculating final amount: ',
        error: e,
      );
      return 0.0;
    }
  }

  /// Computes the tax for a single `TaxModel` against `amount`.
  ///
  /// Returns `0.0` for any of: inactive tax, missing `value`, or
  /// non-numeric input — instead of throwing on the malformed field
  /// and aborting the rest of the bill calculation.
  static double calculateTax({String? amount, TaxModel? taxModel}) {
    if (taxModel == null || taxModel.active != true) return 0.0;
    final double base = double.tryParse(amount?.toString() ?? '0') ?? 0.0;
    final double rate = double.tryParse(taxModel.value?.toString() ?? '0') ?? 0.0;
    if (taxModel.isFix == true) {
      return rate;
    }
    return (base * rate) / 100;
  }

  static String? validateEmail(String? value) {
    String pattern = r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regex = RegExp(pattern);
    if (!regex.hasMatch(value ?? '')) {
      return 'Enter valid email';
    } else {
      return null;
    }
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty || value.length < 6) {
      return "Minimum password length should be 6";
    } else {
      return null;
    }
  }

  static String maskMobileNumber({String? mobileNumber, String? countryCode}) {
    String maskedNumber = 'x' * (mobileNumber!.length - 2) + mobileNumber.substring(mobileNumber.length - 2);
    return Constant.isDemo ? "$countryCode $maskedNumber" : "$countryCode $mobileNumber";
  }

  static String maskEmail({String? email}) {
    if (email == null || email.trim().isEmpty || !email.contains('@')) {
      return Constant.isDemo ? 'xx@demo.com' : '';
    }

    final parts = email.split('@');
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
      return Constant.isDemo ? 'xx@demo.com' : email;
    }

    final username = parts[0];
    final domain = parts[1];

    final maskedUsername = username.length <= 2 ? username[0] + 'x' * (username.length - 1) : username.substring(0, 2) + 'x' * (username.length - 2);

    return Constant.isDemo ? '$maskedUsername@$domain' : email;
  }

  static Future<void> getCurrencyData() async {
    try {
      Constant.currencyModel = await FireStoreUtils
          .getCurrency()
          .timeout(const Duration(seconds: 8));
      if (Constant.currencyModel == null) {
        developer.log("No active currency is configured in Firestore.");
      }
    } catch (e, stack) {
      developer.log("Could not load the active admin currency", error: e, stackTrace: stack);
    }
  }

  static String amountShow({required String? amount}) {
    final value = double.tryParse(amount?.trim() ?? '');
    final currencyLabel = Constant.currencySymbolOrCode;
    if (value == null || !value.isFinite || currencyLabel == null) return 'N/A';

    final digits = (Constant.currencyModel?.decimalDigits ?? 2).clamp(0, 4).toInt();
    final formatted = value.toStringAsFixed(digits);
    return Constant.currencyModel?.symbolAtRight == true
        ? '$formatted $currencyLabel'
        : '$currencyLabel $formatted';
  }
  static Future<LanguageModel> getLanguageData() async {
    final languages = await FireStoreUtils.getLanguage();

    if (languages.isNotEmpty) {
      final LanguageModel selected = languages.firstWhere((e) => e.defaultLanguage == true, orElse: () => languages.first);
      await AppSharedPreference.setString(AppSharedPreference.languageCodeKey, jsonEncode(selected.toJson()));
      return selected;
    }
    final String saved = await AppSharedPreference.getString(AppSharedPreference.languageCodeKey);
    if (saved.isNotEmpty) {
      return LanguageModel.fromJson(jsonDecode(saved));
    }

    return LanguageModel(code: 'en', name: 'English');
  }

  static String timestampToTime(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat('HH:mm aa').format(dateTime);
  }

  static String timestampToDate(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat('dd MMMM yyyy').format(dateTime);
  }

  static String timestampToDateTime(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat('dd MMMM yyyy hh:mm aa').format(dateTime);
  }

  static String timestampToTime12Hour(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return DateFormat.jm().format(dateTime);
  }

  static TimeOfDay stringToTimeOfDay(String time) {
    try {
      final period = time.trim().split(' ').last.toUpperCase();
      final parts = time.trim().split(' ').first.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return TimeOfDay.now();
    }
  }

  static InputDecoration DefaultInputDecoration(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return InputDecoration(
        iconColor: AppThemeData.primary500,
        isDense: true,
        filled: true,
        fillColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
          ),
        ),
        hintText: "Select Brand",
        hintStyle:
            TextStyle(fontSize: 14, color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100, fontWeight: FontWeight.w500, fontFamily: FontFamily.medium));
  }

  static Container paymentStatusText(BuildContext context, String? status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: status == 'Rejected'
            ? AppThemeData.danger300.withOpacity(0.2)
            : status == 'Complete'
                ? AppThemeData.blue500.withOpacity(0.2)
                : status == 'Pending'
                    ? AppThemeData.secondary500.withOpacity(0.2)
                    : AppThemeData.primary500.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextCustom(
        title: status == 'Rejected'
            ? "Rejected"
            : status == 'Pending'
                ? "Pending"
                : status == 'Complete'
                    ? "Complete"
                    : "Unknown Status",
        color: status == 'Rejected'
            ? AppThemeData.danger300
            : status == 'Complete'
                ? AppThemeData.blue500
                : status == 'Pending'
                    ? AppThemeData.secondary500
                    : AppThemeData.lynch800,
        fontFamily: FontFamily.medium,
        fontSize: 14,
      ),
    );
  }

  static List<String> generateKeywords(String text) {
    if (text.isEmpty) return [];

    final lower = text.toLowerCase().trim();
    final List<String> keywords = [];

    final words = lower.split(' ').where((w) => w.isNotEmpty).toList();

    for (int i = 0; i < words.length; i++) {
      for (int j = i + 1; j <= words.length; j++) {
        keywords.add(words.sublist(i, j).join(' '));
      }
    }

    for (var word in words) {
      for (int i = 1; i <= word.length; i++) {
        keywords.add(word.substring(0, i));
      }
    }

    for (int i = 1; i <= lower.length; i++) {
      keywords.add(lower.substring(0, i));
    }

    return keywords.toSet().toList();
  }

  static Future<void> updateEtaFromDriverLocation({required String driverId, required double driverLat, required double driverLng, double avgKmph = 30.0}) async {
    try {
      // DRIVER DOC
      final driverDoc = await FirebaseFirestore.instance.collection(CollectionName.driver).doc(driverId).get();
      if (!driverDoc.exists || driverDoc.data() == null) {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: driver doc not found for $driverId');
        }
        return;
      }
      final driverData = DriverUserModel.fromJson(driverDoc.data()!);
      final orderId = (driverData.activeOrderIds != null && driverData.activeOrderIds!.isNotEmpty) ? driverData.activeOrderIds!.first.toString() : '';
      if (orderId.isEmpty) {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: driver $driverId has no active orderId');
        }
        return;
      }

      // ORDER DOC
      final orderSnap = await FirebaseFirestore.instance.collection(CollectionName.orders).doc(orderId).get();
      if (!orderSnap.exists || orderSnap.data() == null) {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: order $orderId not found');
        }
        return;
      }

      final orderData = OrderModel.fromJson(orderSnap.data()!);

      final vendorLoc = orderData.vendorAddress?.location;
      final customerLoc = orderData.customerAddress?.location;

      if (vendorLoc == null || vendorLoc.latitude == null || vendorLoc.longitude == null) {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: vendor location missing for order $orderId');
        }
        return;
      }
      if (customerLoc == null || customerLoc.latitude == null || customerLoc.longitude == null) {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: customer location missing for order $orderId');
        }
        return;
      }

      final vendorLat = vendorLoc.latitude!.toDouble();
      final vendorLng = vendorLoc.longitude!.toDouble();
      final custLat = customerLoc.latitude!.toDouble();
      final custLng = customerLoc.longitude!.toDouble();

      final status = orderData.orderStatus;
      if (kDebugMode) {
        print('updateEtaFromDriverLocation: order=$orderId status=$status');
      }
      if (kDebugMode) {
        print('  driver=($driverLat, $driverLng), vendor=($vendorLat, $vendorLng), customer=($custLat, $custLng)');
      }

      // PREP MINUTES
      int prepMinutes = 0;
      if (orderData.estimatedDeliveryTime != null && orderData.estimatedDeliveryTime!.prepMinutes != null && orderData.estimatedDeliveryTime!.prepMinutes!.isNotEmpty) {
        prepMinutes = int.tryParse(orderData.estimatedDeliveryTime!.prepMinutes.toString()) ?? 0;
      } else {
        if (orderData.items != null && orderData.items!.isNotEmpty) {
          for (final item in orderData.items!) {
            final p = parsePreparationTime(item.preparationTime);
            if (p > prepMinutes) prepMinutes = p;
          }
        }
      }
      if (prepMinutes == 0) prepMinutes = 10;

      int driverToVendorMin = 0;
      int vendorToCustomerMin = 0;

      // BEFORE PICKUP
      if (status == OrderStatus.orderAccepted || status == OrderStatus.driverAssigned || status == OrderStatus.driverAccepted || status == OrderStatus.orderOnReady) {
        final d2vKm = haversineDistanceKm(driverLat, driverLng, vendorLat, vendorLng);
        driverToVendorMin = estimateMinutesByDistanceKm(d2vKm, avgKmph: avgKmph);
        if (driverToVendorMin == 0 && d2vKm > 0) driverToVendorMin = 1;

        final v2cKm = haversineDistanceKm(vendorLat, vendorLng, custLat, custLng);
        vendorToCustomerMin = estimateMinutesByDistanceKm(v2cKm, avgKmph: avgKmph);
        if (vendorToCustomerMin == 0 && v2cKm > 0) vendorToCustomerMin = 1;

        if (kDebugMode) {
          print('  BEFORE_PICKUP: d2vKm=$d2vKm → $driverToVendorMin min, v2cKm=$v2cKm → $vendorToCustomerMin min');
        }
      }
      // AFTER PICKUP
      else if (status == OrderStatus.driverPickup) {
        driverToVendorMin = 0;

        final d2cKm = haversineDistanceKm(driverLat, driverLng, custLat, custLng);
        vendorToCustomerMin = estimateMinutesByDistanceKm(d2cKm, avgKmph: avgKmph);
        if (vendorToCustomerMin == 0 && d2cKm > 0) vendorToCustomerMin = 1;

        if (kDebugMode) {
          print('  AFTER_PICKUP: d2cKm=$d2cKm → $vendorToCustomerMin min (driver→customer)');
        }
      } else {
        if (kDebugMode) {
          print('updateEtaFromDriverLocation: status $status not ETA-tracked for order $orderId');
        }
        return;
      }

      int total;
      if (status == OrderStatus.driverPickup) {
        total = vendorToCustomerMin;
      } else {
        total = prepMinutes + driverToVendorMin + vendorToCustomerMin;
      }

      final estimatedAt = DateTime.now().add(Duration(minutes: total));

      orderData.estimatedDeliveryTime ??= ETAModel();
      orderData.estimatedDeliveryTime!.prepMinutes = prepMinutes.toString();
      orderData.estimatedDeliveryTime!.driverToVendorMinutes = driverToVendorMin.toString();
      orderData.estimatedDeliveryTime!.vendorToCustomerMinutes = vendorToCustomerMin.toString();
      orderData.estimatedDeliveryTime!.totalMinutes = total.toString();
      orderData.estimatedDeliveryTime!.estimatedDeliveryAt = Timestamp.fromDate(estimatedAt);
      orderData.estimatedDeliveryTime!.lastUpdated = Timestamp.now();

      // ETA is display-only; order documents are server-managed.
      if (kDebugMode) {
        print('updateEtaFromDriverLocation: SAVE order=$orderId '
            'prep=$prepMinutes, d2v=$driverToVendorMin, v2c=$vendorToCustomerMin, total=$total');
      }
    } catch (e, st) {
      if (kDebugMode) {
        print('updateEtaFromDriverLocation error: $e\n$st');
      }
    }
  }

  static int parsePreparationTime(dynamic prep) {
    if (prep == null) return 0;
    final s = prep.toString().trim();
    final m = RegExp(r'\d+').firstMatch(s)?.group(0);
    if (m == null) return 0;
    return int.tryParse(m) ?? 0;
  }

  static double haversineDistanceKm(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180.0;
    final dLon = (lon2 - lon1) * pi / 180.0;
    final a = sin(dLat / 2) * sin(dLat / 2) + cos(lat1 * pi / 180.0) * cos(lat2 * pi / 180.0) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static int estimateMinutesByDistanceKm(double km, {double avgKmph = 30.0}) {
    if (km <= 0 || km.isNaN) return 0;
    final hours = km / avgKmph;
    return max(1, (hours * 60).round());
  }
}

class StatusDetails {
  final String text;
  final Color textColor;
  final Color backgroundColor;

  StatusDetails({required this.text, required this.textColor, required this.backgroundColor});
}
