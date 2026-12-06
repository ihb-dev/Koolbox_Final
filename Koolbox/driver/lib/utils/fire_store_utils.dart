import 'order_transition_service.dart';
// ignore_for_file: unnecessary_null_comparison, depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:driver/app/models/bank_details_model.dart';
import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/document_model.dart';
import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/employee_model.dart';
import 'package:driver/app/models/global_value_model.dart';
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/language_model.dart';
import 'package:driver/app/models/onboarding_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/payment_method_model.dart';
import 'package:driver/app/models/referral_model.dart';
import 'package:driver/app/models/reward_setting_model.dart';
import 'package:driver/app/models/reward_transaction_model.dart';
import 'package:driver/app/models/batching_setting_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/models/review_customer_model.dart';
import 'package:driver/app/models/transaction_log_model.dart';
import 'package:driver/app/models/wallet_transaction_model.dart';
import 'package:driver/app/models/withdraw_model.dart';
import 'package:driver/app/models/zone_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:driver/app/models/admin_commission.dart';
import 'package:driver/app/models/currency_model.dart';
import 'package:driver/app/models/notification_model.dart';
import 'package:driver/app/models/status_model.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/constant.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constant/order_status.dart';

class FireStoreUtils {
  static final FirebaseFirestore fireStore = FirebaseFirestore.instance;

  /// Wraps any Firestore write with a timeout so UI never blocks.
  /// Data writes to local cache instantly; server sync happens in background.
  /// If server confirmation takes longer than [timeout], it resolves anyway
  /// because the local cache already has the data.
  static Future<void> _safeWrite(Future<void> Function() writeOp,
      {int timeoutSeconds = 10}) async {
    try {
      await writeOp().timeout(Duration(seconds: timeoutSeconds));
    } on TimeoutException {
      // Write already committed to local cache — server sync will happen in background
      developer.log(
          "Firestore write timeout — data saved locally, syncing to server...");
    }
  }

  static String getCurrentUid() {
    return FirebaseAuth.instance.currentUser!.uid;
  }

  static Future<bool> userExistOrNot(String uid) async {
    bool isExist = false;

    try {
      final doc =
          await fireStore.collection(CollectionName.driver).doc(uid).get();
      isExist = doc.exists;
    } catch (e, stack) {
      developer.log("Error in userExistOrNot", error: e, stackTrace: stack);
      isExist = false;
    }
    return isExist;
  }

  static Future<bool?> setTransactionLog(
      TransactionLogModel transactionLogModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.transactionLog)
          .doc(transactionLogModel.id)
          .set(transactionLogModel.toJson()));
      // await fireStore.collection(CollectionName.transactionLog).doc(transactionLogModel.id).set(transactionLogModel.toJson());
      return true;
    } catch (e, stack) {
      developer.log("Error in setTransactionLog", error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> isLogin() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        return await userExistOrNot(currentUser.uid);
      } else {
        return false;
      }
    } catch (e, stack) {
      developer.log("Error in isLogin", error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<DriverUserModel?> getDriverProfile(String uuid) async {
    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.driver).doc(uuid).get();

      if (docSnapshot.exists) {
        final driverData = docSnapshot.data();
        if (driverData != null) {
          final driverModel = DriverUserModel.fromJson(driverData);
          Constant.driverUserModel = driverModel;
          return driverModel;
        }
      }
      return null;
    } catch (error, stack) {
      developer.log("Error in getDriverProfile",
          error: error, stackTrace: stack);
      return null;
    }
  }

  static Future<bool?> setWalletTransaction(
      WalletTransactionModel walletTransactionModel) async {
    developer.log(
        'Client wallet-ledger writes are disabled; use an authorized server operation.');
    return false;
  }

  static Future<bool?> updateDriverWallet({required String amount}) async {
    developer.log(
        'Client driver-wallet updates are disabled; balances are server-managed.');
    return false;
  }

  static Future<bool?> updateDriverWalletDebited({
    required String amount,
    required String driverID,
  }) async {
    developer.log(
        'Client driver-wallet updates are disabled; balances are server-managed.');
    return false;
  }

  static Future<bool?> updateOwnerWallet(
      {required String amount, required String ownerID}) async {
    developer.log(
        'Client owner-wallet updates are disabled; balances are server-managed.');
    return false;
  }

  static Future<bool> updateOwner(OwnerModel ownerModel) async {
    developer.log(
        'Driver client cannot update restaurant owner wallet/profile documents.');
    return false;
  }

  static Future<bool> addDriver(DriverUserModel driverModel) async {
    final driverId = driverModel.driverId?.trim() ?? '';
    if (driverId.isEmpty || driverId != getCurrentUid()) return false;
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('manageDriverAccount')
          .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': driverModel.toJson(),
      });
      if (result.data['success'] != true) return false;
      Constant.driverUserModel = driverModel;
      return true;
    } catch (error, stack) {
      developer.log('Error registering driver profile through server',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<DocumentModel?> getDocument(String uuid) async {
    DocumentModel? documentModel;

    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.documents).doc(uuid).get();

      if (docSnapshot.exists) {
        documentModel = DocumentModel.fromJson(docSnapshot.data()!);
      }
    } catch (e, stack) {
      developer.log("Error in getDocument", error: e, stackTrace: stack);
      documentModel = null;
    }

    return documentModel;
  }

  static Future<DriverUserModel?> getDriverUserProfile(String uuid) async {
    DriverUserModel? driverUserModel;

    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.driver).doc(uuid).get();

      if (docSnapshot.exists) {
        driverUserModel = DriverUserModel.fromJson(docSnapshot.data()!);
        Constant.driverUserModel = driverUserModel;
      }
    } catch (e, stack) {
      developer.log("Error in getDriverUserProfile",
          error: e, stackTrace: stack);
      driverUserModel = null;
    }

    return driverUserModel;
  }

  static Future<bool> addBankDetail(BankDetailsModel bankDetailsModel) async {
    bool isUpdate = false;

    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.bankDetails)
          .doc(bankDetailsModel.id)
          .set(bankDetailsModel.toJson(), SetOptions(merge: true)));
      // await fireStore.collection(CollectionName.bankDetails).doc(bankDetailsModel.id).set(bankDetailsModel.toJson(), SetOptions(merge: true));

      isUpdate = true;
    } catch (e, stack) {
      developer.log("Error in addBankDetail", error: e, stackTrace: stack);
      isUpdate = false;
    }

    return isUpdate;
  }

  static Future<bool> updateBankDetail(
      BankDetailsModel bankDetailsModel) async {
    bool isUpdate = false;

    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.bankDetails)
          .doc(bankDetailsModel.id)
          .update(bankDetailsModel.toJson()));
      // await fireStore.collection(CollectionName.bankDetails).doc(bankDetailsModel.id).update(bankDetailsModel.toJson());

      isUpdate = true;
    } catch (e, stack) {
      developer.log("Error in updateBankDetail", error: e, stackTrace: stack);
      isUpdate = false;
    }

    return isUpdate;
  }

  static Future<bool> submitDriverVerification(
      DriverUserModel driverUserModel) async {
    final driverId = driverUserModel.driverId?.trim() ?? '';
    if (driverId.isEmpty || driverId != getCurrentUid()) return false;

    final profile = <String, dynamic>{
      if (driverUserModel.verifyDocument != null)
        'verifyDocument': driverUserModel.verifyDocument!
            .map((document) => document.toJson())
            .toList(),
      if (driverUserModel.driverVehicleDetails != null)
        'driverVehicleDetails': driverUserModel.driverVehicleDetails!.toJson(),
    };
    if (profile.isEmpty) return false;

    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('manageDriverAccount')
          .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': profile,
      });
      return result.data['success'] == true;
    } catch (e, stack) {
      developer.log('Error submitting driver verification documents',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateDriverUser(DriverUserModel driverUserModel) async {
    final driverId = driverUserModel.driverId?.trim() ?? '';
    if (driverId.isEmpty || driverId != getCurrentUid()) return false;

    const selfServiceFields = <String>{
      'firstName',
      'lastName',
      'slug',
      'countryCode',
      'phoneNumber',
      'profileImage',
      'fcmToken',
      'isOnline',
      'location',
      'position',
      'searchNameKeywords',
      'searchEmailKeywords',
    };

    try {
      final serialized = driverUserModel.toJson();
      final patch = <String, dynamic>{
        for (final entry in serialized.entries)
          if (selfServiceFields.contains(entry.key)) entry.key: entry.value,
      };
      if (patch.isEmpty) return false;
      await _safeWrite(() => fireStore
          .collection(CollectionName.driver)
          .doc(driverId)
          .update(patch));
      return true;
    } catch (e, stack) {
      developer.log("Error in updateDriverUserProfile",
          error: e, stackTrace: stack);
      return false;
    }
  }

  Future<PaymentModel?> getPayment() async {
    // Provider credentials are server-side only and are never read by the app.
    return null;
  }

  static Future<List<BankDetailsModel>?> getBankDetailList(
      String? ownerId) async {
    List<BankDetailsModel> bankDetailsList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.bankDetails)
          .where("driverId", isEqualTo: ownerId)
          .get();

      for (var element in querySnapshot.docs) {
        BankDetailsModel bankDetailModel =
            BankDetailsModel.fromJson(element.data());
        bankDetailsList.add(bankDetailModel);
      }
    } catch (e, stack) {
      developer.log("Error in getBankDetailList", error: e, stackTrace: stack);
      return null;
    }

    return bankDetailsList;
  }

  static Future<List<WalletTransactionModel>?> getWalletTransaction() async {
    List<WalletTransactionModel> walletTransactionModelList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.walletTransaction)
          .where('userId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where('type', isEqualTo: Constant.driver)
          .orderBy('createdDate', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        WalletTransactionModel walletTransactionModel =
            WalletTransactionModel.fromJson(element.data());
        walletTransactionModelList.add(walletTransactionModel);
      }
    } catch (e, stack) {
      developer.log("Error in getWalletTransaction",
          error: e, stackTrace: stack);
      return null;
    }

    return walletTransactionModelList;
  }

  static Future<List<OrderModel>?> getCompletedOrder() async {
    List<OrderModel> completedOrderListList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('driverId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where('orderStatus', whereIn: [
            OrderStatus.orderComplete,
            OrderStatus.lifecycleCompleted
          ])
          .orderBy('createdAt', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        OrderModel orderModel = OrderModel.fromJson(element.data());
        completedOrderListList.add(orderModel);
      }
    } catch (e, stack) {
      developer.log("Error in getCompletedOrder", error: e, stackTrace: stack);
      return null;
    }

    return completedOrderListList;
  }

  static Future<List<OrderModel>> getOrderListForStatement(
      DateTimeRange? dateTimeRange) async {
    List<OrderModel> orderList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('driverId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: dateTimeRange!.start,
            isLessThan: dateTimeRange.end,
          )
          .orderBy('createdAt', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        OrderModel documentModel = OrderModel.fromJson(element.data());
        orderList.add(documentModel);
      }
    } catch (e, stack) {
      developer.log("Error in getOrderListForStatement",
          error: e, stackTrace: stack);
    }

    return orderList;
  }

  static Future<List<OrderModel>?> getRejectsOrder() async {
    List<OrderModel> rejectOrderListList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('rejectedDriverIds',
              arrayContains: FireStoreUtils.getCurrentUid())
          .orderBy('createdAt', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        OrderModel rejectOrderModel = OrderModel.fromJson(element.data());
        rejectOrderListList.add(rejectOrderModel);
      }
    } catch (e, stack) {
      developer.log("Error in getRejectsOrder", error: e, stackTrace: stack);
      return null;
    }

    return rejectOrderListList;
  }

  static Future<List<WithdrawModel>> getWithDrawRequest() async {
    List<WithdrawModel> withdrawalList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.withdrawalHistory)
          .where('driverId', isEqualTo: getCurrentUid())
          .orderBy('createdDate', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        WithdrawModel documentModel = WithdrawModel.fromJson(element.data());
        withdrawalList.add(documentModel);
      }
    } catch (e, stack) {
      developer.log("Error in getWithDrawRequest", error: e, stackTrace: stack);
    }

    return withdrawalList;
  }

  static Future<bool?> setWithdrawRequest(WithdrawModel withdrawModel) async {
    try {
      if (withdrawModel.id == null ||
          withdrawModel.type != 'driver' ||
          withdrawModel.amount == null ||
          withdrawModel.note == null ||
          withdrawModel.bankDetails?.id == null) {
        return false;
      }
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('requestWithdrawal')
          .call(<String, dynamic>{
        'idempotencyKey': withdrawModel.id,
        'type': 'driver',
        'amount': withdrawModel.amount,
        'note': withdrawModel.note,
        'bankDetailId': withdrawModel.bankDetails!.id,
      });
      return result.data is Map && result.data['accepted'] == true;
    } catch (error, stack) {
      developer.log('Withdrawal request failed',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<List<LanguageModel>> getLanguage() async {
    List<LanguageModel> languageModelList = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.languages)
          .where('active', isEqualTo: true)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          languageModelList.add(LanguageModel.fromJson(data));
        }
      }
    } catch (e, stack) {
      developer.log('Error fetching languages: $e',
          error: e, stackTrace: stack);
    }
    return languageModelList;
  }

  static Future<OwnerModel?> getOwnerProfile(String uuid) async {
    OwnerModel? ownerModel;

    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.owner).doc(uuid).get();

      if (docSnapshot.exists) {
        ownerModel = OwnerModel.fromJson(docSnapshot.data()!);
      }
    } catch (e, stack) {
      developer.log("Error in getOwnerProfile", error: e, stackTrace: stack);
      ownerModel = null;
    }

    return ownerModel;
  }

  static Future<ReviewModel?> getReview(String orderId) async {
    ReviewModel? reviewModel;

    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.review).doc(orderId).get();

      if (docSnapshot.data() != null) {
        reviewModel = ReviewModel.fromJson(docSnapshot.data()!);
      }
    } catch (e, stack) {
      developer.log("Error in getReview", error: e, stackTrace: stack);
      reviewModel = null;
    }

    return reviewModel;
  }

  static Future<List<dynamic>> getRejectOrderReason() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc('driver_reject_reason')
          .get();

      if (doc.data() != null) {
        // Access the 'reason' field instead of 'reasons'
        final reasons = doc.data()!["reasons"];

        return reasons != null ? List<dynamic>.from(reasons) : [];
      } else {
        return [];
      }
    } catch (e, stack) {
      developer.log("Error in getRejectOrderReason",
          error: e, stackTrace: stack);
      return [];
    }
  }

  static Future<List<DocumentModel>?> getDocumentsList() async {
    List<DocumentModel> documentList = [];

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.documents)
          .where('type', isEqualTo: 'Driver')
          .where('active', isEqualTo: true)
          .get();

      for (var element in querySnapshot.docs) {
        DocumentModel categoryModel = DocumentModel.fromJson(element.data());
        documentList.add(categoryModel);
      }
    } catch (e, stack) {
      developer.log("Error in getDocumentsList", error: e, stackTrace: stack);
      return null;
    }

    return documentList;
  }

  Future<CurrencyModel?> getCurrency() async {
    CurrencyModel? currencyModel;

    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.currencies)
          .where("active", isEqualTo: true)
          .limit(2)
          .get();

      if (querySnapshot.docs.length == 1) {
        currencyModel =
            CurrencyModel.fromJson(querySnapshot.docs.single.data());
      } else if (querySnapshot.docs.length > 1) {
        developer.log(
            "Multiple active currencies are configured; refusing to choose one.");
      }
    } catch (e, stack) {
      developer.log("Error in getCurrency", error: e, stackTrace: stack);
      return null;
    }

    return currencyModel;
  }

  Future<void> getAdminCommissionDriver() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data.containsKey("admin_commission_driver")) {
          AdminCommission adminCommission =
              AdminCommission.fromJson(data["admin_commission_driver"]);
          log("Driver commission map: ${data["admin_commission_driver"]}");
          if (adminCommission.active == true) {
            Constant.adminCommissionDriver = adminCommission;
          }
        }
      }
    } catch (e, stack) {
      developer.log('Error fetching admin commission: $e',
          error: e, stackTrace: stack);
    }
  }

  Future<void> getAdminCommissionVendor() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data.containsKey("admin_commission_vendor")) {
          AdminCommission adminCommission =
              AdminCommission.fromJson(data["admin_commission_vendor"]);
          log("Driver commission map: ${data["admin_commission_vendor"]}");
          if (adminCommission.active == true) {
            Constant.adminCommissionVendor = adminCommission;
          }
        }
      }
    } catch (e, stack) {
      developer.log('Error fetching admin commission: $e',
          error: e, stackTrace: stack);
    }
  }

  Future<void> getSettings() async {
    try {
      final response = await FirebaseFunctions.instance
          .httpsCallable("getPublicPartnerSettings")
          .call();
      final data = Map<String, dynamic>.from(response.data as Map);
      Constant.clientIdForGoogleLogin = data["clientIdForGoogleLogin"] ?? "";
      Constant.radius = data["radius"] ?? "50";
      Constant.minimumAmountToDeposit = data["minimum_amount_deposit"] ?? "100";
      Constant.minimumAmountToWithdrawal =
          data["minimum_amount_withdraw"] ?? "100";
      Constant.minimumAmountToOrderAccept =
          data["minimumAmountToOrderAccept"] ?? "0";
      Constant.termsAndConditions = data["termsAndConditions"] ?? "";
      Constant.privacyPolicy = data["privacyPolicy"] ?? "";
      Constant.aboutApp = data["aboutApp"] ?? "";
      Constant.secondsForOrderCancel = data["secondsForOrderCancel"] ?? "60";
      Constant.appName.value = data["appName"] ?? Constant.appName.value;
      Constant.appColor = data["driverAppColor"] ?? "";
      Constant.appMinVersion = data["driverAppMinVersion"] ?? "1.0.0";
      Constant.referralAmount = data["referral_Amount"] ?? "0";
      Constant.countryCode = data["countryCode"] ?? "";
      Constant.isDriverDocumentVerification =
          data["isDriverDocumentVerification"] == true;
      Constant.isDeliveryCharge = data["isDeliveryCharge"] == true;
      Constant.isSubscriptionEnable = data["isSubscriptionEnable"] == true;
      final mapSettings =
          Map<String, dynamic>.from(data["mapSettings"] as Map? ?? {});
      Constant.mapAPIKey = mapSettings["googleMapKey"] ?? "";
      Constant.selectedMap = mapSettings["mapType"] ?? "Google Map";
      Constant.statusModel =
          StatusModel.fromJson({"status": data["status"] ?? []});
    } catch (e, stack) {
      developer.log("Error fetching public partner settings",
          error: e, stackTrace: stack);
    }

    try {
      var value = await fireStore
          .collection(CollectionName.settings)
          .doc("help_support")
          .get();
      if (value.exists) {
        Constant.helpSupportReason = (value.data()!["reasons"] as List)
            .map((e) => HelpReasonModel.fromJson(e))
            .where((reason) => reason.type!.trim().toLowerCase() == "driver")
            .toList();
      }
    } catch (e) {
      developer.log('Error in getSettings "help_support": $e');
    }
  }

  static Future<GlobalValueModel?> getGlobalValueSetting() async {
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("globalValue")
          .get();
      if (value.exists) {
        return GlobalValueModel.fromJson(value.data()!);
      }
    } catch (e) {
      developer.log("Failed to get global value setting: $e");
    }
    return null;
  }

  static Future<bool?> setNotification(
      NotificationModel notificationModel) async {
    bool isAdded = false;
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.notification)
          .doc(notificationModel.id)
          .set(notificationModel.toJson(), SetOptions(merge: true)));
      // await fireStore.collection(CollectionName.notification).doc(notificationModel.id).set(notificationModel.toJson(), SetOptions(merge: true));
      isAdded = true;
    } catch (e, stack) {
      developer.log("Error in setNotification", error: e, stackTrace: stack);

      isAdded = false;
    }
    return isAdded;
  }

  static Future<bool> updateOrder(
    OrderModel bookingModel, {
    String? reason,
    String? deliveryOtp,
    String? action,
  }) async {
    // Server-authoritative order lifecycle: the strict Firestore rules deny
    // direct order writes. Legacy call sites mutate the order model to
    // express an intent (accept/reject/pickup/...); that intent is
    // translated here into the matching authorized server action.
    try {
      final String? resolvedAction =
          action ?? intentFromLegacyStatus(bookingModel);
      if (resolvedAction == null) {
        developer.log(
          'updateOrder: no authorized server action for status ${bookingModel.orderStatus}; direct write skipped.',
          error: 'unsupported-transition',
        );
        return false;
      }
      await OrderTransitionService().executeTransition(
        orderId: bookingModel.id.toString(),
        action: resolvedAction,
        driverId: (bookingModel.driverId ?? '').isEmpty
            ? null
            : bookingModel.driverId,
        reason: reason,
        deliveryOtp: deliveryOtp,
      );
      return true;
    } catch (error, stack) {
      developer.log('Error in updateOrder transition',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> deleteDriverAccount({String? driverId}) async {
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('deleteDriverAccount')
          .call<Map<String, dynamic>>(
              {if (driverId != null) 'driverId': driverId});
      return result.data['success'] == true;
    } catch (error, stack) {
      developer.log('Error requesting server-side driver account deletion',
          error: error, stackTrace: stack);
      return false;
    }
  }

  /// Maps a legacy client-side status intent to the server lifecycle action.
  static String? intentFromLegacyStatus(OrderModel model) {
    switch (model.orderStatus) {
      case OrderStatus.driverAccepted:
        return 'driver_accept';
      case OrderStatus.driverRejected:
        return 'driver_reject';
      case OrderStatus.driverPickup:
        return 'driver_pickup';
      case OrderStatus.orderComplete:
        return 'driver_report_delivery';
      default:
        return null;
    }
  }

  static Future<VendorModel?> getRestaurant(String uuid) async {
    VendorModel? restaurantModel;

    try {
      final doc =
          await fireStore.collection(CollectionName.vendors).doc(uuid).get();
      if (doc.exists) {
        restaurantModel = VendorModel.fromJson(doc.data()!);
      }
    } catch (error, stack) {
      developer.log("Error in getRestaurant", error: error, stackTrace: stack);
      restaurantModel = null;
    }
    return restaurantModel;
  }

  static Future<CustomerUserModel?> getCustomerUserData(String uuid) async {
    CustomerUserModel? userModel;

    try {
      final doc =
          await fireStore.collection(CollectionName.customers).doc(uuid).get();
      if (doc.exists) {
        userModel = CustomerUserModel.fromJson(doc.data()!);
      }
    } catch (error, stack) {
      developer.log("Error in getCustomerUserData",
          error: error, stackTrace: stack);
      userModel = null;
    }

    return userModel;
  }

  // ============================================================
  // Reward System
  // ============================================================

  static Future<RewardSettingModel?> getRewardSetting() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("reward_setting")
          .get();
      if (doc.exists && doc.data() != null) {
        return RewardSettingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      developer.log("Failed to fetch reward setting: $e");
      return null;
    }
  }

  static Future<BatchingSettingModel?> getBatchingSetting() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("batching_setting")
          .get();
      if (doc.exists && doc.data() != null) {
        return BatchingSettingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      developer.log("Failed to fetch batching setting: $e");
      return null;
    }
  }

  /// Credits [points] to the customer's reward balance and writes an
  /// "earned" reward_transaction record.
  static Future<bool> creditCustomerRewardPoints({
    required String customerId,
    required int points,
    required String orderId,
  }) async {
    if (points <= 0) return false;
    try {
      final customerRef =
          fireStore.collection(CollectionName.customers).doc(customerId);
      await _safeWrite(() => fireStore.runTransaction((txn) async {
            final snap = await txn.get(customerRef);
            if (!snap.exists) return;
            final data = snap.data() ?? {};
            final current =
                int.tryParse(data['rewardPoints']?.toString() ?? '0') ?? 0;
            txn.update(customerRef, {
              'rewardPoints': (current + points).toString(),
            });
          }));

      final txnId = const Uuid().v4();
      final reward = RewardTransactionModel(
        id: txnId,
        userId: customerId,
        type: RewardTransactionModel.typeEarned,
        points: points,
        orderId: orderId,
        note:
            "Earned from order #${orderId.length > 6 ? orderId.substring(0, 6) : orderId}",
        createdAt: Timestamp.now(),
      );
      await _safeWrite(() => fireStore
          .collection(CollectionName.rewardTransaction)
          .doc(txnId)
          .set(reward.toJson()));
      return true;
    } catch (e) {
      developer.log("Failed to credit reward points: $e");
      return false;
    }
  }

  static Future<List<ReviewModel>?> getDriverReview(String driverId) async {
    List<ReviewModel> reviewModelList = [];

    try {
      final snapshot = await fireStore
          .collection(CollectionName.review)
          .where("driverId", isEqualTo: driverId)
          .where('type', isEqualTo: Constant.driver)
          .get();

      for (var element in snapshot.docs) {
        ReviewModel reviewModel = ReviewModel.fromJson(element.data());
        reviewModelList.add(reviewModel);
      }
    } catch (e, stack) {
      developer.log("Error in getDriverReview", error: e, stackTrace: stack);
      return null;
    }
    return reviewModelList;
  }

  static Future<List<OnboardingScreenModel>> getOnboardingDataList() async {
    List<OnboardingScreenModel> onboardingList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.onboardingScreen)
          .where('status', isEqualTo: true)
          .where('type', isEqualTo: 'driver')
          .orderBy('createdAt', descending: false)
          .get();
      for (var element in snapshot.docs) {
        onboardingList.add(OnboardingScreenModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to fetch Onboarding list: $e");
    }
    return onboardingList;
  }

  static Future<ReferralModel?> getReferral() async {
    ReferralModel? referralModel;
    await fireStore
        .collection(CollectionName.referral)
        .doc(FireStoreUtils.getCurrentUid())
        .get()
        .then((value) {
      if (value.exists) {
        referralModel = ReferralModel.fromJson(value.data()!);
      }
    }).catchError((error) {
      developer.log("Failed to get Referral: $error");
      referralModel = null;
    });
    return referralModel;
  }

  static Future<ReferralModel?> getReferralUserByCode(
      String referralCode) async {
    ReferralModel? referralModel;
    try {
      await fireStore
          .collection(CollectionName.referral)
          .where("referralCode", isEqualTo: referralCode)
          .get()
          .then((value) {
        referralModel = ReferralModel.fromJson(value.docs.first.data());
      });
    } catch (e, s) {
      developer.log('FireStoreUtils.firebaseCreateNewUser $e $s');
      return null;
    }
    return referralModel;
  }

  static Future<String?> referralAdd(ReferralModel referral) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.referral)
          .doc(referral.userId)
          .set(referral.toJson()));
      // await fireStore.collection(CollectionName.referral).doc(referral.userId).set(referral.toJson());
    } catch (e, s) {
      developer.log('add referral error:  $e $s');
      return null;
    }
    return null;
  }

  static Future<bool?> checkReferralCodeValidOrNot(String referralCode) async {
    bool? isExit;
    try {
      await fireStore
          .collection(CollectionName.referral)
          .where("referralCode", isEqualTo: referralCode)
          .get()
          .then((value) {
        if (value.size > 0) {
          isExit = true;
        } else {
          isExit = false;
        }
      });
    } catch (e, s) {
      developer.log('FireStoreUtils.firebaseCreateNewUser $e $s');
      return false;
    }
    return isExit;
  }

  static Future<bool?> updateWalletForReferral({
    required String userId,
    required String amount,
    required String role,
  }) async {
    bool isAdded = false;

    // 3 Roles Support
    String collection;
    if (role == Constant.user) {
      collection = CollectionName.customers;
    } else if (role == Constant.driver) {
      collection = CollectionName.driver;
    } else if (role == Constant.owner) {
      collection = CollectionName.owner;
    } else {
      collection = CollectionName.customers;
    }

    final docSnapshot = await FirebaseFirestore.instance
        .collection(collection)
        .doc(userId)
        .get();

    if (docSnapshot.exists) {
      double currentWalletAmount = double.tryParse(
              docSnapshot.data()?['walletAmount']?.toString() ?? '0') ??
          0;
      double updatedWalletAmount = currentWalletAmount + double.parse(amount);

      await FirebaseFirestore.instance
          .collection(collection)
          .doc(userId)
          .update({
        'walletAmount': updatedWalletAmount.toStringAsFixed(2),
      }).then((value) {
        isAdded = true;
      }).catchError((error) {
        developer.log('Error updating wallet for referral: $error');
        isAdded = false;
      });
    } else {
      developer.log("User not found in $collection collection for ID: $userId");
    }
    return isAdded;
  }

  static Future<OrderModel?> getOrderByOrderId(String uuid) async {
    OrderModel? orderModel;
    try {
      DocumentSnapshot snapshot =
          await fireStore.collection(CollectionName.orders).doc(uuid).get();
      if (snapshot.exists) {
        orderModel =
            OrderModel.fromJson(snapshot.data() as Map<String, dynamic>);
      }
    } catch (error, stack) {
      developer.log('Error Customer fetching user profile: $error',
          error: error, stackTrace: stack);
      orderModel = null;
    }
    return orderModel;
  }

  static Future<bool> addHelpSupport(HelpSupportModel helpSupportModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.helpSupportChat)
          .doc(helpSupportModel.id)
          .set(helpSupportModel.toJson()));
      // await fireStore.collection(CollectionName.helpSupportChat).doc(helpSupportModel.id).set(helpSupportModel.toJson());
      return true;
    } catch (error) {
      developer.log("Failed to add Support Ticket: $error");
      return false;
    }
  }

  static Future<HelpSupportModel?> getHelpSupportById(String uuid) async {
    HelpSupportModel? orderModel;
    try {
      DocumentSnapshot snapshot = await fireStore
          .collection(CollectionName.helpSupportChat)
          .doc(uuid)
          .get();
      if (snapshot.exists) {
        orderModel =
            HelpSupportModel.fromJson(snapshot.data() as Map<String, dynamic>);
      }
    } catch (error, stack) {
      developer.log('Error Customer fetching user profile: $error',
          error: error, stackTrace: stack);
      orderModel = null;
    }
    return orderModel;
  }

  static Future<EmployeeModel?> getEmployeeProfile(String uuid) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.admin).doc(uuid).get();
      if (doc.exists) {
        return EmployeeModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Failed to get driver profile: $e");
    }
    return null;
  }

  static Future<EmployeeModel?> getAdminProfile() async {
    try {
      var doc = await fireStore
          .collection(CollectionName.admin)
          .where("roleId", isEqualTo: Constant.adminRoleId)
          .limit(1)
          .get();
      if (doc.docs.isNotEmpty) {
        return EmployeeModel.fromJson(doc.docs.first.data());
      }
    } catch (e) {
      developer.log("Failed to get driver profile: $e");
    }
    return null;
  }

  static Future<List<OrderModel>?> getLastCompletedOrder() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await fireStore
          .collection(CollectionName.orders)
          .where('driverId', isEqualTo: getCurrentUid())
          .where('orderStatus', whereIn: [
            OrderStatus.orderComplete,
            OrderStatus.lifecycleCompleted
          ])
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      return snapshot.docs.map((e) => OrderModel.fromJson(e.data())).toList();
    } catch (e) {
      return null;
    }
  }

  static Future<VendorModel?> getVendorUserData(String uuid) async {
    VendorModel? userModel;

    try {
      final doc =
          await fireStore.collection(CollectionName.vendors).doc(uuid).get();
      if (doc.exists) {
        userModel = VendorModel.fromJson(doc.data()!);
      }
    } catch (error, stack) {
      developer.log("Error in getCustomerUserData",
          error: error, stackTrace: stack);
      userModel = null;
    }

    return userModel;
  }

  static Future<List<HelpSupportModel>?>
      getCompletedSupportTicketsByUser() async {
    try {
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await FirebaseFirestore.instance
              .collection(CollectionName.helpSupportChat)
              .where('userId', isEqualTo: getCurrentUid())
              .where('type', isEqualTo: Constant.driver)
              .get();

      return querySnapshot.docs
          .map((e) => HelpSupportModel.fromJson(e.data()))
          .toList();
    } catch (e) {
      log("getCompletedSupportTicketsByUser Error: $e");
      return null;
    }
  }

  static Future<List<ZoneModel>> getZoneList() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.zones)
          .where("status", isEqualTo: true)
          .get();
      List<ZoneModel> zones = snapshot.docs.map((doc) {
        return ZoneModel.fromJson(doc.data());
      }).toList();
      return zones;
    } catch (error, stackTrace) {
      developer.log("Error fetching zones",
          error: error, stackTrace: stackTrace);
      return [];
    }
  }
}
