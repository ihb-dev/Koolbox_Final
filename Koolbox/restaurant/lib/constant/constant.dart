// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'dart:math' as math;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/aI_setting_model.dart';
import 'package:restaurant/app/models/admin_commission.dart';
import 'package:restaurant/app/models/currency_model.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/app/models/language_model.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/models/payment_method_model.dart';
import 'package:restaurant/app/models/platform_fee_setting_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/models/vendor_model.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:restaurant/utils/preferences.dart';
import 'package:uuid/uuid.dart';

import '../app/models/order_model.dart';
import '../app/widget/text_widget.dart';

class Constant {
  static OwnerModel? ownerModel;
  static VendorModel? vendorModel;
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
  static AdminCommission? adminCommission;
  static PlatFormFeeSettingModel? platFormFeeSettingModel;
  static AISettingModel? aiSetting;
  static PaymentModel? paymentModel;

  static String googleLoginType = 'google';
  static String phoneLoginType = 'phone';
  static String appleLoginType = 'apple';
  static String emailLoginType = 'email';
  static String restaurant = 'restaurant';
  static String admin = 'admin';
  static String owner = 'owner';
  static String user = 'user';
  static String driver = 'driver';
  static String employee = 'employee';
  static RxString appName = "".obs;
  static String? countryCode = '+91';
  static String? appColor;
  static String appMinVersion = "1.0.0";
  static String? selectedMap;
  static String? referralAmount = "0.0";
  static String minimumAmountToWithdrawal = "0";
  static String minimumAmountToDeposit = "100";
  static String radius = "0";
  static String googleMapKey = "";
  static String clientIdForGoogleLogin = "";
  static String termsAndConditions = "";
  static String privacyPolicy = "";
  static String aboutApp = "";
  static String supportEmail = "";
  static String phoneNumber = "";

  // Global tax calculation mode loaded from settings/globalValue.taxMode.
  // "order_wise" (default) or "product_wise". Restaurants consult this when
  // deciding whether to prompt for per-product taxes while adding menu items.
  static String taxMode = "order_wise";

  static const userPlaceHolder = "assets/images/user_placeholder.png";
  static const placeLogo = "assets/images/place_holder.png";
  // Replace with YOUR own deep-link / callback URL used by the payment
  // gateway return flow. Anything hosted under a domain you control.
  static String paymentCallbackURL = 'https://your-domain.com/callback';

  static String driverRadius = "50";
  static String driverDistanceType = "Km";

  static List<HelpReasonModel> helpSupportReason = [];
  static String adminRoleId = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";

  static bool isLogin = false;
  static bool isSubscriptionEnable = false;
  static bool? isDocumentVerificationEnable = true;
  static bool? isSelfDelivery = false;
  static bool isDeliveryCharge = false;

  static String fullNameString(String? firstName, String? lastName) {
    try {
      return '${firstName ?? ''} ${lastName ?? ''}'.trim();
    } catch (e, stack) {
      developer.log("Error Full Name", error: e, stackTrace: stack);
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
        return isDark
            ? AppThemeData.pending600.withOpacity(0.35)
            : AppThemeData.pending50;
      case Constant.ticketActive:
        return isDark
            ? AppThemeData.info600.withOpacity(0.35)
            : AppThemeData.info50;
      case Constant.ticketComplete:
        return isDark
            ? AppThemeData.success600.withOpacity(0.35)
            : AppThemeData.success50;
      default:
        return isDark ? AppThemeData.grey800 : AppThemeData.grey200;
    }
  }

  static Future<String> getPackageName() async {
    final info = await PackageInfo.fromPlatform();
    return info.packageName;
  }

  bool hasValidUrlChat(String value) {
    String pattern =
        r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
    RegExp regExp = RegExp(pattern);
    if (value.isEmpty) {
      return false;
    } else if (!regExp.hasMatch(value)) {
      return false;
    }
    return true;
  }

  static Future<List<String>> uploadChatImage(List<String> images) async {
    var imageUrls = await Future.wait(images.map((image) =>
        uploadUserImageToFireStorage(
            File(image),
            "helpSupportImages/${FireStoreUtils.getCurrentUid()}",
            File(image).path.split("/").last)));
    return imageUrls;
  }

  static Future<String> uploadUserImageToFireStorage(
      File image, String filePath, String fileName) async {
    Reference upload =
        FirebaseStorage.instance.ref().child('$filePath/$fileName');
    UploadTask uploadTask = upload.putFile(image);
    var downloadUrl =
        await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
    return downloadUrl.toString();
  }

  static String getUuid() {
    try {
      return const Uuid().v4();
    } catch (e, stack) {
      developer.log("Error Uuid", error: e, stackTrace: stack);
      return "";
    }
  }

  static const _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  static final Random _rnd = Random();

  static String getRandomString(int length) {
    try {
      return String.fromCharCodes(
        Iterable.generate(
            length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))),
      );
    } catch (e, stack) {
      developer.log("Error Random String", error: e, stackTrace: stack);
      return "";
    }
  }

  static String getReferralCode(String firstTwoChar) {
    var rng = math.Random();
    return firstTwoChar + (rng.nextInt(9000) + 1000).toString();
  }

  static Widget loader() {
    try {
      return Center(
        child: CircularProgressIndicator(color: AppThemeData.primary300),
      );
    } catch (e, stack) {
      developer.log("Error Loader", error: e, stackTrace: stack);
      return const SizedBox();
    }
  }

  static double safeProductParse(String? value, {double fallback = 0.0}) {
    try {
      if (value == null || value.isEmpty) return fallback;
      return double.tryParse(value) ?? fallback;
    } catch (e, stack) {
      developer.log(
        'Error parsing double value: ',
        error: e,
        stackTrace: stack,
      );
      return fallback;
    }
  }

  static double calculateProductReview(double reviewSum, double reviewCount) {
    try {
      if (reviewCount == 0) {
        return 0;
      }
      double averageRating = reviewSum / reviewCount;
      return (averageRating / 5) * 5;
    } catch (e, stack) {
      developer.log(
        'Error calculating review: ',
        error: e,
        stackTrace: stack,
      );
      return 0.0;
    }
  }

  static String calculateReview(
      {required String? reviewCount, required String? reviewSum}) {
    try {
      if (reviewCount == "0.0" && reviewSum == "0.0") {
        return "0.0";
      }
      double count = double.parse(reviewCount.toString());
      double sum = double.parse(reviewSum.toString());

      if (count == 0) return "0.0";

      return (sum / count).toStringAsFixed(1);
    } catch (e, stack) {
      developer.log("Error Uuid", error: e, stackTrace: stack);
      return "0.0";
    }
  }

  static String maskMobileNumber({String? mobileNumber, String? countryCode}) {
    try {
      if (mobileNumber == null ||
          countryCode == null ||
          mobileNumber.length < 4) {
        return "";
      }
      String firstTwoDigits = mobileNumber.substring(0, 2);
      String lastTwoDigits = mobileNumber.substring(mobileNumber.length - 2);
      String maskedNumber =
          firstTwoDigits + 'x' * (mobileNumber.length - 4) + lastTwoDigits;

      return "$countryCode $maskedNumber";
    } catch (e, stack) {
      developer.log("Error Mask Mobile Number:", error: e, stackTrace: stack);
      return "";
    }
  }

  static String maskEmail({String? email}) {
    try {
      if (email == null || !email.contains('@')) {
        throw ArgumentError("Invalid email address");
      }
      List<String> parts = email.split('@');
      if (parts.length != 2) {
        throw ArgumentError("Invalid email address");
      }
      String username = parts[0];
      String domain = parts[1];
      String maskedUsername =
          username.substring(0, 2) + 'x' * (username.length - 2);
      return '$maskedUsername@$domain';
    } catch (e, stack) {
      developer.log("Error Mask Email:", error: e, stackTrace: stack);
      return email ?? '';
    }
  }

  static Padding showFoodType({required String name}) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(Get.context!);

      return Padding(
        padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
        child: Row(
          children: name == "Both"
              ? [
                  _buildFoodTypeIcon(true, themeChange),
                  spaceW(width: 4),
                  _buildFoodTypeLabel("Veg.".tr, true, themeChange),
                  spaceW(width: 4),
                  _buildFoodTypeIcon(false, themeChange),
                  spaceW(width: 4),
                  _buildFoodTypeLabel("Non veg".tr, false, themeChange),
                ]
              : [
                  _buildFoodTypeIcon(name == "Veg", themeChange),
                  spaceW(width: 4),
                  _buildFoodTypeLabel(name == "Veg" ? "Veg.".tr : "Non veg".tr,
                      name == "Veg", themeChange),
                ],
        ),
      );
    } catch (e, stack) {
      developer.log("Error Show Food Type:", error: e, stackTrace: stack);
      return Padding(
        padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
        child: TextCustom(title: name, fontSize: 16),
      );
    }
  }

  static Widget _buildFoodTypeIcon(bool isVeg, DarkThemeProvider themeChange) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: themeChange.isDarkTheme()
            ? AppThemeData.grey900
            : AppThemeData.grey50,
      ),
      height: 16,
      width: 16,
      child: Center(
        child: Builder(
          builder: (_) {
            try {
              return SvgPicture.asset(
                "assets/icons/ic_food_type.svg",
                color: isVeg
                    ? (themeChange.isDarkTheme()
                        ? AppThemeData.success200
                        : AppThemeData.success400)
                    : AppThemeData.danger300,
              );
            } catch (e, stack) {
              developer.log("Error Build Food Type Icon:",
                  error: e, stackTrace: stack);
              return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }

  static Widget _buildFoodTypeLabel(
      String title, bool isVeg, DarkThemeProvider themeChange) {
    try {
      return TextCustom(
        title: title,
        fontSize: 16,
        fontFamily: FontFamily.medium,
        color: isVeg
            ? (themeChange.isDarkTheme()
                ? AppThemeData.success200
                : AppThemeData.success400)
            : AppThemeData.danger300,
      );
    } catch (e, stack) {
      developer.log("Error Build Food Type Label:",
          error: e, stackTrace: stack);
      return const SizedBox.shrink();
    }
  }

  static LanguageModel getLanguage() {
    try {
      final String user = Preferences.getString(Preferences.languageCodeKey);
      Map<String, dynamic> userMap = jsonDecode(user);
      return LanguageModel.fromJson(userMap);
    } catch (e, stack) {
      developer.log("Error Get Language:", error: e, stackTrace: stack);
      return LanguageModel();
    }
  }

  static double calculateAdminCommission(
      {String? amount, AdminCommission? adminCommission}) {
    try {
      double taxAmount = 0.0;
      if (adminCommission != null && adminCommission.active == true) {
        if (adminCommission.isFix == true) {
          taxAmount = double.parse(adminCommission.value.toString());
        } else {
          taxAmount = (double.parse(amount.toString()) *
                  double.parse(adminCommission.value!.toString())) /
              100;
        }
      }
      return taxAmount;
    } catch (e, stack) {
      developer.log("Error Calculate Admin Commission:",
          error: e, stackTrace: stack);
      return 0.0;
    }
  }

  static double amountBeforeTax(OrderModel bookingModel) {
    try {
      return (double.parse(bookingModel.subTotal ?? '0.0') -
          double.parse((bookingModel.discount ?? '0.0').toString()));
    } catch (e, stack) {
      developer.log("Error Amount Before Tax:", error: e, stackTrace: stack);
      return 0.0;
    }
  }

  static double calculateTax({String? amount, TaxModel? taxModel}) {
    try {
      double taxAmount = 0.0;
      if (taxModel != null && taxModel.active == true) {
        if (taxModel.isFix == true) {
          taxAmount = double.parse(taxModel.value.toString());
        } else {
          taxAmount = (double.parse(amount.toString()) *
                  double.parse(taxModel.value!.toString())) /
              100;
        }
      }
      return taxAmount;
    } catch (e, stack) {
      developer.log("Error Calculate Tax:", error: e, stackTrace: stack);
      return 0.0;
    }
  }

  static double calculateFinalAmount(OrderModel bookingModel) {
    try {
      double deliveryCharge =
          double.parse(bookingModel.deliveryCharge ?? '0.0');
      double platformFee =
          double.tryParse(bookingModel.platFormFee ?? '0.0') ?? 0.0;
      double deliveryTip = double.parse(bookingModel.deliveryTip ?? '0.0');
      double packagingFee = double.parse(bookingModel.packagingFee ?? '0.0');

      final double subTotal =
          double.tryParse(bookingModel.subTotal ?? '0') ?? 0.0;
      final double discount =
          double.tryParse(bookingModel.discount?.toString() ?? '0') ?? 0.0;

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
      if (bookingModel.deliveryCharge != null &&
          bookingModel.deliveryCharge != "0" &&
          bookingModel.deliveryCharge != "0.0") {
        for (var element in (bookingModel.deliveryTaxList ?? [])) {
          deliveryTaxAmount += Constant.calculateTax(
            amount: deliveryCharge.toString(),
            taxModel: element,
          );
        }
      }

      double packagingTaxAmount = 0.0;
      if (bookingModel.packagingFee != null &&
          bookingModel.packagingFee != "0" &&
          bookingModel.packagingFee != "0.0") {
        for (var element in (bookingModel.packagingTaxList ?? [])) {
          packagingTaxAmount += Constant.calculateTax(
            amount: packagingFee.toString(),
            taxModel: element,
          );
        }
      }

      double finalAmount = (subTotal - discount) +
          taxAmount +
          deliveryCharge +
          deliveryTaxAmount +
          packagingFee +
          packagingTaxAmount +
          platformFee +
          deliveryTip;

      return double.parse(
        finalAmount.toStringAsFixed(
            (Constant.currencyModel?.decimalDigits ?? 2).clamp(0, 4).toInt()),
      );
    } catch (e) {
      developer.log(
        'Error calculating final amount: ',
        error: e,
      );
      return 0.0;
    }
  }

  static String? validateEmail(String? value) {
    try {
      String pattern =
          r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
      RegExp regExp = RegExp(pattern);
      if (value == null || value.isEmpty) {
        return "Email is Required".tr;
      } else if (!regExp.hasMatch(value)) {
        return "Invalid Email".tr;
      } else {
        return null;
      }
    } catch (e, stack) {
      developer.log("Error Validate Email:", error: e, stackTrace: stack);
      return "Invalid Email".tr;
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
      developer.log("Error Validate Password:", error: e, stackTrace: stack);
      return "Invalid Password".tr;
    }
  }

  static Widget showEmptyView(BuildContext context, {required String message}) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);
      return Center(
        child: TextCustom(
          title: message,
          fontSize: 18,
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey200
              : AppThemeData.grey800,
        ),
      );
    } catch (e, stack) {
      developer.log("Error Show Empty View:", error: e, stackTrace: stack);
      return const Center(
        child: TextCustom(
            title: "Something went wrong", fontSize: 18, color: Colors.red),
      );
    }
  }

  static Future<String> uploadImageToFireStorage(
      File image, String filePath, String fileName) async {
    try {
      Reference upload =
          FirebaseStorage.instance.ref().child('$filePath/$fileName');
      UploadTask uploadTask = upload.putFile(image);
      var downloadUrl =
          await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
      return downloadUrl.toString();
    } catch (e, stack) {
      developer.log("Error Upload Firebase Image:",
          error: e, stackTrace: stack);
      return '';
    }
  }

  static Future<List<String>> uploadProductImage(
      List<String> images, String restaurantId) async {
    try {
      var uid = FireStoreUtils.getCurrentUid();
      var imageUrls = await Future.wait(
        images.map(
          (image) => uploadImageToFireStorage(
            File(image),
            "productImages/$uid",
            File(image).path.split("/").last,
          ),
        ),
      );
      return imageUrls;
    } catch (e, stack) {
      developer.log("Error Upload Product Image:", error: e, stackTrace: stack);
      return [];
    }
  }

  static Future<String> uploadRestaurantImage(
      String image, String restaurantId) async {
    try {
      final file = File(image);
      final path = file.path.split("/").last;
      final imageUrl = await uploadImageToFireStorage(
          file, "restaurantImages/$restaurantId", path);
      return imageUrl;
    } catch (e, stack) {
      developer.log("Error Upload RestaurantImage:",
          error: e, stackTrace: stack);
      return '';
    }
  }

  static bool hasValidUrl(String value) {
    try {
      String pattern =
          r'(http|https):\/\/[\w-]+(\.[\w-]+)+([\w.,@?^=%&:/~+#-]*[\w@?^=%&/~+#-])?';
      RegExp regExp = RegExp(pattern);

      if (value.isEmpty) return false;
      return regExp.hasMatch(value);
    } catch (e, stack) {
      developer.log("Error HasValid Url:", error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<DateTime?> selectDate(BuildContext context) async {
    try {
      DateTime? pickedDate = await showDatePicker(
        context: context,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: AppThemeData.primary300,
                onPrimary: AppThemeData.grey500,
                onSurface: AppThemeData.grey500,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppThemeData.grey500,
                ),
              ),
            ),
            child: child!,
          );
        },
        initialDate: DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime(2101),
      );
      return pickedDate;
    } catch (e, stack) {
      developer.log("Error Select Date:", error: e, stackTrace: stack);
      return null;
    }
  }

  static Future<TimeOfDay?> selectTime(BuildContext context) async {
    try {
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialEntryMode: TimePickerEntryMode.dial,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
            child: Theme(
              data: Theme.of(context).copyWith(
                timePickerTheme: TimePickerThemeData(
                  dayPeriodColor: WidgetStateColor.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppThemeData.primary300
                        : AppThemeData.primary300.withOpacity(0.4),
                  ),
                  dayPeriodShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  hourMinuteColor: WidgetStateColor.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppThemeData.primary300
                        : AppThemeData.primary300.withOpacity(0.4),
                  ),
                ),
                colorScheme: ColorScheme.light(
                  primary: AppThemeData.primary300,
                  onPrimary: AppThemeData.grey500,
                  onSurface: AppThemeData.grey500,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: AppThemeData.grey500,
                  ),
                ),
              ),
              child: child!,
            ),
          );
        },
      );

      return pickedTime;
    } catch (e, stack) {
      developer.log("Error Select Time:", error: e, stackTrace: stack);
      return null;
    }
  }

  static Color getRatingBarColor(int rating) {
    try {
      if (rating == 1 || rating == 2) {
        return AppThemeData.primary300;
      } else if (rating == 3) {
        return const Color(0xFFff6200);
      } else if (rating == 4 || rating == 5) {
        return const Color(0xFF73CB92);
      } else {
        return AppThemeData.primary300;
      }
    } catch (e, stack) {
      developer.log("Error Get RatingBar Color:", error: e, stackTrace: stack);
      return AppThemeData.primary300;
    }
  }

  static String amountShow({required String? amount}) {
    final value = double.tryParse(amount?.trim() ?? '');
    final currencyLabel = Constant.currencySymbolOrCode;
    if (value == null || !value.isFinite || currencyLabel == null) return 'N/A';

    final digits =
        (Constant.currencyModel?.decimalDigits ?? 2).clamp(0, 4).toInt();
    final formatted = value.toStringAsFixed(digits);
    return Constant.currencyModel?.symbolAtRight == true
        ? '$formatted $currencyLabel'
        : '$currencyLabel $formatted';
  }

  static String timestampToDate(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('dd MMMM yyyy').format(dateTime);
    } catch (e, stack) {
      developer.log("Error Timestamp To Date:", error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToTime(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('hh:mm a').format(dateTime);
    } catch (e, stack) {
      developer.log("Error Timestamp To Time:", error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToTime12Hour(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat.jm().format(dateTime);
    } catch (e, stack) {
      developer.log("Error TimeStamp To Time 12 Hour:",
          error: e, stackTrace: stack);
      return '';
    }
  }

  static String timestampToDateWithTime(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('d MMMM y \'at\' hh:mm a').format(dateTime);
    } catch (e, stack) {
      developer.log("Error TimeStamp To Date With Time:",
          error: e, stackTrace: stack);
      return '';
    }
  }

  static String showId(String id) {
    try {
      if (id.length >= 5) {
        return '#${id.substring(0, 5)}';
      } else {
        return '#$id';
      }
    } catch (e, stack) {
      developer.log("Error Show Id:", error: e, stackTrace: stack);
      return '#-----';
    }
  }

  static String formatTimeOfDayTo12Hour(TimeOfDay tod) {
    try {
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
      return DateFormat('hh:mm a').format(dt); // For Firebase storage
    } catch (e, stack) {
      developer.log("Error Format Time Of Day To 12 Hour:",
          error: e, stackTrace: stack);
      return '';
    }
  }

  // static String formatTimeOfDayTo24Hour(TimeOfDay tod) {
  //   try {
  //     final now = DateTime.now();
  //     final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
  //     return DateFormat('HH:mm').format(dt);
  //   } catch (e, stack) {
  //     developer.log("Error Format Time Of Day To 24 Hour:", error: e, stackTrace: stack);
  //     return '';
  //   }
  // }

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
    } catch (e, stack) {
      developer.log("Error String To Time Of Day:",
          error: e, stackTrace: stack);
      return TimeOfDay.now();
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
        return "${diff.inMinutes} ${diff.inMinutes == 1 ? "min" : "mins"} ago";
      }

      return "just now";
    } catch (e, stack) {
      developer.log("Error Time Ago:", error: e, stackTrace: stack);
      return "some time ago";
    }
  }

  static InputDecoration defaultInputDecoration(BuildContext context) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);

      return InputDecoration(
        iconColor: AppThemeData.primary500,
        isDense: true,
        filled: true,
        fillColor: themeChange.isDarkTheme()
            ? AppThemeData.grey1000
            : AppThemeData.grey50,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey900
                : AppThemeData.grey50,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey900
                : AppThemeData.grey50,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey900
                : AppThemeData.grey50,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey900
                : AppThemeData.grey50,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          borderSide: BorderSide(
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey900
                : AppThemeData.grey50,
          ),
        ),
        hintText: "Select time",
        hintStyle: TextStyle(
          fontSize: 16,
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey50
              : AppThemeData.grey900,
          fontWeight: FontWeight.w500,
        ),
      );
    } catch (e, stack) {
      developer.log("Error Default Input Decoration:",
          error: e, stackTrace: stack);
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

  static double haversineDistanceKm(
      double lat1, double lon1, double lat2, double lon2) {
    const R = 6371.0;
    final dLat = (lat2 - lat1) * pi / 180.0;
    final dLon = (lon2 - lon1) * pi / 180.0;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180.0) *
            cos(lat2 * pi / 180.0) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static int estimateMinutesByDistanceKm(double km, {double avgKmph = 30.0}) {
    if (km <= 0 || km.isNaN) return 0;
    final hours = km / avgKmph;
    return max(1, (hours * 60).round());
  }

// parse robustly: "15", "15 min", null, numbers
  static int parsePreparationTime(dynamic prep) {
    if (prep == null) return 0;
    final s = prep.toString().trim();
    final m = RegExp(r'\d+').firstMatch(s)?.group(0);
    if (m == null) return 0;
    return int.tryParse(m) ?? 0;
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
      ShowToastDialog.toast(
          "Please enable storage permission from settings".tr);
      await openAppSettings();
      return false;
    }

    return false;
  }

  static Timestamp? addDayInTimestamp(
      {required String? days, required Timestamp date}) {
    if (days?.isNotEmpty == true && days != '0') {
      Timestamp now = date;
      DateTime dateTime = now.toDate();
      DateTime newDateTime = dateTime.add(Duration(days: int.parse(days!)));
      Timestamp newTimestamp = Timestamp.fromDate(newDateTime);
      return newTimestamp;
    } else {
      return null;
    }
  }

  static bool checkSubscriptionExpiredOrNot(OwnerModel ownerModel) {
    if (Constant.isSubscriptionEnable != true) {
      return false;
    }

    if (Constant.isSubscriptionEnable == true) {
      bool hasSubscription = ownerModel.subscriptionPlanId != null &&
          ownerModel.subscriptionPlanId!.isNotEmpty;

      bool isExpired = ownerModel.subscriptionExpiryDate != null &&
          ownerModel.subscriptionExpiryDate!.toDate().isBefore(DateTime.now());

      if (!hasSubscription || isExpired) {
        return true;
      }
    }
    return false;
  }
}
