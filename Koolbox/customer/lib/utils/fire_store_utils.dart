// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:customer/app/models/admin_commission.dart';
import 'package:customer/app/models/banner_model.dart';
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/category_model.dart';
import 'package:customer/app/models/coupon_model.dart';
import 'package:customer/app/models/cuisine_model.dart';
import 'package:customer/app/models/driver_user_model.dart';
import 'package:customer/app/models/employee_model.dart';
import 'package:customer/app/models/global_value_model.dart';
import 'package:customer/app/models/help_support_model.dart';
import 'package:customer/app/models/language_model.dart';
import 'package:customer/app/models/notification_model.dart';
import 'package:customer/app/models/onboarding_model.dart';
import 'package:customer/app/models/owner_model.dart';
import 'package:customer/app/models/platform_fee_setting_model.dart';
import 'package:customer/app/models/reward_setting_model.dart';
import 'package:customer/app/models/reward_transaction_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/referral_model.dart';
import 'package:customer/app/models/transaction_log_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/review_model.dart';
import 'package:customer/app/models/sub_category_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/models/wallet_transaction_model.dart';
import 'package:customer/app/models/zone_model.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/dependency/geoflutterfire/src/geoflutterfire.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../app/models/currency_model.dart';
import '../constant/collection_name.dart';

class FireStoreUtils {
  static final FirebaseFirestore fireStore = FirebaseFirestore.instance;
  static final Map<String, Future<String?>> _deliveryOtpFutures = {};

  static Future<String?> getOrderDeliveryOtp(String orderId) {
    final id = orderId.trim();
    if (id.isEmpty) return Future<String?>.value(null);
    return _deliveryOtpFutures.putIfAbsent(id, () async {
      try {
        final response =
            await FirebaseFunctions.instanceFor(region: 'us-central1')
                .httpsCallable('getOrderDeliveryOtp')
                .call<Map<String, dynamic>>({'orderId': id});
        final otp = response.data['otp'];
        return otp is String && RegExp(r'^\d{4}$').hasMatch(otp) ? otp : null;
      } catch (error, stack) {
        _deliveryOtpFutures.remove(id);
        developer.log('Unable to load order delivery code',
            error: error, stackTrace: stack);
        return null;
      }
    });
  }

  static String? getCurrentUid() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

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

  static Future<bool> userExistOrNot(String uid) async {
    try {
      // Try cache first, fall back to server if not in cache
      var value =
          await fireStore.collection(CollectionName.customers).doc(uid).get();
      return value.exists;
    } catch (e) {
      developer.log("Failed to check user exist: $e");
      return false;
    }
  }

  static Future<bool> isLogin() async {
    try {
      if (FirebaseAuth.instance.currentUser != null) {
        return await userExistOrNot(FirebaseAuth.instance.currentUser!.uid);
      }
    } catch (e) {
      developer.log("Failed to check login status: $e");
    }
    return false;
  }

  static Future<bool> setNotification(
      NotificationModel notificationModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.notification)
          .doc(notificationModel.id)
          .set(notificationModel.toJson(), SetOptions(merge: false)));
      return true;
    } catch (e) {
      developer.log("Failed to update user notification: $e");
      return false;
    }
  }

  Future<void> getSettings() async {
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('getPublicCustomerSettings')
          .call<Map<String, dynamic>>();
      final data = result.data;
      if (data.isNotEmpty) {
        Constant.radius = data["radius"] ?? "50";
        Constant.minimumAmountToDeposit =
            data["minimum_amount_deposit"] ?? "100";
        Constant.minimumAmountToWithdrawal =
            data["minimum_amount_withdraw"] ?? "100";
        Constant.clientIdForGoogleLogin =
            data["clientIdForGoogleLogin"]?.toString() ?? "";
        Constant.termsAndConditions = data["termsAndConditions"];
        Constant.aboutApp = data["aboutApp"];
        Constant.privacyPolicy = data["privacyPolicy"];
        Constant.appName.value = Constant.displayName;
        Constant.appColor = data["customerAppColor"];
        Constant.appMinVersion = data["customerAppMinVersion"];
        Constant.isSelfDelivery = data["isSelfDelivery"] ?? false;
        Constant.referralAmount = data["referral_Amount"];
        Constant.countryCode = data["countryCode"];
        Constant.isDeliveryCharge = data["isDeliveryCharge"] ?? false;
        Constant.isSubscriptionEnable = data["isSubscriptionEnable"];
        final mapSettings = data["mapSettings"] as Map<String, dynamic>?;

        if (mapSettings != null) {
          Constant.googleMapKey = mapSettings["googleMapKey"] ?? "";
          Constant.selectedMap = "OSM Map";
        }
      }
    } catch (e) {
      developer.log('Error loading public customer settings: $e');
    }

    try {
      var value = await fireStore
          .collection(CollectionName.settings)
          .doc("help_support")
          .get();
      if (value.exists) {
        Constant.helpSupportReason = (value.data()!["reasons"] as List)
            .map((e) => HelpReasonModel.fromJson(e))
            .where((reason) => reason.type!.trim().toLowerCase() == "customer")
            .toList();
      }
    } catch (e) {
      developer.log('Error in getSettings "help_support": $e');
    }

    try {
      var value = await fireStore
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      final data = value.data()!;
      try {
        AdminCommission driverCommission =
            AdminCommission.fromJson(data["admin_commission_driver"]);
        if (driverCommission.active == true) {
          Constant.adminCommissionDriver = driverCommission;
        }
      } catch (e) {
        developer.log("Driver commission parse error: $e");
      }
    } catch (e) {
      developer.log('Error in getSettings "admin_commission": $e');
    }

    try {
      var value = await fireStore
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      final data = value.data()!;
      try {
        AdminCommission vendorCommission =
            AdminCommission.fromJson(data["admin_commission_vendor"]);
        if (vendorCommission.active == true) {
          Constant.adminCommissionVendor = vendorCommission;
        }
      } catch (e) {
        developer.log("Driver commission parse error: $e");
      }
    } catch (e) {
      developer.log('Error in getSettings "admin_commission": $e');
    }

    try {
      var value = await fireStore
          .collection(CollectionName.settings)
          .doc("cancelling_reason")
          .get();
      if (value.exists) {
        Constant.cancellationReason = value.data()!["reasons"];
      }
    } catch (e) {
      developer.log('Error in getSettings "cancelling_reason": $e');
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

  static Future<PlatFormFeeSettingModel?> getPlatFormFeeSetting() async {
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("platform_fee_settings")
          .get();
      if (value.exists && value.data() != null) {
        PlatFormFeeSettingModel setting =
            PlatFormFeeSettingModel.fromJson(value.data()!);
        Constant.platFormFeeSetting = setting;
        return setting;
      }
    } catch (e, stack) {
      developer.log("Failed to get PlatFormFee setting: $e",
          error: e, stackTrace: stack);
    }

    return null;
  }

  static Future<List<LanguageModel>> getLanguage() async {
    List<LanguageModel> languageModelList = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.languages)
          .where("active", isEqualTo: true)
          .get();

      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          languageModelList.add(LanguageModel.fromJson(data));
        } else {
          developer.log("getLanguage: data is null for a document");
        }
      }
    } catch (e) {
      developer.log("Error fetching languages: $e");
    }
    return languageModelList;
  }

  Future<CurrencyModel?> getCurrency() async {
    try {
      final value = await fireStore
          .collection(CollectionName.currencies)
          .where("active", isEqualTo: true)
          .limit(2)
          .get();

      if (value.docs.length == 1) {
        return CurrencyModel.fromJson(value.docs.single.data());
      }
      if (value.docs.length > 1) {
        developer.log(
            "Multiple active currencies are configured; refusing to choose one.");
      }
    } catch (e) {
      developer.log("Error fetching currency: $e");
    }
    return null;
  }

  static Future<List<CategoryModel>> getCategoryList() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.category)
          .where("active", isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => CategoryModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      developer.log("Error fetching category list: $e");
      return [];
    }
  }

  static Future<List<SubCategoryModel>> getSubCategoryList(
      String? categoryId) async {
    List<SubCategoryModel> subCategoryList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.sub_category)
          .where("categoryId", isEqualTo: categoryId)
          .get();

      for (var element in snapshot.docs) {
        subCategoryList.add(SubCategoryModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Error fetching subcategories: $e");
    }
    return subCategoryList;
  }

  static Future<List<CuisineModel>> getCuisineList() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.cuisine)
          .where("active", isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => CuisineModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      developer.log("Error fetching Cuisine list: $e");
      return [];
    }
  }

  static Future<List<ProductModel>> getProductList() async {
    List<ProductModel> productList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.product)
          .where("inStock", isEqualTo: true)
          .get();

      for (var element in snapshot.docs) {
        productList.add(ProductModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Error fetching products: $e");
    }
    return productList;
  }

  static Future<List<VendorModel>> getRestaurantByCuisine(String cuisineId,
      {required double latitude,
      required double longitude,
      double? radiusKm}) async {
    List<VendorModel> restaurantList = [];

    // Firestore query without radius restriction
    Query<Map<String, dynamic>> query = fireStore
        .collection(CollectionName.vendors)
        .where("active", isEqualTo: true)
        .where("isOnline", isEqualTo: true)
        .where('cuisineId', isEqualTo: cuisineId);

    QuerySnapshot<Map<String, dynamic>> snapshot = await query.get();

    List<Future<VendorModel?>> futures = snapshot.docs.map(
      (doc) async {
        VendorModel vendorModel = VendorModel.fromJson(doc.data());

        if (Constant.isSubscriptionEnable == true) {
          OwnerModel? ownerModel = await FireStoreUtils.getOwnerProfile(
              vendorModel.ownerId.toString());
          if (ownerModel == null) return null;
          if (ownerModel.subscriptionExpiryDate != null) {
            if (ownerModel.subscriptionExpiryDate!
                .toDate()
                .isBefore(DateTime.now())) {
              return null;
            }
          }
          int remaining =
              int.tryParse(ownerModel.remainingOrders.toString()) ?? 0;
          if (remaining != -1 && remaining <= 0) {
            return null;
          }
        }

        if (vendorModel.position != null &&
            vendorModel.position!.geoPoint != null) {
          GeoPoint? point = vendorModel.position!.geoPoint;

          double distance = _calculateDistance(
            latitude,
            longitude,
            point!.latitude,
            point.longitude,
          );
          if (radiusKm == null || distance <= radiusKm) {
            vendorModel.distance = distance;
            return vendorModel;
          }
        }

        return null;
      },
    ).toList();

    List<VendorModel?> results = await Future.wait(futures);

    restaurantList = results.whereType<VendorModel>().toList();

    // Sort by nearest
    restaurantList.sort((a, b) => a.distance!.compareTo(b.distance!));

    return restaurantList;
  }

  static Future<ProductModel?> getProductByID(String productId) async {
    try {
      var doc = await fireStore
          .collection(CollectionName.product)
          .doc(productId)
          .get();
      if (doc.exists) {
        return ProductModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Failed to get product by ID: $e");
    }
    return null;
  }

  static Future<OwnerModel?> getOwnerProfile(String uuid) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.owner).doc(uuid).get();
      if (doc.exists) {
        return OwnerModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Failed to get owner profile: $e");
    }
    return null;
  }

  static Future<UserModel?> getUserProfile(String uuid) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.customers).doc(uuid).get();
      if (doc.exists) {
        UserModel user = UserModel.fromJson(doc.data()!);
        Constant.userModel = user;
        return user;
      }
      return null;
    } catch (e) {
      developer.log("Failed to get user profile: $e");
    }
    return null;
  }

  static Future<bool> updateProduct(ProductModel productModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.product)
          .doc(productModel.id)
          .set(productModel.toJson()));
      return true;
    } catch (e) {
      developer.log("Failed to update product: $e");
      return false;
    }
  }

  static Future<bool> updateRestaurant(VendorModel restaurantModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.vendors)
          .doc(restaurantModel.id)
          .set(restaurantModel.toJson()));
      // await fireStore.collection(CollectionName.vendors).doc(restaurantModel.id).set(restaurantModel.toJson());
      return true;
    } catch (e) {
      developer.log("Failed to update restaurant: $e");
      return false;
    }
  }

  static Future<bool> updateUser(UserModel userModel) async {
    try {
      // merge: true preserves fields not present in the payload (e.g. wallet
      // balance, reward points, addresses) and avoids a full-document overwrite
      // that the strict firestore.rules would otherwise deny.
      await _safeWrite(() => fireStore
          .collection(CollectionName.customers)
          .doc(userModel.id)
          .set(userModel.toJson(), SetOptions(merge: true)));
      Constant.userModel = userModel;
      return true;
    } catch (e) {
      developer.log("Failed to update user: $e");
      return false;
    }
  }

  static Future<VendorModel?> getRestaurant(String uuid) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.vendors).doc(uuid).get();
      if (doc.exists) {
        return VendorModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Failed to get restaurant: $e");
    }
    return null;
  }

  static Future<List<VendorModel>> getAllRestaurant(
      {required double latitude,
      required double longitude,
      required double radiusKm}) async {
    final geo = Geoflutterfire();

    final center = geo.point(latitude: latitude, longitude: longitude);

    final double effectiveRadius =
        Constant.restaurantDistanceType.toLowerCase() == "miles"
            ? radiusKm * 0.621371
            : radiusKm;

    developer.log(
        "🔎 getAllRestaurant: center=($latitude,$longitude) radiusKm=$radiusKm effective=$effectiveRadius (${Constant.restaurantDistanceType})");

    List<VendorModel> restaurantList = [];

    try {
      // 🔥 Only fetch nearby vendors
      var stream = geo
          .collection(
              collectionRef: fireStore.collection(CollectionName.vendors))
          .within(
              center: center,
              radius: effectiveRadius,
              field: 'position',
              strictMode: true);

      final docs = await stream.first;
      developer.log(
          "🔎 geoflutterfire returned ${docs.length} vendor doc(s) within $effectiveRadius (strictMode=true)");

      // Diagnostic: if geo returned nothing, do a fallback raw fetch to
      // see whether the vendors collection actually has docs and what
      // shape their `position` field has. This makes broken/missing
      // geohashes visible in logs.
      if (docs.isEmpty) {
        final raw =
            await fireStore.collection(CollectionName.vendors).limit(5).get();
        developer
            .log("🩺 fallback raw vendor sample: ${raw.docs.length} doc(s)");
        for (final d in raw.docs) {
          final m = d.data();
          final pos = m['position'];
          developer.log(
              "🩺  vendor ${d.id}: active=${m['active']} isOnline=${m['isOnline']} "
              "position.geohash=${pos is Map ? pos['geohash'] : 'MISSING'} "
              "position.geopoint=${pos is Map ? pos['geopoint'] : 'MISSING'}");
        }
        return [];
      }

      // ⚡ First pass — filter active/online vendors and collect ownerIds
      final List<MapEntry<VendorModel, Map<String, dynamic>>> candidates = [];
      final Set<String> ownerIds = {};

      for (final doc in docs) {
        final data = doc.data();
        if (data == null) continue;

        if (data['active'] != true) {
          developer.log("⏭️ ${doc.id} skipped: active=${data['active']}");
          continue;
        }
        if (data['isOnline'] != true) {
          developer.log("⏭️ ${doc.id} skipped: isOnline=${data['isOnline']}");
          continue;
        }

        VendorModel vendorModel = VendorModel.fromJson(data);
        candidates.add(MapEntry(vendorModel, data));
        final oid = vendorModel.ownerId?.toString() ?? '';
        if (oid.isNotEmpty) ownerIds.add(oid);
      }

      // Batch-fetch owner docs for subscription check (max 10 per Firestore 'in' query)
      Map<String, Map<String, dynamic>> ownerDataMap = {};
      if (Constant.isSubscriptionEnable == true && ownerIds.isNotEmpty) {
        final ownerIdList = ownerIds.toList();
        for (int i = 0; i < ownerIdList.length; i += 10) {
          final batch = ownerIdList.sublist(
              i, i + 10 > ownerIdList.length ? ownerIdList.length : i + 10);
          final snap = await fireStore
              .collection(CollectionName.owner)
              .where(FieldPath.documentId, whereIn: batch)
              .get();
          for (final d in snap.docs) {
            ownerDataMap[d.id] = d.data();
          }
        }
      }

      // Second pass — subscription check + distance
      for (final entry in candidates) {
        final vendorModel = entry.key;

        if (Constant.isSubscriptionEnable == true) {
          final oid = vendorModel.ownerId?.toString() ?? '';
          final ownerData = ownerDataMap[oid];
          if (ownerData != null) {
            if (ownerData['subscriptionExpiryDate'] != null) {
              DateTime expiry =
                  (ownerData['subscriptionExpiryDate'] as Timestamp).toDate();
              if (expiry.isBefore(DateTime.now())) continue;
            }
            int remaining =
                int.tryParse(ownerData['remainingOrders']?.toString() ?? '0') ??
                    0;
            if (remaining != -1 && remaining <= 0) continue;
          }
        }

        GeoPoint point = vendorModel.position!.geoPoint!;
        double distance = _calculateDistance(
            latitude, longitude, point.latitude, point.longitude);

        vendorModel.distance = distance;
        restaurantList.add(vendorModel);
      }

      // ✅ Sort nearest first
      restaurantList.sort((a, b) => a.distance!.compareTo(b.distance!));

      return restaurantList;
    } catch (e) {
      debugPrint("Error: $e");
      return [];
    }
  }

  static double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadiusKm = 6371;
    const double earthRadiusMiles = 3958.8;

    final double radius =
        Constant.restaurantDistanceType.toLowerCase() == "miles"
            ? earthRadiusMiles
            : earthRadiusKm;

    double dLat = _degToRad(lat2 - lat1);
    double dLon = _degToRad(lon2 - lon1);

    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return radius * c;
  }

  static double _degToRad(double deg) => deg * (pi / 180);

  static Future<List<WalletTransactionModel>> getWalletTransaction() async {
    List<WalletTransactionModel> walletTransactionModelList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.walletTransaction)
          .where('userId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where('type', isEqualTo: Constant.user)
          .orderBy('createdDate', descending: true)
          .get();

      for (var element in snapshot.docs) {
        walletTransactionModelList
            .add(WalletTransactionModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Error fetching wallet transactions: $e");
    }
    return walletTransactionModelList;
  }

  static Future<bool> setWalletTransaction(
      WalletTransactionModel walletTransactionModel) async {
    developer.log(
        "Blocked direct wallet transaction write; use the wallet Cloud Function.");
    return false;
  }

  static Future<bool> setTransactionLog(
      TransactionLogModel transactionLogModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.transactionLog)
          .doc(transactionLogModel.id)
          .set(transactionLogModel.toJson(), SetOptions(merge: true)));
      // await fireStore.collection(CollectionName.transactionLog).doc(transactionLogModel.id).set(transactionLogModel.toJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      developer.log("Failed to set transaction log: $e");
      return false;
    }
  }

  static Future<bool> updateUserWallet({required String amount}) async {
    developer.log(
        "Blocked direct user wallet mutation; use the wallet Cloud Function.");
    return false;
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
        final setting = RewardSettingModel.fromJson(doc.data()!);
        Constant.rewardSetting = setting;
        return setting;
      }
      Constant.rewardSetting = null;
      return null;
    } catch (e) {
      developer.log("Failed to fetch reward setting: $e");
      return null;
    }
  }

  static Future<List<RewardTransactionModel>> getRewardTransactions() async {
    final List<RewardTransactionModel> list = [];
    final uid = getCurrentUid();
    if (uid == null) return list;
    try {
      final snapshot = await fireStore
          .collection(CollectionName.rewardTransaction)
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();
      for (final doc in snapshot.docs) {
        list.add(RewardTransactionModel.fromJson(doc.data()));
      }
    } catch (e) {
      developer.log("Failed to fetch reward transactions: $e");
    }
    return list;
  }

  static Future<bool> setRewardTransaction(RewardTransactionModel txn) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.rewardTransaction)
          .doc(txn.id)
          .set(txn.toJson()));
      return true;
    } catch (e) {
      developer.log("Failed to set reward transaction: $e");
      return false;
    }
  }

  /// Adds [delta] points to the current user's reward balance.
  /// Positive credits, negative debits.
  static Future<bool> updateUserRewardPoints({required int delta}) async {
    final uid = getCurrentUid();
    if (uid == null) return false;
    try {
      final user = await getUserProfile(uid);
      if (user == null) return false;
      final current = int.tryParse(user.rewardPoints ?? '0') ?? 0;
      final next = current + delta;
      user.rewardPoints = (next < 0 ? 0 : next).toString();
      return await updateUser(user);
    } catch (e) {
      developer.log("Failed to update reward points: $e");
      return false;
    }
  }

  /// Redeems [pointsToRedeem] points and credits the resulting wallet
  /// amount. Returns the credited amount on success, null on failure.
  static Future<double?> redeemPointsToWallet(
      {required int pointsToRedeem,
      required RewardSettingModel setting}) async {
    developer.log(
        "Blocked direct reward-to-wallet mutation; trusted redemption is not enabled.");
    return null;
  }

  static Future<List<BannerModel>> getBannerList() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.banner)
          .where('isEnable', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) => BannerModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      developer.log("Failed to fetch banner list: $e");
      return [];
    }
  }

  static Future<List<ProductModel>> getProductRestaurantWise(
      String? restaurantId) async {
    List<ProductModel> productList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.product)
          .where("vendorId", isEqualTo: restaurantId)
          .where("inStock", isEqualTo: true)
          .get();

      for (var element in snapshot.docs) {
        productList.add(ProductModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to fetch products by restaurant: $e");
    }
    return productList;
  }

  static Future<ProductModel?> getProductByProductId(String productId) async {
    ProductModel? productModel;
    try {
      var snapshot = await fireStore
          .collection(CollectionName.product)
          .where("inStock", isEqualTo: true)
          .where('id', isEqualTo: productId)
          .get();

      for (var element in snapshot.docs) {
        productModel = ProductModel.fromJson(element.data());
      }
    } catch (e) {
      developer.log("Failed to get product by productId: $e");
    }
    return productModel;
  }

  static Future<List<ProductModel>> getProductsFromVendorsWithSearch({
    required List<String> vendorIds, // kept for structure consistency
    required String query,
  }) async {
    List<ProductModel> productList = [];

    try {
      if (query.trim().isEmpty) return productList;

      query = query.toLowerCase().trim();

      // ✅ Fetch all products whose `searchKeywords` contains the query
      var productsSnapshot = await FirebaseFirestore.instance
          .collection(CollectionName.product)
          .where("inStock", isEqualTo: true)
          .where("searchKeywords", arrayContains: query)
          .get();

      for (var doc in productsSnapshot.docs) {
        final product = ProductModel.fromJson(doc.data());

        // ✅ If you still want to filter by vendors (optional)
        if (vendorIds.isEmpty || vendorIds.contains(product.vendorId)) {
          productList.add(product);
        }
      }
    } catch (e, stack) {
      developer.log('❌ Error fetching products with search: $e',
          error: e, stackTrace: stack);
    }

    return productList;
  }

  static Future<List<CouponModel>> getRestaurantOffer(
      String restaurantID) async {
    List<CouponModel> couponModelList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.coupon)
          .where('isVendorOffer', isEqualTo: true)
          .where('vendorId', isEqualTo: restaurantID)
          .get();

      for (var element in snapshot.docs) {
        couponModelList.add(CouponModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to fetch restaurant offers: $e");
    }
    return couponModelList;
  }

  static Future<List<VendorModel>> getFavouriteRestaurant() async {
    List<VendorModel> favouriteRestaurantList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.vendors)
          .where("active", isEqualTo: true)
          .where("isOnline", isEqualTo: true)
          .where("likedUser", arrayContains: FireStoreUtils.getCurrentUid())
          .get();
      developer.log("Favourite Restaurants Count: ${snapshot.docs.length}");
      for (var element in snapshot.docs) {
        favouriteRestaurantList.add(VendorModel.fromJson(element.data()));
      }
    } catch (e, stack) {
      developer.log("Failed to get favourite restaurants: $e",
          stackTrace: stack);
    }
    return favouriteRestaurantList;
  }

  static Future<List<ProductModel>> getFavouriteDishes() async {
    List<ProductModel> favouriteDishList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.product)
          .where("inStock", isEqualTo: true)
          .where("likedUser", arrayContains: FireStoreUtils.getCurrentUid())
          .get();
      developer.log("Favourite Dishes Count: ${snapshot.docs.length}");
      for (var element in snapshot.docs) {
        favouriteDishList.add(ProductModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to get favourite dishes: $e");
    }
    return favouriteDishList;
  }

  static Stream<QuerySnapshot> getNotificationList() {
    return fireStore
        .collection(CollectionName.notification)
        .where('customerId', isEqualTo: FireStoreUtils.getCurrentUid())
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true);
  }

  static Future<bool> setOrder(OrderModel bookingModel) async {
    developer
        .log("Direct order writes are disabled; use the createOrder callable.");
    return false;
  }

  static Future<List<OrderModel>> getOrderListForStatement(
      DateTimeRange? dateTimeRange) async {
    List<OrderModel> orderList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.orders)
          .where('customerId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: dateTimeRange!.start,
            isLessThan: dateTimeRange.end,
          )
          .orderBy('createdAt', descending: true)
          .get();

      for (var element in snapshot.docs) {
        orderList.add(OrderModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to get order list for statement: $e");
    }
    return orderList;
  }

  Future<List<TaxModel>> getTaxList() async {
    List<TaxModel> taxList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.countryTax)
          .where('country', isEqualTo: Constant.country)
          .where('active', isEqualTo: true)
          .get();

      for (var element in snapshot.docs) {
        taxList.add(TaxModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log("Failed to get tax list: $e");
    }
    return taxList;
  }

  // Reads the global tax calculation mode from settings/globalValue.taxMode.
  // Returns "order_wise" (default) or "product_wise". Missing doc or field
  // falls back to "order_wise" to preserve legacy behavior.
  static Future<String> getTaxMode() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("globalValue")
          .get();
      if (doc.exists && doc.data() != null) {
        final mode = (doc.data()!['taxMode'] ?? 'order_wise').toString();
        if (mode == 'product_wise' || mode == 'order_wise') return mode;
      }
    } catch (e) {
      developer.log("Failed to fetch tax mode: $e");
    }
    return 'order_wise';
  }

  static Stream<Map<String, List<OrderModel>>> getAllOrderList() {
    List<String> pendingStatuses = [
      OrderStatus.orderPending,
      OrderStatus.orderAccepted,
      OrderStatus.orderOnReady,
      OrderStatus.driverAccepted,
      OrderStatus.driverAssigned,
      OrderStatus.driverPickup
    ];

    List<String> cancelledStatuses = [
      OrderStatus.orderCancel,
      OrderStatus.orderRejected
    ];

    return fireStore
        .collection(CollectionName.orders)
        .where("customerId", isEqualTo: FireStoreUtils.getCurrentUid())
        .orderBy("createdAt", descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
      List<OrderModel> pendingOrders = [];
      List<OrderModel> completedOrders = [];
      List<OrderModel> cancelledOrders = [];

      for (var doc in snapshot.docs) {
        OrderModel bookingModel = OrderModel.fromJson(doc.data());
        String status = bookingModel.orderStatus.toString();

        if (pendingStatuses.contains(status)) {
          pendingOrders.add(bookingModel);
        } else if (status == OrderStatus.orderComplete) {
          completedOrders.add(bookingModel);
        } else if (cancelledStatuses.contains(status)) {
          cancelledOrders.add(bookingModel);
        }
      }

      return {
        'pendingOrders': pendingOrders,
        'completedOrders': completedOrders,
        'cancelledOrders': cancelledOrders,
      };
    });
  }

  static Future<List<CouponModel>> getCoupon() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.coupon)
          .where("active", isEqualTo: true)
          .where("isPrivate", isEqualTo: false)
          .where('expireAt', isGreaterThanOrEqualTo: Timestamp.now())
          .get();

      return snapshot.docs.map((e) => CouponModel.fromJson(e.data())).toList();
    } catch (e, s) {
      developer.log("Failed to get coupons: $e", stackTrace: s);
      return [];
    }
  }

  static Future<DriverUserModel?> getDriverUserProfile(String uuid) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.driver).doc(uuid).get();
      if (doc.exists) {
        return DriverUserModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Failed to get driver profile: $e");
    }
    return null;
  }

  static Future<bool> setReview(ReviewModel reviewModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.review)
          .doc(reviewModel.id)
          .set(reviewModel.toJson(), SetOptions(merge: true)));
      // await fireStore.collection(CollectionName.review).doc(reviewModel.id).set(reviewModel.toJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      developer.log("Failed to set review: $e");
      return false;
    }
  }

  static Future<ReviewModel?> getRestaurantReview(String orderId) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.review).doc(orderId).get();
      if (doc.exists) {
        var data = doc.data();
        if (data != null && data['type'] == Constant.restaurant) {
          return ReviewModel.fromJson(data);
        }
      }
    } catch (e) {
      developer.log("Failed to get restaurant review: $e");
    }
    return null;
  }

  static Future<ReviewModel?> getDriverReview(String orderId) async {
    try {
      var doc =
          await fireStore.collection(CollectionName.review).doc(orderId).get();
      if (doc.exists) {
        var data = doc.data();
        if (data != null && data['type'] == Constant.driver) {
          return ReviewModel.fromJson(data);
        }
      }
    } catch (e) {
      developer.log("Failed to get driver review: $e");
    }
    return null;
  }

  static Future<List<DriverUserModel>?> getAllDriver() async {
    List<DriverUserModel> allOrderListList = [];

    try {
      final querySnapshot =
          await fireStore.collection(CollectionName.driver).get();

      for (var element in querySnapshot.docs) {
        DriverUserModel orderModel = DriverUserModel.fromJson(element.data());
        allOrderListList.add(orderModel);
      }
    } catch (e, stack) {
      developer.log("Error in get All Driver", error: e, stackTrace: stack);
      return null;
    }

    return allOrderListList;
  }

  static Future<List<OnboardingScreenModel>> getOnboardingDataList() async {
    List<OnboardingScreenModel> onboardingList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.onboardingScreen)
          .where('status', isEqualTo: true)
          .where('type', isEqualTo: 'customer')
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
    try {
      final doc = await fireStore
          .collection(CollectionName.referral)
          .doc(FireStoreUtils.getCurrentUid())
          .get();
      if (doc.exists) {
        return ReferralModel.fromJson(doc.data()!);
      }
    } catch (e) {
      developer.log("Error getting referral: $e");
    }
    return null;
  }

  static Future<ReferralModel?> getReferralUserByCode(
      String referralCode) async {
    try {
      final querySnapShot = await fireStore
          .collection(CollectionName.referral)
          .where("referralCode", isEqualTo: referralCode)
          .get();
      for (var element in querySnapShot.docs) {
        return ReferralModel.fromJson(element.data());
      }
    } catch (e) {
      developer.log("Error in get Referral by user :: $e");
    }
    return null;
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

  static Future<bool> checkReferralCodeValidOrNot(String referralCode) async {
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.referral)
          .where("referralCode", isEqualTo: referralCode)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e, s) {
      developer.log('FireStoreUtils.firebaseCreateNewUser $e $s');
      return false;
    }
  }

  static Future<bool?> updateWalletForReferral({
    required String userId,
    required String amount,
    required String role,
  }) async {
    developer.log(
        "Blocked direct referral wallet mutation; use a trusted referral function.");
    return false;
  }

  static Future<void> getZoneList() async {
    List<ZoneModel> zoneList = [];
    try {
      var querySnapshot = await fireStore
          .collection(CollectionName.zones)
          .where('status', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      zoneList = querySnapshot.docs.map((doc) {
        var data = doc.data();
        return ZoneModel.fromJson(data);
      }).toList();

      Constant.zoneList = zoneList;
      await Constant.checkZoneAvailability(
          Constant.currentLocation.value!.location!);
    } catch (error) {
      developer.log('Error in ZoneList: $error');
    }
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

  static Future<List<OrderModel>?> getLastCompletedOrder() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await fireStore
          .collection(CollectionName.orders)
          .where('customerId', isEqualTo: getCurrentUid())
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
              .where('type', isEqualTo: Constant.user)
              .get();

      return querySnapshot.docs
          .map((e) => HelpSupportModel.fromJson(e.data()))
          .toList();
    } catch (e) {
      developer.log("getCompletedSupportTicketsByUser Error: $e");
      return null;
    }
  }

  static Future<void> deleteUserAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError("Sign in to delete your account.");
    }

    final response = await FirebaseFunctions.instanceFor(region: 'us-central1')
        .httpsCallable('deleteCustomerAccount')
        .call<Map<String, dynamic>>();
    if (response.data['success'] != true) {
      throw StateError("The account deletion request was not completed.");
    }
  }
}
