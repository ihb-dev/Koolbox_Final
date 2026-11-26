// ignore_for_file: depend_on_referenced_packages, non_constant_identifier_names

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'dart:math' as math;
import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/wallet_transaction_model.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/extension/string_extensions.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/language_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/payment_method_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/order_status.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/utils/polyline_decoder.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:driver/app/models/admin_commission.dart';
import 'package:driver/app/models/currency_model.dart';
import 'package:driver/app/models/status_model.dart';
import 'package:driver/app/models/tax_model.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:driver/utils/preferences.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'dart:ui' as ui;

class Constant {
  static DriverUserModel? driverUserModel;
  static VendorModel? vendorModel;
  static CurrencyModel? currencyModel;
  static AdminCommission? adminCommissionDriver;
  static AdminCommission? adminCommissionVendor;
  static StatusModel? statusModel;

  static String mapAPIKey = "";
  static String googleLoginType = 'google';
  static String phoneLoginType = 'phone';
  static String appleLoginType = "apple";
  static String restaurant = 'restaurant';
  static String owner = 'owner';
  static String user = 'user';
  static String driver = 'driver';
  static String employee = 'employee';
  static String admin = 'admin';
  static String emailLoginType = 'email';
  static String? countryCode = '+91';
  static String provider = "Provider";
  static int totalCompleteBookingList = 0;
  static PaymentModel? paymentModel;
  static String? referralAmount = "0.0";
  static String minimumAmountToWithdrawal = "0";
  static String minimumAmountToDeposit = "100";
  static String minimumAmountToOrderAccept = "0";
  static String radius = "20";
  static String senderId = "";
  static String jsonFileURL = "";
  static String termsAndConditions = "";
  static String privacyPolicy = "";
  static String aboutApp = "";
  static String supportEmail = "";
  static String phoneNumber = "";
  static String notificationServerKey = "";
  static String clientIdForGoogleLogin = "";
  static RxString appName = "".obs;
  static String? appColor;
  static String appMinVersion = "1.0.0";
  static bool? isDriverDocumentVerification;
  static bool isLogin = false;
  static String driverLocationUpdate = "100";
  static String distanceType = "Km";
  static String secondsForOrderCancel = "60";
  static RxBool isDriverOnline = false.obs;
  static bool isDeliveryCharge = false;
  static bool? isSubscriptionEnable = false;
  static List<HelpReasonModel> helpSupportReason = [];
  static String adminRoleId = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";

  static String? selectedMap;
  static String? country;

  static const userPlaceHolder1 =
      'https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/placeholderImages%2Fuser-placeholder.jpeg?alt=media&token=34a73d67-ba1d-4fe4-a29f-271d3e3ca115';

  static const userPlaceHolder = 'assets/images/user_placeholder.png';
  static const placeLogo = 'assets/images/place_logo.png';
  static const userProfileUrl =
      'https://s3-alpha-sig.figma.com/img/20d5/da6d/b190e6e3976b2e61bb6266d015024d1e?Expires=1731888000&Key-Pair-Id=APKAQ4GOSFWCVNEHN3O4&Signature=SX4deLi0xrmRyzogAhwim9YFeqJgG6VAkJFpQikP1INNWLqPxtTuWYn9QxR2izi8fac653gXC9cvq6WMaKFpn0l2kJn2hVUl-hllV8dT0mxoQ9QW~ScMr3-q4gdgSkTdG2kajM819HPwfcHWPckZ5BCSDog9ahOBdnkSJj~9VgNQtIkK1jOX0HfT527rnCCYBUXmFDHb1Dcx1nCyxFVSYhpaKiuFgfbrxKXkPlzAk6dphr-XXdUSdbBfdzAMwednEBStu9olh7jcMJbKSJrEpyLmJ4Qv7dpBNhM48J2l-vD1C1zZXpajDaQPdB0J7McldtN0xOoNJaCBNU~QZ8KO-w__';

  static const demo = 'https://c8.alamy.com/comp/M4KDT8/handsome-indian-carpenter-or-wood-driver-in-action-isolated-over-white-M4KDT8.jpg';

  static OwnerModel? ownerModel;

  static String getUuid() {
    try {
      return const Uuid().v4();
    } catch (e, stack) {
      developer.log("Error in getUuid", error: e, stackTrace: stack);
      return '';
    }
  }

  static const String ticketPending = "pending";
  static const String ticketActive = "active";
  static const String ticketComplete = "complete";

  String getStatusText(String? status) {
    switch (status) {
      case Constant.ticketPending:
        return "Pending".tr;
      case Constant.ticketActive:
        return "Active".tr;
      case Constant.ticketComplete:
        return "Completed".tr;
      default:
        return "Unknown";
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case Constant.ticketPending:
        return AppThemeData.pending400;
      case Constant.ticketActive:
        return AppThemeData.info300;
      case Constant.ticketComplete:
        return AppThemeData.success300;
      default:
        return AppThemeData.grey500;
    }
  }

  Color getStatusContainerColor(String? status, bool isDark) {
    switch (status) {
      case Constant.ticketPending:
        return isDark ? AppThemeData.pending600.withOpacity(0.35) : AppThemeData.pending50;
      case Constant.ticketActive:
        return isDark ? AppThemeData.info600.withOpacity(0.35) : AppThemeData.info50;
      case Constant.ticketComplete:
        return isDark ? AppThemeData.success600.withOpacity(0.35) : AppThemeData.success50;
      default:
        return isDark ? AppThemeData.grey800 : AppThemeData.grey200;
    }
  }

  bool hasValidUrlChat(String value) {
    String pattern = r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
    RegExp regExp = RegExp(pattern);
    if (value.isEmpty) {
      return false;
    } else if (!regExp.hasMatch(value)) {
      return false;
    }
    return true;
  }

  static Future<List<String>> uploadChatImage(List<String> images) async {
    var imageUrls = await Future.wait(
        images.map((image) => uploadUserImageToFireStorage(File(image), "helpSupportImages/${FireStoreUtils.getCurrentUid()}", File(image).path.split("/").last)));
    return imageUrls;
  }

  // static Future<String> uploadUserImageToFireStorage(File image, String filePath, String fileName) async {
  //   Reference upload = FirebaseStorage.instance.ref().child('$filePath/$fileName');
  //   UploadTask uploadTask = upload.putFile(image);
  //   var downloadUrl = await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
  //   return downloadUrl.toString();
  // }

  static Widget loader() {
    try {
      return Center(
        child: CircularProgressIndicator(color: AppThemeData.primary300),
      );
    } catch (e, stack) {
      developer.log("Error in loader", error: e, stackTrace: stack);
      return Center(
        child: TextCustom(title: 'Something went wrong'),
      );
    }
  }

  static String getReferralCode(String firstTwoChar) {
    var rng = math.Random();
    return firstTwoChar + (rng.nextInt(9000) + 1000).toString();
  }

  static int getRandomNumber() {
    try {
      var rng = Random();
      var code = rng.nextInt(900000) + 100000;
      return code;
    } catch (e, stack) {
      developer.log("Error in getRandomNumber", error: e, stackTrace: stack);
      return 100000;
    }
  }

  static String calculateReview({required String? reviewCount, required String? reviewSum}) {
    try {
      if (reviewCount == "0.0" && reviewSum == "0.0") {
        return "0.0";
      }
      double count = double.parse(reviewCount ?? "0");
      double sum = double.parse(reviewSum ?? "0");

      if (count == 0) return "0.0";

      return (sum / count).toStringAsFixed(1);
    } catch (e, stack) {
      developer.log("Error in calculateReview", error: e, stackTrace: stack);
      return "0.0";
    }
  }

  static String? validateEmail(String? value) {
    try {
      String pattern = r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
      RegExp regExp = RegExp(pattern);

      if (value == null || value.isEmpty) {
        return "Email is Required";
      } else if (!regExp.hasMatch(value)) {
        return "Invalid Email";
      } else {
        return null;
      }
    } catch (e, stack) {
      developer.log("Error in validateEmail", error: e, stackTrace: stack);
      return "Invalid Email";
    }
  }

  static String? validatePassword(String? value) {
    try {
      if (value == null || value.isEmpty || value.length < 6) {
        return "Minimum password length should be 6".tr;
      } else {
        return null;
      }
    } catch (e, stack) {
      developer.log("Error in validatePassword", error: e, stackTrace: stack);
      return "Invalid password".tr;
    }
  }

  static Widget showEmptyView(BuildContext context, {required String message}) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);
      return Center(
        child: TextCustom(
          title: message,
          fontSize: 18,
          color: themeChange.isDarkTheme() ? AppThemeData.gallery200 : AppThemeData.gallery800,
        ),
      );
    } catch (e) {
      return const Center(
        child: TextCustom(title: "Something went wrong", fontSize: 18, color: Colors.grey),
      );
    }
  }

  static Future<String> uploadUserImageToFireStorage(File image, String filePath, String fileName) async {
    try {
      Reference upload = FirebaseStorage.instance.ref().child('$filePath/$fileName');
      UploadTask uploadTask = upload.putFile(image);
      var downloadUrl = await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
      return downloadUrl.toString();
    } catch (e, stack) {
      developer.log("Error in uploadUserImageToFireStorage", error: e, stackTrace: stack);
      return '';
    }
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    try {
      ByteData data = await rootBundle.load(path);
      ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: width,
      );
      ui.FrameInfo fi = await codec.getNextFrame();
      return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    } catch (e, stack) {
      developer.log("Error in getBytesFromAsset", error: e, stackTrace: stack);
      rethrow;
    }
  }

  static Future<List<String>> uploadServiceImage(List<String> images) async {
    List<String> imageUrls = [];
    try {
      imageUrls = await Future.wait(
        images.map(
          (image) => uploadUserImageToFireStorage(
            File(image),
            "serviceImages/${FireStoreUtils.getCurrentUid()}",
            File(image).path.split("/").last,
          ),
        ),
      );
    } catch (e, stack) {
      developer.log("Error in uploadServiceImage", error: e, stackTrace: stack);
    }
    return imageUrls;
  }

  static String fullNameString(String? firstName, String? lastName) {
    try {
      return '${firstName ?? ''} ${lastName ?? ''}'.trim();
    } catch (e, stack) {
      developer.log("Error Full Name", error: e, stackTrace: stack);
      return '';
    }
  }

  static String maskMobileNumber({String? mobileNumber, String? countryCode}) {
    try {
      if (mobileNumber == null || countryCode == null) {
        return "";
      }

      if (mobileNumber.length < 4) {
        return "$countryCode ${'*' * mobileNumber.length}";
      }

      String firstTwoDigits = mobileNumber.substring(0, 2);
      String lastTwoDigits = mobileNumber.substring(mobileNumber.length - 2);
      String maskedNumber = firstTwoDigits + 'x' * (mobileNumber.length - 4) + lastTwoDigits;

      return "$countryCode $maskedNumber";
    } catch (e, stack) {
      developer.log("Error in maskMobileNumber", error: e, stackTrace: stack);
      return "";
    }
  }

  static bool hasValidUrl(String value) {
    try {
      if (value.isEmpty) return false;

      String pattern = r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&:/~+#-]*[\w@?^=%&/~+#-])?';
      RegExp regExp = RegExp(pattern);

      return regExp.hasMatch(value);
    } catch (e, stack) {
      developer.log("Error in hasValidUrl", error: e, stackTrace: stack);
      return false;
    }
  }

  static Color getRatingBarColor(int rating) {
    try {
      if (rating == 1 || rating == 2) {
        return AppThemeData.ratingBarColor;
      } else if (rating == 3) {
        return const Color(0xFFff6200);
      } else if (rating == 4 || rating == 5) {
        return const Color(0xFF73CB92);
      } else {
        return AppThemeData.ratingBarColor;
      }
    } catch (e, stack) {
      developer.log("Error in getRatingBarColor", error: e, stackTrace: stack);
      return AppThemeData.ratingBarColor;
    }
  }

  static String amountShow({required String? amount}) {
    try {
      double parsedAmount = double.parse(amount ?? "0.0");
      int decimalDigits = Constant.currencyModel?.decimalDigits ?? 2;
      String symbol = Constant.currencyModel?.symbol ?? '';
      bool symbolAtRight = Constant.currencyModel?.symbolAtRight ?? false;

      String formattedAmount = parsedAmount.toStringAsFixed(decimalDigits);

      return symbolAtRight ? "$formattedAmount $symbol" : "$symbol$formattedAmount";
    } catch (e, stack) {
      developer.log("Error in amountShow", error: e, stackTrace: stack);
      return "";
    }
  }

  static double calculateTax({String? amount, TaxModel? taxModel}) {
    double taxAmount = 0.0;

    try {
      if (taxModel != null && taxModel.active == true) {
        if (taxModel.isFix == true) {
          taxAmount = double.parse(taxModel.value.toString());
        } else {
          double parsedAmount = double.parse(amount ?? "0.0");
          double taxRate = double.parse(taxModel.value?.toString() ?? "0.0");
          taxAmount = (parsedAmount * taxRate) / 100;
        }
      }
    } catch (e, stack) {
      developer.log("Error in calculateTax", error: e, stackTrace: stack);
    }

    return taxAmount;
  }

  static String calculateDistance(double startLatitude, double startLongitude, double endLatitude, double endLongitude) {
    try {
      double distanceInMeters = Geolocator.distanceBetween(startLatitude, startLongitude, endLatitude, endLongitude);
      if (distanceType.toLowerCase() == "miles") {
        // meters → miles
        double distanceInMiles = distanceInMeters / 1609.34;
        return distanceInMiles.toStringAsFixed(2);
      } else {
        // meters → km
        double distanceInKm = distanceInMeters / 1000;
        return distanceInKm.toStringAsFixed(2);
      }
    } catch (e, stack) {
      developer.log("Error in calculateDistance ", error: e, stackTrace: stack);
      return "0.00";
    }
  }

  static double calculateAdminCommission({
    String? amount,
    AdminCommission? adminCommission,
  }) {
    double commissionAmount = 0.0;
    try {
      if (adminCommission != null && adminCommission.active == true) {
        if (adminCommission.isFix == true) {
          commissionAmount = double.parse(adminCommission.value.toString());
        } else {
          double parsedAmount = double.parse(amount ?? "0.0");
          double commissionRate = double.parse(adminCommission.value?.toString() ?? "0.0");
          commissionAmount = (parsedAmount * commissionRate) / 100;
        }
      }
    } catch (e, stack) {
      developer.log("Error in calculateAdminCommission", error: e, stackTrace: stack);
    }

    return commissionAmount;
  }

  static String showId(String id) {
    try {
      return '#${id.substring(0, 4)}';
    } catch (e, stack) {
      developer.log("Error in showId", error: e, stackTrace: stack);
      return '#0000';
    }
  }

  static String timestampToDate(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('dd MMMM yyyy').format(dateTime);
    } catch (e, stack) {
      developer.log("Error in timestampToDate", error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToTime(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('HH:mm aa').format(dateTime);
    } catch (e, stack) {
      developer.log("Error in timestampToTime", error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToDateTime(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('dd MMMM yyyy \'at\' hh:mm a').format(dateTime);
    } catch (e, stack) {
      developer.log("Error in timestampToDateTime", error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToTime12Hour(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat.jm().format(dateTime);
    } catch (e, stack) {
      developer.log("Error in timestampToTime12Hour", error: e, stackTrace: stack);
      return '';
    }
  }

  Future<void> commonLaunchUrl(String url, {LaunchMode launchMode = LaunchMode.inAppWebView}) async {
    try {
      await launchUrl(Uri.parse(url), mode: launchMode);
    } catch (e, stack) {
      developer.log("Error in commonLaunchUrl", error: e, stackTrace: stack);
      ShowToastDialog.showToast('Invalid URL: $url');
    }
  }

  static double calculateFinalAmount(OrderModel bookingModel) {
    try {
      double deliveryCharge = double.parse(bookingModel.deliveryCharge ?? '0.0');
      double platformFee = double.tryParse(bookingModel.platFormFee ?? '0.0') ?? 0.0;
      double deliveryTip = double.parse(bookingModel.deliveryTip ?? '0.0');
      double packagingFee = double.parse(bookingModel.packagingFee ?? '0.0');

      final double subTotal = double.tryParse(bookingModel.subTotal ?? '0') ?? 0.0;
      final double discount = double.tryParse(bookingModel.discount?.toString() ?? '0') ?? 0.0;

      double taxAmount = 0.0;
      if (bookingModel.taxMode == 'product_wise') {
        for (final item in (bookingModel.items ?? [])) {
          final taxes = item.taxes;
          if (taxes == null || taxes.isEmpty) continue;
          final base = item.totalAmount ?? 0.0;
          for (final t in taxes) {
            final rate = double.tryParse(t.value ?? '0') ?? 0.0;
            taxAmount += t.isFix == true ? rate : (base * rate / 100);
          }
        }
      } else {
        for (var element in (bookingModel.taxList ?? [])) {
          taxAmount += Constant.calculateTax(
            amount: (subTotal - discount).toString(),
            taxModel: element,
          );
        }
      }

      double deliveryTaxAmount = 0.0;
      if (bookingModel.deliveryCharge != null && bookingModel.deliveryCharge != "0" && bookingModel.deliveryCharge != "0.0") {
        for (var element in (bookingModel.deliveryTaxList ?? [])) {
          deliveryTaxAmount += Constant.calculateTax(
            amount: deliveryCharge.toString(),
            taxModel: element,
          );
        }
      }

      double packagingTaxAmount = 0.0;
      if (bookingModel.packagingFee != null && bookingModel.packagingFee != "0" && bookingModel.packagingFee != "0.0") {
        for (var element in (bookingModel.packagingTaxList ?? [])) {
          packagingTaxAmount += Constant.calculateTax(
            amount: packagingFee.toString(),
            taxModel: element,
          );
        }
      }

      double finalAmount = (subTotal - discount) + taxAmount + deliveryCharge + deliveryTaxAmount + packagingFee + packagingTaxAmount + platformFee + deliveryTip;

      return double.parse(
        finalAmount.toStringAsFixed(Constant.currencyModel!.decimalDigits!),
      );
    } catch (e) {
      developer.log(
        'Error calculating final amount: ',
        error: e,
      );
      return 0.0;
    }
  }

  void launchCall(String? url) {
    try {
      if (url.validate().isNotEmpty) {
        final telUrl = Platform.isIOS ? 'tel://${url!}' : 'tel:${url!}';
        commonLaunchUrl(telUrl, launchMode: LaunchMode.externalApplication);
      } else {
        ShowToastDialog.showToast('Phone number is empty or invalid.');
      }
    } catch (e, stack) {
      developer.log("Error in launchCall", error: e, stackTrace: stack);
      ShowToastDialog.showToast('Unable to initiate the call.');
    }
  }

  void launchMail(String? url) {
    try {
      if (url.validate().isNotEmpty) {
        commonLaunchUrl('mailto:${url!}', launchMode: LaunchMode.externalApplication);
      } else {
        ShowToastDialog.showToast('Email address is empty or invalid.');
      }
    } catch (e, stack) {
      developer.log("Error in launchMail", error: e, stackTrace: stack);
      ShowToastDialog.showToast('Unable to open the mail app.');
    }
  }

  static LanguageModel getLanguage() {
    try {
      final String user = Preferences.getString(Preferences.languageCodeKey);
      Map<String, dynamic> userMap = jsonDecode(user);
      return LanguageModel.fromJson(userMap);
    } catch (e, stack) {
      developer.log("Error in getLanguage", error: e, stackTrace: stack);
      return LanguageModel();
    }
  }

  static String timeAgo(Timestamp timestamp) {
    try {
      Duration diff = DateTime.now().difference(timestamp.toDate());
      if (diff.inDays > 365) {
        int years = (diff.inDays / 365).floor();
        return "$years ${years == 1 ? "year" : "years"} ago";
      }
      if (diff.inDays > 30) {
        int months = (diff.inDays / 30).floor();
        return "$months ${months == 1 ? "month" : "months"} ago";
      }
      if (diff.inDays > 7) {
        int weeks = (diff.inDays / 7).floor();
        return "$weeks ${weeks == 1 ? "week" : "weeks"} ago";
      }
      if (diff.inDays > 0) {
        return "${diff.inDays} ${diff.inDays == 1 ? "day" : "days"} ago";
      }
      if (diff.inHours > 0) {
        return "${diff.inHours} ${diff.inHours == 1 ? "hour" : "hours"} ago";
      }
      if (diff.inMinutes > 0) {
        return "${diff.inMinutes} min ago";
      }
      return "just now";
    } catch (e, stack) {
      developer.log("Error in timeAgo", error: e, stackTrace: stack);
      return "unknown time";
    }
  }

  static InputDecoration DefaultInputDecoration(BuildContext context) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);
      bool isDark = themeChange.isDarkTheme();

      return InputDecoration(
        iconColor: AppThemeData.primary500,
        isDense: true,
        filled: true,
        fillColor: isDark ? AppThemeData.grey1000 : AppThemeData.grey50,
        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: isDark ? AppThemeData.grey900 : AppThemeData.grey50,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: isDark ? AppThemeData.grey900 : AppThemeData.grey50,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: isDark ? AppThemeData.grey900 : AppThemeData.grey50,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: isDark ? AppThemeData.grey900 : AppThemeData.grey50,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: isDark ? AppThemeData.grey900 : AppThemeData.grey50,
          ),
        ),
        hintText: "Select time",
        hintStyle: TextStyle(
          fontSize: 16,
          color: isDark ? AppThemeData.grey50 : AppThemeData.grey900,
          fontWeight: FontWeight.w500,
        ),
      );
    } catch (e, stack) {
      developer.log("Error in DefaultInputDecoration", error: e, stackTrace: stack);
      return const InputDecoration(
        hintText: "Select time",
        border: OutlineInputBorder(),
      );
    }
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

  static int parsePreparationTime(dynamic prep) {
    if (prep == null) return 0;
    final s = prep.toString().trim();
    final m = RegExp(r'\d+').firstMatch(s)?.group(0);
    if (m == null) return 0;
    return int.tryParse(m) ?? 0;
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

      await FireStoreUtils.updateOrder(orderData);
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

  static Future<bool> isPermissionApplied() async {
    try {
      loc.Location location = loc.Location();
      loc.PermissionStatus permissionStatus = await location.hasPermission();
      bool serviceEnabled = await location.serviceEnabled();

      print("Permission Status: $permissionStatus, Service Enabled: $serviceEnabled");

      if ((permissionStatus == loc.PermissionStatus.granted || permissionStatus == loc.PermissionStatus.grantedLimited) && serviceEnabled) {
        // Permission granted and service enabled
        return true;
      }

      // Permission denied forever
      else if (permissionStatus == loc.PermissionStatus.deniedForever) {
        ShowToastDialog.showToast(
          "Location permission is permanently denied. Please enable it from app settings.".tr,
        );
        return false;
      }

      // Permission denied but not forever
      else if (permissionStatus == loc.PermissionStatus.denied) {
        ShowToastDialog.showToast(
          "Location permission denied. Please allow access to continue.".tr,
        );
        return false;
      }

      // Location service disabled
      else if (!serviceEnabled) {
        ShowToastDialog.showToast(
          "Location services are turned off. Please enable GPS to continue.".tr,
        );
        return false;
      }

      return false;
    } catch (e) {
      // Catch any unexpected error
      ShowToastDialog.showToast(
        "An error occurred while checking permissions. Please try again.".tr,
      );
      return false;
    }
  }

  static Future<bool> isLocationServiceEnabled() async {
    loc.Location location = loc.Location();
    return await location.serviceEnabled();
  }

  static Future<bool> requestStoragePermission() async {
    var status = await Permission.storage.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      status = await Permission.storage.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      ShowToastDialog.showToast("Please enable storage permission from settings".tr);
      await openAppSettings();
      return false;
    }

    return false;
  }

  static Future<List<LatLng>> fetchGoogleRoute(PointLatLng origin, PointLatLng destination, bool forceReroute, {List<PointLatLng> waypoints = const []}) async {
    final url = Uri.parse(
      "https://routes.googleapis.com/directions/v2:computeRoutes",
    );

    /// Convert waypoints to intermediates format
    final intermediates = waypoints.map((point) {
      return {
        "location": {
          "latLng": {
            "latitude": point.latitude,
            "longitude": point.longitude,
          }
        }
      };
    }).toList();

    final response = await http.post(url,
        headers: {
          "Content-Type": "application/json",
          "X-Goog-Api-Key": Constant.mapAPIKey,
          "X-Goog-FieldMask": "routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline",
        },
        body: jsonEncode({
          "origin": {
            "location": {
              "latLng": {
                "latitude": origin.latitude,
                "longitude": origin.longitude,
              }
            }
          },
          "destination": {
            "location": {
              "latLng": {
                "latitude": destination.latitude,
                "longitude": destination.longitude,
              }
            }
          },

          if (intermediates.isNotEmpty) "intermediates": intermediates,

          "travelMode": "DRIVE",
          // 🔥 BEST TRAFFIC MODE
          "routingPreference": forceReroute ? "TRAFFIC_AWARE" : "TRAFFIC_UNAWARE",

          // 🔥 REQUIRED FOR SMART ETA
          "departureTime": DateTime.now().add(Duration(seconds: 10)).toUtc().toIso8601String(), // 🔥 Choose based on your use case
          "polylineQuality": "HIGH_QUALITY",
          "computeAlternativeRoutes": false
        }));

    print("API CALL ==> ${response.statusCode}");
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['routes'] != null && data['routes'].isNotEmpty) {
        final encodedPolyline = data['routes'][0]['polyline']['encodedPolyline'];

        final decoded = decodePolyline(encodedPolyline);

        return decoded.map((p) => LatLng(p.latitude, p.longitude)).toList();
      }
    } else {
      developer.log("Route API Error: ${response.body}");
    }

    return [];
  }

  static List<PointLatLng> decodePolyline(String encodedString) {
    return PolylineDecoder.run(encodedString);
  }

  /// Credits reward points to the customer when an order is marked
  /// complete by the driver. No-op when the reward system is disabled,
  /// the order total is below the configured minimum, or points have
  /// already been awarded for this order.
  ///
  /// MUTATES [orderModel].pointsAwarded so the next updateOrder write
  /// persists the flag and prevents double-credit on retry.
  static Future<void> awardRewardPointsIfEligible(OrderModel orderModel) async {
    try {
      if (orderModel.pointsAwarded == true) {
        developer.log("Reward: already awarded for order ${orderModel.id}, skipping.");
        return;
      }
      if (orderModel.customerId == null || orderModel.customerId!.isEmpty) return;

      final setting = await FireStoreUtils.getRewardSetting();
      if (setting == null) {
        developer.log("Reward: no reward_setting doc, skipping.");
        return;
      }
      if (setting.isActive != true) {
        developer.log("Reward: system inactive, skipping.");
        return;
      }

      final points = setting.pointsPerOrderInt;
      if (points <= 0) {
        developer.log("Reward: pointsPerOrder is 0, skipping.");
        return;
      }

      final orderTotal = double.tryParse(orderModel.totalAmount ?? '0') ?? 0.0;
      if (orderTotal < setting.minOrderAmountDouble) {
        developer.log("Reward: order total $orderTotal < min ${setting.minOrderAmountDouble}, skipping.");
        return;
      }

      final ok = await FireStoreUtils.creditCustomerRewardPoints(
        customerId: orderModel.customerId!,
        points: points,
        orderId: orderModel.id ?? '',
      );
      if (ok) {
        orderModel.pointsAwarded = true;
        developer.log("Reward: credited $points points to ${orderModel.customerId} for order ${orderModel.id}");
      }
    } catch (e, s) {
      developer.log("Reward: award failed", error: e, stackTrace: s);
    }
  }

  static Future<void> addPaymentInWallet(OrderModel orderModel, OwnerModel ownerModel, DriverUserModel driverModel, CustomerUserModel userModel) async {
    developer.log("addPaymentInWallet called");

    double orderSubTotalAmount = double.parse(orderModel.subTotal!);
    double restaurantTaxAmount = 0.0;
    double packagingFee = double.tryParse(orderModel.packagingFee ?? "0") ?? 0;
    double platformFee = double.tryParse(orderModel.platFormFee ?? "0") ?? 0;
    double packagingTaxAmount = 0.0;
    double discountAmount = 0;

    double deliveryCharge = double.parse(orderModel.deliveryCharge!);
    double deliveryTip = double.tryParse(orderModel.deliveryTip ?? "0") ?? 0;
    double deliveryTaxAmount = 0.0;

    if (orderModel.coupon != null && orderModel.coupon!.isVendorOffer == true) {
      discountAmount = double.tryParse(orderModel.discount ?? "0") ?? 0;
    }

    // Restaurant tax:
    //  • order_wise (legacy) — iterate order.taxList, each tax applied to
    //    the full subtotal.
    //  • product_wise — per-item taxes on order.items[].taxes; sum each
    //    tax's amount against that item's totalAmount.
    if (orderModel.taxMode == 'product_wise') {
      for (final item in (orderModel.items ?? [])) {
        final taxes = item.taxes;
        if (taxes == null || taxes.isEmpty) continue;
        final base = item.totalAmount ?? 0.0;
        for (final t in taxes) {
          final rate = double.tryParse(t.value ?? '0') ?? 0.0;
          restaurantTaxAmount += t.isFix == true ? rate : (base * rate / 100);
        }
      }
    } else {
      for (var taxModel in (orderModel.taxList ?? [])) {
        restaurantTaxAmount += double.parse(Constant.calculateTax(amount: orderSubTotalAmount.toString(), taxModel: taxModel).toString());
      }
    }

    if (Constant.isDeliveryCharge == true && deliveryCharge > 0 && orderModel.deliveryTaxList != null) {
      for (var taxModel in orderModel.deliveryTaxList!) {
        deliveryTaxAmount += double.tryParse(Constant.calculateTax(amount: deliveryCharge.toString(), taxModel: taxModel).toString()) ?? 0.0;
      }
    } else {
      deliveryTaxAmount = 0.0;
    }

    if (orderModel.packagingFee != null && orderModel.packagingFee != "0.0" && orderModel.packagingFee != "0") {
      for (var taxModel in orderModel.packagingTaxList!) {
        packagingTaxAmount += double.parse(Constant.calculateTax(amount: packagingFee.toString(), taxModel: taxModel).toString());
      }
    }

    double ownerWalletTopAmount = (orderSubTotalAmount - discountAmount) + restaurantTaxAmount + packagingFee + packagingTaxAmount;

    // Owner Amount
    await FireStoreUtils.setWalletTransaction(
      WalletTransactionModel(
        id: Constant.getUuid(),
        amount: ownerWalletTopAmount.toStringAsFixed(2),
        createdDate: Timestamp.now(),
        paymentType: orderModel.paymentType,
        transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: ownerModel.id,
        isCredit: true,
        type: Constant.owner,
        note: "Order Amount Credited".tr,
      ),
    );

    await FireStoreUtils.updateOwnerWallet(amount: ownerWalletTopAmount.toStringAsFixed(2), ownerID: ownerModel.id.toString());

    /// --- ADMIN COMMISSION AMOUNT ---
    bool isApplyAdminCommission = false;
    if (Constant.isSubscriptionEnable == true) {
      bool mainCommission = orderModel.adminCommissionVendor?.active ?? false;
      bool planCommission = ownerModel.subscriptionPlan?.isAdminCommissionDeduct ?? false;

      isApplyAdminCommission = mainCommission && planCommission;
    } else {
      isApplyAdminCommission = orderModel.adminCommissionVendor?.active ?? false;
    }
    if (isApplyAdminCommission) {
      // Admin Commission
      double vendorCommission = Constant.calculateAdminCommission(
        amount: (orderSubTotalAmount - discountAmount).toStringAsFixed(2),
        adminCommission: orderModel.adminCommissionVendor,
      );
      await FireStoreUtils.setWalletTransaction(
        WalletTransactionModel(
          id: Constant.getUuid(),
          amount: vendorCommission.toString(),
          createdDate: Timestamp.now(),
          paymentType: orderModel.paymentType,
          transactionId: orderModel.transactionPaymentId,
          userId: ownerModel.id,
          isCredit: false,
          type: Constant.owner,
          note: "Admin Commission Debited".tr,
        ),
      );
      await FireStoreUtils.updateOwnerWallet(amount: "-${vendorCommission.toString()}", ownerID: ownerModel.id.toString());
    }

    if (orderModel.paymentType == "Cash on Delivery") {
      // Driver tips
      if (orderModel.deliveryTip != null && orderModel.deliveryTip!.isNotEmpty && orderModel.deliveryTip != '0.0' && orderModel.deliveryTip != '0') {
        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: deliveryTip.toString(),
            createdDate: Timestamp.now(),
            paymentType: orderModel.paymentType,
            transactionId: orderModel.transactionPaymentId,
            userId: FireStoreUtils.getCurrentUid(),
            isCredit: true,
            type: Constant.driver,
            note: "Delivery Tip".tr,
          ),
        );
      }

      await FireStoreUtils.updateDriverWalletDebited(
        amount: deliveryTip.toString(),
        driverID: driverModel.driverId.toString(),
      );

      // Driver Commission Deduction
      if (orderModel.adminCommissionDriver != null && orderModel.adminCommissionDriver!.active == true) {
        double driverCommission = Constant.calculateAdminCommission(amount: orderModel.deliveryCharge.toString(), adminCommission: orderModel.adminCommissionDriver);

        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: driverCommission.toString(),
            createdDate: Timestamp.now(),
            paymentType: orderModel.paymentType,
            transactionId: orderModel.transactionPaymentId,
            userId: driverModel.driverId,
            isCredit: false,
            type: Constant.driver,
            note: "Admin Commission Debited".tr,
          ),
        );

        await FireStoreUtils.updateDriverWalletDebited(amount: "-${driverCommission.toString()}", driverID: driverModel.driverId.toString());
      }
      // Order Amount Deduction from Driver Wallet order is COD
      await FireStoreUtils.setWalletTransaction(
        WalletTransactionModel(
          id: Constant.getUuid(),
          amount: (ownerWalletTopAmount + platformFee).toStringAsFixed(2),
          createdDate: Timestamp.now(),
          paymentType: orderModel.paymentType,
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: FireStoreUtils.getCurrentUid(),
          isCredit: false,
          type: Constant.driver,
          note: "Order Amount Debited".tr,
        ),
      );

      await FireStoreUtils.updateDriverWalletDebited(amount: "-${(ownerWalletTopAmount + platformFee).toString()}", driverID: driverModel.driverId.toString());
    } else {
      // Driver amount
      if (Constant.isDeliveryCharge == true && deliveryCharge > 0 && orderModel.deliveryTaxList != null) {
        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: (deliveryCharge + deliveryTaxAmount).toString(),
            createdDate: Timestamp.now(),
            paymentType: orderModel.paymentType,
            transactionId: orderModel.transactionPaymentId,
            userId: FireStoreUtils.getCurrentUid(),
            isCredit: true,
            type: Constant.driver,
            note: "Delivery Charge".tr,
          ),
        );
      }

      await FireStoreUtils.updateDriverWalletDebited(amount: (deliveryCharge + deliveryTaxAmount).toString(), driverID: driverModel.driverId.toString());

      // Driver tips
      if (orderModel.deliveryTip != null && orderModel.deliveryTip!.isNotEmpty && orderModel.deliveryTip != '0.0' && orderModel.deliveryTip != '0') {
        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: deliveryTip.toString(),
            createdDate: Timestamp.now(),
            paymentType: orderModel.paymentType,
            transactionId: orderModel.transactionPaymentId,
            userId: FireStoreUtils.getCurrentUid(),
            isCredit: true,
            type: Constant.driver,
            note: "Delivery Tip".tr,
          ),
        );

        await FireStoreUtils.updateDriverWalletDebited(amount: deliveryTip.toString(), driverID: driverModel.driverId.toString());
      }

      // Driver Commission Deduction
      if (orderModel.adminCommissionDriver != null && orderModel.adminCommissionDriver!.active == true) {
        double driverCommission = Constant.calculateAdminCommission(amount: orderModel.deliveryCharge.toString(), adminCommission: orderModel.adminCommissionDriver);

        await FireStoreUtils.setWalletTransaction(
          WalletTransactionModel(
            id: Constant.getUuid(),
            amount: driverCommission.toString(),
            createdDate: Timestamp.now(),
            paymentType: orderModel.paymentType,
            transactionId: orderModel.transactionPaymentId,
            userId: driverModel.driverId,
            isCredit: false,
            type: Constant.driver,
            note: "Admin Commission Debited".tr,
          ),
        );

        await FireStoreUtils.updateDriverWalletDebited(amount: "-${driverCommission.toString()}", driverID: driverModel.driverId.toString());
      }
    }

    SendNotification.sendOneNotification(
      isPayment: orderModel.paymentStatus ?? false,
      isSaveNotification: true,
      token: userModel.fcmToken.toString(),
      title: 'Order delivered successfully 📦'.tr,
      body: 'Your order#${orderModel.id.toString().substring(0, 4)} Delivered Successfully.',
      payload: {"orderId": orderModel.id, "senderId": FireStoreUtils.getCurrentUid(), "customerId": userModel.id, 'type': 'order', 'userType': Constant.user},
      isNewOrder: false,
    );

    SendNotification.sendOneNotification(
      isPayment: orderModel.paymentStatus ?? false,
      isSaveNotification: true,
      token: ownerModel.fcmToken.toString(),
      title: 'Order delivered successfully 📦'.tr,
      body: 'Order delivered successfully and check your wallet order#${orderModel.id.toString().substring(0, 4)}',
      payload: {"orderId": orderModel.id, "senderId": FireStoreUtils.getCurrentUid(), "ownerId": ownerModel.id.toString(), 'type': 'order', 'userType': Constant.restaurant},
      isNewOrder: false,
    );

    SendNotification.sendOneNotification(
      isPayment: orderModel.paymentStatus ?? false,
      isSaveNotification: true,
      token: driverModel.fcmToken.toString(),
      title: 'Order delivered successfully 📦'.tr,
      body: 'The order has been successfully delivered to the customer. Great job!',
      payload: {"orderId": orderModel.id, "senderId": FireStoreUtils.getCurrentUid(), "driverId": driverModel.driverId, 'type': 'order', 'userType': Constant.driver},
      isNewOrder: false,
    );
  }
}
