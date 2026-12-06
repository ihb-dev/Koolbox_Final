// ignore_for_file: non_constant_identifier_names, deprecated_member_use, depend_on_referenced_packages, strict_top_level_inference

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:customer/app/widget/permission_dialog.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:io';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:customer/utils/polyline_decoder.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/admin_commission.dart';
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/currency_model.dart';
import 'package:customer/app/models/driver_delivery_charge_model.dart';
import 'package:customer/app/models/help_support_model.dart';
import 'package:customer/app/models/language_model.dart';
import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/models/platform_fee_setting_model.dart';
import 'package:customer/app/models/reward_setting_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/models/zone_model.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/preferences.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui' as ui;
import 'package:latlong2/latlong.dart';

class Constant {
  static UserModel? userModel;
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
  static PlatFormFeeSettingModel? platFormFeeSetting;
  static RewardSettingModel? rewardSetting;
  static AdminCommission? adminCommissionDriver;
  static AdminCommission? adminCommissionVendor;

  static String googleLoginType = 'google';
  static String phoneLoginType = 'phone';
  static String appleLoginType = 'apple';
  static String emailLoginType = 'email';
  static String restaurant = 'restaurant';
  static String owner = 'owner';
  static String user = 'user';
  static String driver = 'driver';
  static String employee = 'employee';
  static const String displayName = 'Koolbox';
  static RxString appName = displayName.obs;
  static String? countryCode = '+213';
  static const String defaultCountryCode = 'DZ';

  /// Feature flag: phone (SMS OTP) login is temporarily hidden. The phone
  /// authentication code, controllers and screens remain fully intact —
  /// set this back to `true` whenever phone login is re-enabled.
  static const bool showPhoneLogin = false;
  static String? appColor;
  static String appMinVersion = "1.0.0";
  static String? selectedMap;
  static String? referralAmount = "0.0";
  static String minimumAmountToWithdrawal = "0";
  static String minimumAmountToDeposit = "100";
  static String radius = "0";
  static String restaurantRadius = "5000";
  static String driverRadius = "50";
  static String driverLocationUpdate = "100";
  static String restaurantDistanceType = "Km";
  static String googleMapKey = "";
  static String clientIdForGoogleLogin = "";
  static String termsAndConditions = "";
  static String privacyPolicy = "";
  static String aboutApp = "";
  static List<TaxModel>? taxList;
  // Global tax calculation mode from settings/globalValue.taxMode.
  // "order_wise" (default) or "product_wise". When product_wise, the cart
  // applies each product's own taxes instead of the country_tax restaurant
  // taxes on the subtotal.
  static String taxMode = "order_wise";
  static DriverDeliveryChargeModel? driverDeliveryChargeModel;

  static List<dynamic> cancellationReason = [];
  static List<HelpReasonModel> helpSupportReason = [];

  static const userPlaceHolder = "assets/images/user_place_holder.png";
  static const placeLogo = "assets/images/place_holder.png";

  static List<ZoneModel>? zoneList;
  static Rxn<AddAddressModel> currentLocation = Rxn<AddAddressModel>();
  static String? country;

  static ZoneModel? selectedZone;
  static RxBool isZoneAvailable = false.obs;
  static bool isDeliveryCharge = false;
  static bool? isSelfDelivery = false;
  static bool? isSubscriptionEnable = false;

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

  Color getStatusColor(String? status, {bool isDark = false}) {
    switch (status) {
      case Constant.ticketPending:
        return isDark ? AppThemeData.pending200 : AppThemeData.pending500;
      case Constant.ticketActive:
        return isDark ? AppThemeData.info200 : AppThemeData.info500;
      case Constant.ticketComplete:
        return isDark ? AppThemeData.success200 : AppThemeData.success500;
      default:
        return isDark
            ? AppThemeData.darkSecondaryText
            : AppThemeData.lightSecondaryText;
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

  static getAddress() async {
    if (FireStoreUtils.getCurrentUid() == null) {
      if (Preferences.getString(Preferences.selectedAddressKey).isNotEmpty) {
        AddAddressModel addressModel = AddAddressModel.fromJson(
            jsonDecode(Preferences.getString(Preferences.selectedAddressKey)));
        currentLocation.value = addressModel;
        await Constant.checkZoneAvailability(
            Constant.currentLocation.value!.location!);
      }
    } else {
      final user = await FireStoreUtils.getUserProfile(
          FireStoreUtils.getCurrentUid().toString());
      if (user != null) {
        userModel = user;
        if (userModel!.addAddresses!.isNotEmpty) {
          currentLocation.value = userModel!.addAddresses!
              .where((element) => element.isDefault == true)
              .first;
        } else {
          AddAddressModel addressModel = AddAddressModel.fromJson(jsonDecode(
              Preferences.getString(Preferences.selectedAddressKey)));
          currentLocation.value = addressModel;
        }
        await Constant.checkZoneAvailability(
            Constant.currentLocation.value!.location!);
      }
    }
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

  static String getOTPCode() {
    var rng = math.Random();
    return (rng.nextInt(900000) + 100000).toString();
  }

  static Future<String> getPackageName() async {
    final info = await PackageInfo.fromPlatform();
    log("PackageName:${info.packageName}");
    return info.packageName;
  }

  static String fullNameString(String? firstName, String? lastName) {
    try {
      return '$firstName $lastName';
    } catch (e, stack) {
      developer.log(
        'Error in fullNameString: ',
        error: e,
        stackTrace: stack,
      );
      return '';
    }
  }

  static String getUuid() {
    try {
      return const Uuid().v4();
    } catch (e, stack) {
      developer.log(
        'Error generating UUID: ',
        error: e,
        stackTrace: stack,
      );
      return '';
    }
  }

  static Widget loader() {
    try {
      return Center(
        child: Builder(
          builder: (context) => CircularProgressIndicator(
            color: AppThemeData.accessibleBrandAccent(
              isDarkTheme: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      );
    } catch (e, stack) {
      developer.log(
        'Error in loader widget: ',
        error: e,
        stackTrace: stack,
      );
      return const SizedBox();
    }
  }

  static double calculateReview(double reviewSum, double reviewCount) {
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

  static String getReferralCode(String firstTwoChar) {
    var rng = math.Random();
    return firstTwoChar + (rng.nextInt(9000) + 1000).toString();
  }

  static double safeParse(String? value, {double fallback = 0.0}) {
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
      developer.log(
        'Error masking mobile number: ',
        error: e,
        stackTrace: stack,
      );
      return "";
    }
  }

  static String maskEmail({String? email}) {
    try {
      if (email == null || !email.contains('@')) {
        throw ArgumentError("Invalid email address".tr);
      }
      List<String> parts = email.split('@');
      if (parts.length != 2) {
        throw ArgumentError("Invalid email address".tr);
      }
      String username = parts[0];
      String domain = parts[1];
      String maskedUsername =
          username.substring(0, 2) + 'x' * (username.length - 2);
      return '$maskedUsername@$domain';
    } catch (e, stack) {
      developer.log(
        'Error masking email: ',
        error: e,
        stackTrace: stack,
      );
      return email ?? '';
    }
  }

  // static Future<LanguageModel> getLanguage() async {
  //   try {
  //     final String user = await Preferences.getString(Preferences.languageCodeKey);
  //     Map<String, dynamic> userMap = jsonDecode(user);
  //     return LanguageModel.fromJson(userMap);
  //   } catch (e) {
  //     developer.log('Error getting language: ', error: e);
  //     return LanguageModel(id: "LzSABjMohyW3MA0CaxVH", code: "en", isRtl: false, name: "English");
  //   }
  // }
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

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    try {
      ByteData data = await rootBundle.load(path);
      ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
          targetWidth: width);
      ui.FrameInfo fi = await codec.getNextFrame();
      return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
    } catch (e) {
      developer.log(
        'Error loading asset image: ',
        error: e,
      );
      return Uint8List(0);
    }
  }

  static String? validateEmail(String? value) {
    try {
      String pattern =
          r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
      RegExp regExp = RegExp(pattern);
      if (value == null || value.isEmpty) {
        return "Email is Required";
      } else if (!regExp.hasMatch(value)) {
        return "Invalid Email";
      }
    } catch (e) {
      developer.log(
        'Error validating email: ',
        error: e,
      );
      return "Invalid Email";
    }
    return null;
  }

  static String? validatePassword(String? value) {
    try {
      if (value == null || value.isEmpty || value.length < 6) {
        return "Minimum password length should be 6";
      }
    } catch (e) {
      developer.log(
        'Error validating password: ',
        error: e,
      );
      return "Invalid Password";
    }
    return null;
  }

  static Widget showEmptyView(BuildContext context, {required String message}) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);
      return Center(
        child: TextCustom(
          title: message.tr,
          fontFamily: FontFamily.medium,
          fontSize: 16,
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey200
              : AppThemeData.grey800,
        ),
      );
    } catch (e) {
      developer.log(
        'Error showing empty view: ',
        error: e,
      );
      return Center(child: TextCustom(title: "Something went wrong".tr));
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
    } catch (e) {
      developer.log(
        'Error uploading image to Firestore: ',
        error: e,
      );
      rethrow;
    }
  }

  static bool hasValidUrl(String value) {
    try {
      String pattern =
          r'(http|https)://[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
      RegExp regExp = RegExp(pattern);
      if (value.isEmpty) {
        return false;
      } else if (!regExp.hasMatch(value)) {
        return false;
      }
      return true;
    } catch (e) {
      developer.log(
        'Error validating URL: ',
        error: e,
      );
      return false;
    }
  }

  Future<void> commonLaunchUrl(String url,
      {LaunchMode launchMode = LaunchMode.inAppWebView}) async {
    try {
      await launchUrl(Uri.parse(url), mode: launchMode);
    } catch (e) {
      developer.log(
        'Error launching URL: ',
        error: e,
      );
      ShowToastDialog.showToast('Invalid URL: $url');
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

  static double calculateTax({String? amount, TaxModel? taxModel}) {
    double taxAmount = 0.0;
    try {
      if (taxModel != null && taxModel.active == true) {
        if (taxModel.isFix == true) {
          taxAmount = double.parse(taxModel.value.toString());
        } else {
          taxAmount = (double.parse(amount.toString()) *
                  double.parse(taxModel.value!.toString())) /
              100;
        }
      }
    } catch (e) {
      developer.log(
        'Error calculating tax: ',
        error: e,
      );
      taxAmount = 0.0;
    }
    return taxAmount;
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
      // product_wise orders store taxes per cart item; aggregate those.
      // order_wise orders keep the legacy taxList path.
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
        'Error calculating final amount:0000000000 ',
        error: e,
      );
      return 0.0;
    }
  }

  static double getDiscountedPrice(ProductModel productModel) {
    try {
      RxString discountedPrice = "0.0".obs;
      if (productModel.discountType == "Fixed") {
        discountedPrice.value = (double.parse(productModel.price.toString()) -
                double.parse(productModel.discount.toString()))
            .toStringAsFixed((Constant.currencyModel?.decimalDigits ?? 2)
                .clamp(0, 4)
                .toInt());
      } else {
        discountedPrice.value = (double.parse(productModel.price.toString()) -
                (double.parse(productModel.discount.toString()) *
                    double.parse(productModel.price.toString()) /
                    100))
            .toStringAsFixed((Constant.currencyModel?.decimalDigits ?? 2)
                .clamp(0, 4)
                .toInt());
      }
      return double.parse(discountedPrice.value);
    } catch (e) {
      developer.log(
        'Error calculating discounted price: ',
        error: e,
      );
      return 0.0;
    }
  }

  static String showId(String id) {
    try {
      return '#${id.substring(0, 5)}';
    } catch (e) {
      developer.log(
        'Error formatting ID: ',
        error: e,
      );
      return "#00000";
    }
  }

  static Padding showFoodType({required String name}) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(Get.context!);
      return name == "Both"
          ? Padding(
              padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey900
                          : AppThemeData.grey50,
                    ),
                    height: 16,
                    width: 16,
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/icons/ic_food_type.svg",
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.success200
                            : AppThemeData.success400,
                      ),
                    ),
                  ),
                  spaceW(width: 4),
                  TextCustom(
                    title: "Veg.".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.medium,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.success200
                        : AppThemeData.success400,
                  ),
                  spaceW(width: 4),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey900
                          : AppThemeData.grey50,
                    ),
                    height: 16,
                    width: 16,
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/icons/ic_food_type.svg",
                        color: AppThemeData.danger300,
                      ),
                    ),
                  ),
                  spaceW(width: 4),
                  TextCustom(
                    title: "Non veg".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.medium,
                    color: AppThemeData.danger300,
                  ),
                ],
              ),
            )
          : Padding(
              padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey900
                          : AppThemeData.grey50,
                    ),
                    height: 16,
                    width: 16,
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/icons/ic_food_type.svg",
                        color: name == "Veg"
                            ? (themeChange.isDarkTheme()
                                ? AppThemeData.success200
                                : AppThemeData.success400)
                            : AppThemeData.danger300,
                      ),
                    ),
                  ),
                  spaceW(width: 4),
                  TextCustom(
                    title: name == "Veg" ? "Veg.".tr : "Non veg".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.medium,
                    color: name == "Veg"
                        ? (themeChange.isDarkTheme()
                            ? AppThemeData.success200
                            : AppThemeData.success400)
                        : AppThemeData.danger300,
                  ),
                ],
              ),
            );
    } catch (e) {
      developer.log("showFoodType error: ", error: e);
      return Padding(
        padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
        child: TextCustom(
          title: "Invalid food type".tr,
          fontSize: 16,
          fontFamily: FontFamily.medium,
          color: AppThemeData.danger300,
        ),
      );
    }
  }

  static String timestampToDate(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat('dd MMMM yyyy').format(dateTime);
    } catch (e) {
      developer.log("timestampToDate error: ", error: e);
      return '';
    }
  }

  static String timestampToTime12Hour(Timestamp timestamp) {
    try {
      DateTime dateTime = timestamp.toDate();
      return DateFormat.jm().format(dateTime);
    } catch (e) {
      developer.log("timestampToTime12Hour error: ", error: e);
      return '';
    }
  }

  static bool isRestaurantOpen(VendorModel restaurantModel) {
    try {
      final DateTime now = DateTime.now();
      final String today = DateFormat('EEEE').format(now);
      final String yesterday =
          DateFormat('EEEE').format(now.subtract(const Duration(days: 1)));

      if (_isOpenForDay(restaurantModel, today, now, isYesterday: false)) {
        return true;
      }

      return _isOpenForDay(restaurantModel, yesterday, now, isYesterday: true);
    } catch (e) {
      developer.log("isRestaurantOpen error: ", error: e);
      return false;
    }
  }

  static bool _isOpenForDay(
      VendorModel restaurantModel, String day, DateTime now,
      {required bool isYesterday}) {
    try {
      final hours = restaurantModel.openingHoursList?.firstWhere(
        (h) => h.day == day && h.isOpen == true,
        orElse: () => OpeningHoursModel(),
      );

      if (hours == null ||
          hours.openingHours == null ||
          hours.closingHours == null) return false;

      final String openStr = hours.openingHours!.trim();
      final String closeStr = hours.closingHours!.trim();

      if (openStr.isEmpty || closeStr.isEmpty) return false;

      final DateTime openTime = _parseTime(openStr);
      final DateTime closeTime = _parseTime(closeStr);

      final DateTime baseDate =
          isYesterday ? now.subtract(const Duration(days: 1)) : now;

      DateTime openingDateTime = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        openTime.hour,
        openTime.minute,
      );

      DateTime closingDateTime = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        closeTime.hour,
        closeTime.minute,
      );

      if (openingDateTime == closingDateTime) return false;

      if (closingDateTime.isBefore(openingDateTime)) {
        closingDateTime = closingDateTime.add(const Duration(days: 1));
      }

      return now.isAfter(openingDateTime) && now.isBefore(closingDateTime);
    } catch (e) {
      developer.log("Error checking restaurant hours for $day: ", error: e);
      return false;
    }
  }

  static DateTime _parseTime(String? timeStr) {
    timeStr = timeStr!.trim();

    try {
      // Try "h:mm a" like "11:46 AM"
      return DateFormat('h:mm a').parse(timeStr);
    } catch (_) {
      // If no AM/PM, try 24-hour "HH:mm" like "23:46" or "11:46"
      try {
        return DateFormat('HH:mm').parse(timeStr);
      } catch (e) {
        // Log and rethrow so your catch in _isOpenForDay handles it
        developer.log('Time parse error for "$timeStr"', error: e);
        rethrow;
      }
    }
  }

  static String getNextOpeningTime(VendorModel restaurantModel) {
    try {
      final DateTime now = DateTime.now();
      final String today = DateFormat('EEEE').format(now);

      // ✅ TODAY
      final OpeningHoursModel? todayHours =
          restaurantModel.openingHoursList?.firstWhere(
        (h) =>
            h.day == today &&
            h.isOpen == true &&
            (h.openingHours?.isNotEmpty ?? false),
        orElse: () => OpeningHoursModel(),
      );

      if (todayHours != null &&
          (todayHours.openingHours?.isNotEmpty ?? false)) {
        final DateTime openTime = _parseTime(todayHours.openingHours);

        final DateTime openingDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          openTime.hour,
          openTime.minute,
        );

        // If still not opened today, return today’s time
        if (openingDateTime.isAfter(now)) {
          // Return nicely formatted, always "h:mm a"
          return DateFormat('h:mm a').format(openingDateTime);
        }
      }
      for (int i = 1; i <= 7; i++) {
        final DateTime nextDay = now.add(Duration(days: i));
        final String nextDayName = DateFormat('EEEE').format(nextDay);

        final OpeningHoursModel? nextHours =
            restaurantModel.openingHoursList?.firstWhere(
          (h) =>
              h.day == nextDayName &&
              h.isOpen == true &&
              (h.openingHours?.isNotEmpty ?? false),
          orElse: () => OpeningHoursModel(),
        );

        if (nextHours != null &&
            (nextHours.openingHours?.isNotEmpty ?? false)) {
          final DateTime openTime = _parseTime(nextHours.openingHours);

          final DateTime openingDateTime = DateTime(
            nextDay.year,
            nextDay.month,
            nextDay.day,
            openTime.hour,
            openTime.minute,
          );

          final String formattedTime =
              DateFormat('h:mm a').format(openingDateTime);

          return "${nextDayName.tr}, $formattedTime";
        }
      }

      return "N/A";
    } catch (e) {
      developer.log("getNextOpeningTime error: ", error: e);
      return "N/A";
    }
  }

  static String calculateDistance(double startLatitude, double startLongitude,
      double endLatitude, double endLongitude) {
    try {
      double distanceInMeters = Geolocator.distanceBetween(
          startLatitude, startLongitude, endLatitude, endLongitude);
      if (restaurantDistanceType.toLowerCase() == "miles") {
        // meters → miles
        double distanceInMiles = distanceInMeters / 1609.34;
        return distanceInMiles.toStringAsFixed(2);
      } else {
        // meters → km
        double distanceInKm = distanceInMeters / 1000;
        return distanceInKm.toStringAsFixed(2);
      }
    } catch (e) {
      developer.log("calculateDistance error: ", error: e);
      return "0.00";
    }
  }

  static bool isPointInPolygon(LatLng point, List<dynamic> polygon) {
    int crossings = 0;
    for (int i = 0; i < polygon.length; i++) {
      int next = (i + 1) % polygon.length;
      if (polygon[i].latitude <= point.latitude &&
              polygon[next].latitude > point.latitude ||
          polygon[i].latitude > point.latitude &&
              polygon[next].latitude <= point.latitude) {
        double edgeLong = polygon[next].longitude - polygon[i].longitude;
        double edgeLat = polygon[next].latitude - polygon[i].latitude;
        double interpol = (point.latitude - polygon[i].latitude) / edgeLat;
        if (point.longitude < polygon[i].longitude + interpol * edgeLong) {
          crossings++;
        }
      }
    }
    return (crossings % 2 != 0);
  }

  static Future<bool> checkZoneAvailability(LocationLatLng location) async {
    try {
      if (Constant.zoneList == null || Constant.zoneList!.isEmpty) {
        developer.log("❌ Zone list empty");
        Constant.isZoneAvailable.value = false;
        return false;
      }

      for (var zone in Constant.zoneList!) {
        bool inside = Constant.isPointInPolygon(
          LatLng(location.latitude!, location.longitude!),
          zone.area!,
        );

        developer.log(inside
            ? "✅ Inside Zone: ${zone.name}"
            : "❌ Outside Zone: ${zone.name}");

        if (inside) {
          Constant.selectedZone = zone;
          Constant.isZoneAvailable.value = true;
          developer.log("🎯 Selected Zone: ${zone.name}");
          return true;
        }
      }

      // ❌ No zone matched
      Constant.selectedZone = null;
      Constant.isZoneAvailable.value = false;
      developer.log("🚫 No Zone Matched");
      return false;
    } catch (e, stack) {
      developer.log("Error checking zone availability",
          error: e, stackTrace: stack);
      return false;
    }
  }

  static InputDecoration DefaultInputDecoration(BuildContext context) {
    try {
      final themeChange = Provider.of<DarkThemeProvider>(context);
      return InputDecoration(
        iconColor: AppThemeData.accessibleBrandAccent(
          isDarkTheme: themeChange.isDarkTheme(),
        ),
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
        hintText: "Select time".tr,
        hintStyle: TextStyle(
          fontSize: 16,
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey50
              : AppThemeData.grey900,
          fontWeight: FontWeight.w500,
        ),
      );
    } catch (e) {
      developer.log("DefaultInputDecoration error: ", error: e);
      return const InputDecoration();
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
      ShowToastDialog.showToast(
          "Please enable storage permission from settings".tr);
      await openAppSettings();
      return false;
    }

    return false;
  }

  static Future<List<LatLng>> fetchOsmRoute(
      PointLatLng origin, PointLatLng destination, bool forceReroute,
      {List<PointLatLng> waypoints = const []}) async {
    final points = <PointLatLng>[origin, ...waypoints, destination];
    final coordinates =
        points.map((point) => '${point.longitude},${point.latitude}').join(';');
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/$coordinates'
      '?overview=full&geometries=geojson',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final routes = data['routes'] as List?;
      if (routes != null && routes.isNotEmpty) {
        final routeCoordinates =
            routes.first['geometry']['coordinates'] as List;
        return routeCoordinates
            .map<LatLng>((point) => LatLng(point[1], point[0]))
            .toList();
      }
    } else {
      log("OSRM route error: ${response.body}");
    }

    return [];
  }

  static List<PointLatLng> decodePolyline(String encodedString) {
    return PolylineDecoder.run(encodedString);
  }

  static void checkPermission(Function() onTap) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        ShowToastDialog.showToast(
            "You have to allow location permission to use your location".tr);
      } else if (permission == LocationPermission.deniedForever) {
        showDialog(
          context: Get.context!,
          builder: (BuildContext context) {
            return const PermissionDialog();
          },
        );
      } else {
        onTap();
      }
    } catch (e, stack) {
      developer.log(
        'Error checking location permission: ',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
