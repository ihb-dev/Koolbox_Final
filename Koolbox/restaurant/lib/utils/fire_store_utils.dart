import 'order_transition_service.dart';
// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:restaurant/app/models/aI_setting_model.dart';
import 'package:restaurant/app/models/bank_detail_model.dart';
import 'package:restaurant/app/models/category_model.dart';
import 'package:restaurant/app/models/coupon_model.dart';
import 'package:restaurant/app/models/cuisine_model.dart';
import 'package:restaurant/app/models/document_model.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/employee_model.dart';
import 'package:restaurant/app/models/global_value_model.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/app/models/language_model.dart';
import 'package:restaurant/app/models/notification_model.dart';
import 'package:restaurant/app/models/onboarding_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/models/payment_method_model.dart';
import 'package:restaurant/app/models/platform_fee_setting_model.dart';
import 'package:restaurant/app/models/product_model.dart';
import 'package:restaurant/app/models/referral_model.dart';
import 'package:restaurant/app/models/review_model.dart';
import 'package:restaurant/app/models/subscription_history_model.dart';
import 'package:restaurant/app/models/subscription_plan_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/models/vendor_model.dart';
import 'package:restaurant/app/models/sub_category_model.dart';
import 'package:restaurant/app/models/transaction_log_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/app/models/withdraw_model.dart';
import 'package:restaurant/app/models/zone_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';

import '../app/models/admin_commission.dart';
import '../app/models/currency_model.dart';
import '../constant/collection_name.dart';

class FireStoreUtils {
  static final FirebaseFirestore fireStore = FirebaseFirestore.instance;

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

  // static FirebaseFirestore fireStore = FirebaseFirestore.instance;
  //
  // static String? getCurrentUid() {
  //   try {
  //     if (FirebaseAuth.instance.currentUser != null) {
  //       return FirebaseAuth.instance.currentUser!.uid;
  //     }
  //   } catch (e, stack) {
  //     developer.log('Error getting current user ID: $e', error: e, stackTrace: stack);
  //   }
  //   return null;
  // }

  static Future<bool> userExistOrNot(String uid) async {
    try {
      final doc =
          await fireStore.collection(CollectionName.owner).doc(uid).get();
      return doc.exists;
    } catch (e, stack) {
      developer.log('Error checking user existence: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> isLogin() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        return await userExistOrNot(currentUser.uid);
      }
    } catch (e, stack) {
      developer.log('Error checking login status: $e',
          error: e, stackTrace: stack);
    }
    return false;
  }

  static Future<bool?> setNotification(
      NotificationModel notificationModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.notification)
          .doc(notificationModel.id)
          .set(notificationModel.toJson()));
      // await fireStore.collection(CollectionName.notification).doc(notificationModel.id).set(notificationModel.toJson());
      return true;
    } catch (e, stack) {
      developer.log('Error setting notification: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  Future<void> getAdminCommission() async {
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
          if (adminCommission.active == true) {
            Constant.adminCommission = adminCommission;
            developer.log(
                "Admin =========================${Constant.adminCommission!.toJson()}");
          }
        }
      }
    } catch (e, stack) {
      developer.log('Error fetching admin commission: $e',
          error: e, stackTrace: stack);
    }
  }

  Future<void> getAiSetting() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("ai_settings")
          .get();
      if (doc.exists) {
        AISettingModel aiSetting = AISettingModel.fromJson(doc.data()!);
        Constant.aiSetting = aiSetting;
        log("Ai Setting:::${Constant.aiSetting!.apiKey.toString()}");
      }
    } catch (e, stack) {
      developer.log('Error fetching admin commission: $e',
          error: e, stackTrace: stack);
    }
  }

  Future<void> getPlatFormFeeSetting() async {
    try {
      final doc = await fireStore
          .collection(CollectionName.settings)
          .doc("platform_fee_settings")
          .get();
      if (doc.exists) {
        PlatFormFeeSettingModel platFormFeeSettingModel =
            PlatFormFeeSettingModel.fromJson(doc.data()!);
        Constant.platFormFeeSettingModel = platFormFeeSettingModel;
        developer.log(
            "Platform fee settings ${Constant.platFormFeeSettingModel!.toJson()}");
      }
    } catch (e, stack) {
      developer.log('Error fetching platform_fee_settings: $e',
          error: e, stackTrace: stack);
    }
  }

  Future<void> getSettings() async {
    try {
      final response = await FirebaseFunctions.instance
          .httpsCallable("getPublicPartnerSettings")
          .call();
      final data = Map<String, dynamic>.from(response.data as Map);
      Constant.radius = data["radius"] ?? "50";
      Constant.minimumAmountToDeposit = data["minimum_amount_deposit"] ?? "100";
      Constant.minimumAmountToWithdrawal =
          data["minimum_amount_withdraw"] ?? "100";
      Constant.minimumAmountToOrderAccept =
          data["minimumAmountToOrderAccept"] ?? "0";
      Constant.termsAndConditions = data["termsAndConditions"] ?? "";
      Constant.aboutApp = data["aboutApp"] ?? "";
      Constant.privacyPolicy = data["privacyPolicy"] ?? "";
      Constant.clientIdForGoogleLogin = data["clientIdForGoogleLogin"] ?? "";
      Constant.appName.value = data["appName"] ?? Constant.appName.value;
      Constant.appColor = data["restaurantAppColor"] ?? "";
      Constant.appMinVersion = data["restaurantAppMinVersion"] ?? "1.0.0";
      Constant.isDocumentVerificationEnable =
          data["isVendorDocumentVerification"] == true;
      Constant.isSelfDelivery = data["isSelfDelivery"] == true;
      Constant.isDeliveryCharge = data["isDeliveryCharge"] == true;
      Constant.countryCode = data["countryCode"] ?? "";
      Constant.isSubscriptionEnable = data["isSubscriptionEnable"] == true;
      Constant.referralAmount = data["referral_Amount"] ?? "0";
      final mapSettings =
          Map<String, dynamic>.from(data["mapSettings"] as Map? ?? {});
      Constant.googleMapKey = mapSettings["googleMapKey"] ?? "";
      Constant.selectedMap = mapSettings["mapType"] ?? "Google Map";
    } catch (e, stack) {
      developer.log('Error fetching public partner settings: $e',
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
            .where((reason) => reason.type!.trim().toLowerCase() == "vendor")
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

  Future<CurrencyModel?> getCurrency() async {
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.currencies)
          .where("active", isEqualTo: true)
          .limit(2)
          .get();
      if (querySnapshot.docs.length == 1) {
        return CurrencyModel.fromJson(querySnapshot.docs.single.data());
      }
      if (querySnapshot.docs.length > 1) {
        developer.log(
            "Multiple active currencies are configured; refusing to choose one.");
      }
    } catch (e, stack) {
      developer.log('Error fetching currency: $e', error: e, stackTrace: stack);
    }
    return null;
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

  static Future<List<OrderModel>> getOrderListForStatement(
      DateTimeRange? dateTimeRange) async {
    List<OrderModel> orderList = [];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: Constant.ownerModel!.vendorId)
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
      developer.log('Error fetching order list for statement: $e',
          error: e, stackTrace: stack);
    }
    return orderList;
  }

  static Future<List<CuisineModel>?> getCuisineList() async {
    List<CuisineModel> cuisineList = <CuisineModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.cuisine)
          .where("active", isEqualTo: true)
          .get();

      for (var element in querySnapshot.docs) {
        CuisineModel categoryModel = CuisineModel.fromJson(element.data());
        cuisineList.add(categoryModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching cuisine list: $e',
          error: e, stackTrace: stack);
    }
    return cuisineList;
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
      developer.log('Error setting transaction log: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<List<CategoryModel>?> getCategoryList() async {
    List<CategoryModel> categoryList = <CategoryModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.category)
          .where("active", isEqualTo: true)
          .get();

      for (var element in querySnapshot.docs) {
        CategoryModel categoryModel = CategoryModel.fromJson(element.data());
        categoryList.add(categoryModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching category list: $e',
          error: e, stackTrace: stack);
    }
    return categoryList;
  }

  static Future<List<SubCategoryModel>?> getSubCategoryList(
      String? categoryId) async {
    List<SubCategoryModel> subCateGoryList = <SubCategoryModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.sub_category)
          .where("categoryId", isEqualTo: categoryId)
          .get();

      for (var element in querySnapshot.docs) {
        SubCategoryModel subCategoryModel =
            SubCategoryModel.fromJson(element.data());
        subCateGoryList.add(subCategoryModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching subcategory list: $e',
          error: e, stackTrace: stack);
    }
    return subCateGoryList;
  }

  static Future<List<SubCategoryModel>?>
      getSubCategoryListWithoutCategoryId() async {
    List<SubCategoryModel> subCateGoryList = <SubCategoryModel>[];
    try {
      final querySnapshot =
          await fireStore.collection(CollectionName.sub_category).get();

      for (var element in querySnapshot.docs) {
        SubCategoryModel subCategoryModel =
            SubCategoryModel.fromJson(element.data());
        subCateGoryList.add(subCategoryModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching subcategory list: $e',
          error: e, stackTrace: stack);
    }
    return subCateGoryList;
  }

  static Future<List<String>?> getTagsList() async {
    List<String> tagsList = <String>[];
    try {
      final docSnapshot = await fireStore
          .collection(CollectionName.settings)
          .doc("item_tags")
          .get();
      if (docSnapshot.exists && docSnapshot.data() != null) {
        tagsList = List<String>.from(docSnapshot.data()!['tags']);
      }
    } catch (e, stack) {
      developer.log('Error fetching tags list: $e',
          error: e, stackTrace: stack);
    }
    return tagsList;
  }

  static Future<List<ProductModel>?> getProductList(
      String? restaurantId) async {
    List<ProductModel> productList = <ProductModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.product)
          .where("vendorId", isEqualTo: restaurantId)
          .get();

      for (var element in querySnapshot.docs) {
        ProductModel productModel = ProductModel.fromJson(element.data());
        productList.add(productModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching product list: $e',
          error: e, stackTrace: stack);
    }
    return productList;
  }

  static Future<ProductModel?> getProduct(String uuid) async {
    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.product).doc(uuid).get();
      if (docSnapshot.exists) {
        return ProductModel.fromJson(docSnapshot.data()!);
      }
    } catch (e, stack) {
      developer.log('Error fetching product: $e', error: e, stackTrace: stack);
    }
    return null;
  }

  /// Admin-curated products that restaurants can pull into their own menu.
  static Future<List<ProductModel>> getAdminProductList(
      {String searchQuery = ''}) async {
    final List<ProductModel> productList = <ProductModel>[];
    try {
      Query<Map<String, dynamic>> query =
          fireStore.collection(CollectionName.adminProduct);
      final trimmed = searchQuery.trim().toLowerCase();
      if (trimmed.isNotEmpty) {
        query = query.where('searchKeywords', arrayContains: trimmed);
      }
      final snapshot = await query.get();
      for (final doc in snapshot.docs) {
        productList.add(ProductModel.fromJson(doc.data()));
      }
      productList.sort((a, b) {
        final aAt = a.createAt is Timestamp ? (a.createAt as Timestamp) : null;
        final bAt = b.createAt is Timestamp ? (b.createAt as Timestamp) : null;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
    } catch (e, stack) {
      developer.log('Error fetching admin product list: $e',
          error: e, stackTrace: stack);
    }
    return productList;
  }

  static Future<OwnerModel?> getOwnerProfile(String uuid) async {
    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.owner).doc(uuid).get();
      if (docSnapshot.exists) {
        OwnerModel model = OwnerModel.fromJson(docSnapshot.data()!);
        Constant.ownerModel = model;
        return model;
      }
    } catch (e, stack) {
      developer.log('Error fetching owner profile: $e',
          error: e, stackTrace: stack);
    }
    return null;
  }

  static Future<bool> addRestaurantOffer(CouponModel couponModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .set(couponModel.toJson()));
      // await FirebaseFirestore.instance.collection(CollectionName.coupon).doc(couponModel.id).set(couponModel.toJson());
      return true;
    } catch (e, stack) {
      developer.log('Error adding restaurant offer: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateRestaurantOffer(CouponModel couponModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .update(couponModel.toJson()));
      // await FirebaseFirestore.instance.collection(CollectionName.coupon).doc(couponModel.id).update(couponModel.toJson());
      return true;
    } catch (e, stack) {
      developer.log('Error updating restaurant offer: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateOwner(OwnerModel ownerModel) async {
    try {
      final ownerRef =
          fireStore.collection(CollectionName.owner).doc(ownerModel.id);
      final existing =
          await ownerRef.get(const GetOptions(source: Source.server));
      if (existing.exists) {
        final patch = <String, dynamic>{
          'firstName': ownerModel.firstName ?? '',
          'lastName': ownerModel.lastName ?? '',
          'slug': ownerModel.slug ?? '',
          'email': ownerModel.email ?? '',
          'countryCode': ownerModel.countryCode ?? '',
          'phoneNumber': ownerModel.phoneNumber ?? '',
          'isOpen': ownerModel.isOpen ?? false,
          'profileImage': ownerModel.profileImage ?? '',
          'searchNameKeywords': ownerModel.searchNameKeywords ?? <dynamic>[],
          'searchEmailKeywords': ownerModel.searchEmailKeywords ?? <dynamic>[],
        };
        if (ownerModel.fcmToken != null)
          patch['fcmToken'] = ownerModel.fcmToken;
        if (ownerModel.vendorId != null && ownerModel.vendorId!.isNotEmpty) {
          patch['vendorId'] = ownerModel.vendorId;
        }
        if (ownerModel.verifyDocument != null) {
          patch['verifyDocument'] = ownerModel.verifyDocument!
              .map((document) => document.toJson())
              .toList();
        }
        await _safeWrite(() => ownerRef.update(patch));
      } else {
        // Initial owner creation may include only empty/null subscription values;
        // Firestore rules reject any client-supplied entitlement.
        await _safeWrite(() => ownerRef.set(ownerModel.toJson()));
      }
      Constant.ownerModel = ownerModel;
      return true;
    } catch (e, stack) {
      developer.log('Error updating owner profile fields',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateRestaurant(VendorModel vendorModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.vendors)
          .doc(vendorModel.id)
          .set(vendorModel.toJson()));
      // await fireStore.collection(CollectionName.vendors).doc(vendorModel.id).set(vendorModel.toJson());

      Constant.vendorModel = vendorModel;
      return true;
    } catch (e, stack) {
      developer.log('Error updating restaurant: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateProduct(ProductModel productModel) async {
    try {
      final productId = productModel.id?.trim();
      final vendorId = productModel.vendorId?.trim();
      if (productId == null ||
          productId.isEmpty ||
          vendorId == null ||
          vendorId.isEmpty) return false;
      final productRef =
          fireStore.collection(CollectionName.product).doc(productId);
      final existing =
          await productRef.get(const GetOptions(source: Source.server));
      if (existing.exists) {
        final json = productModel.toJson();
        const editableFields = <String>{
          'productName',
          'categoryId',
          'categoryModel',
          'subCategoryId',
          'subCategoryModel',
          'foodType',
          'discountType',
          'maxQuantity',
          'inStock',
          'price',
          'discount',
          'description',
          'productImage',
          'addonsList',
          'variationList',
          'itemTag',
          'searchKeywords',
          'preparationTime',
          'taxes',
        };
        final updateData = <String, dynamic>{
          for (final entry in json.entries)
            if (editableFields.contains(entry.key)) entry.key: entry.value,
        };
        if (updateData.isEmpty) return false;
        await productRef.update(updateData);
        return true;
      }

      final productData = productModel.toJson();
      final createdAt = productData['createAt'];
      if (createdAt is Timestamp) {
        productData['createAt'] = createdAt.toDate().toIso8601String();
      }
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('createRestaurantProduct')
          .call(<String, dynamic>{'product': productData});
      return result.data is Map && result.data['created'] == true;
    } catch (error, stack) {
      developer.log('Product save failed', error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<List<DocumentModel>?> getDocumentsList() async {
    List<DocumentModel> documentList = <DocumentModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.documents)
          .where("type", isEqualTo: "Vendor")
          .where('active', isEqualTo: true)
          .get();

      for (var element in querySnapshot.docs) {
        DocumentModel categoryModel = DocumentModel.fromJson(element.data());
        documentList.add(categoryModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching documents: $e',
          error: e, stackTrace: stack);
    }
    return documentList;
  }

  static Future<List<CouponModel>> getRestaurantOffer(
      String restaurantID) async {
    List<CouponModel> couponModelList = [];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.coupon)
          .where('isVendorOffer', isEqualTo: true)
          .where('vendorId', isEqualTo: restaurantID)
          .get();

      for (var element in querySnapshot.docs) {
        CouponModel couponModel = CouponModel.fromJson(element.data());
        couponModelList.add(couponModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching restaurant offers: $e',
          error: e, stackTrace: stack);
    }
    return couponModelList;
  }

  static Future<DriverUserModel?> getDriverUserProfile(String uuid) async {
    try {
      final docSnapshot =
          await fireStore.collection(CollectionName.driver).doc(uuid).get();
      if (docSnapshot.exists) {
        return DriverUserModel.fromJson(docSnapshot.data()!);
      }
    } catch (e, stack) {
      developer.log('Error fetching driver user profile: $e',
          error: e, stackTrace: stack);
    }
    return null;
  }

  static Future<VendorModel?> getRestaurant(String uuid) async {
    VendorModel? vendorModel;

    try {
      final documentSnapshot =
          await fireStore.collection(CollectionName.vendors).doc(uuid).get();

      if (documentSnapshot.exists) {
        final data = documentSnapshot.data();
        if (data != null) {
          Constant.vendorModel = VendorModel.fromJson(data);
          vendorModel = VendorModel.fromJson(data);
        }
      } else {}
    } catch (error, stack) {
      developer.log('Error fetching restaurant: $error',
          error: error, stackTrace: stack);
      vendorModel = null;
    }
    return vendorModel;
  }

  Future<PaymentModel?> getPayment() async {
    // Provider credentials are server-side only and are never read by the app.
    return null;
  }

  static Future<List<WalletTransactionModel>?> getWalletTransaction() async {
    List<WalletTransactionModel> walletTransactionModelList = [];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.walletTransaction)
          .where('userId', isEqualTo: FireStoreUtils.getCurrentUid())
          .where('type', isEqualTo: Constant.owner)
          .orderBy('createdDate', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        WalletTransactionModel walletTransactionModel =
            WalletTransactionModel.fromJson(element.data());
        walletTransactionModelList.add(walletTransactionModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching wallet transactions: $e',
          error: e, stackTrace: stack);
    }
    return walletTransactionModelList;
  }

  static Future<List<BankDetailsModel>?> getBankDetailList(
      String? ownerId) async {
    List<BankDetailsModel> bankDetailsList = [];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.bankDetails)
          .where("ownerId", isEqualTo: ownerId)
          .get();

      for (var element in querySnapshot.docs) {
        BankDetailsModel bankDetailModel =
            BankDetailsModel.fromJson(element.data());
        bankDetailsList.add(bankDetailModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching bank details: $e',
          error: e, stackTrace: stack);
    }
    return bankDetailsList;
  }

  static Future<bool?> setWalletTransaction(
      WalletTransactionModel walletTransactionModel) async {
    // Server-authoritative finance: wallet ledger entries may only be created
    // by authorized backend functions (see functions/src/wallet). The
    // restaurant client must never write wallet transactions directly.
    developer.log(
        'setWalletTransaction ignored: wallet ledger writes are server-authoritative.');
    return true;
  }

  static Future<bool?> updateUserWallet(
      {required String amount, required String customerId}) async {
    // Server-authoritative finance: customer wallet balances are adjusted
    // atomically by backend functions (refunds, credits, transfers). The
    // restaurant client must never modify a wallet balance directly.
    developer.log(
        'updateUserWallet ignored: wallet balance writes are server-authoritative.');
    return true;
  }

  static Future<bool> addOwner(OwnerModel ownerModel) async {
    return updateOwner(ownerModel);
  }

  static Future<bool> addDriver(DriverUserModel driverModel) async {
    final driverId = driverModel.driverId?.trim() ?? '';
    if (driverId.isEmpty) return false;
    try {
      final response =
          await FirebaseFunctions.instanceFor(region: 'us-central1')
              .httpsCallable('manageDriverAccount')
              .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': driverModel.toJson(),
      });
      return response.data['success'] == true;
    } catch (error, stack) {
      developer.log('Error saving restaurant driver profile',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateUser(UserModel userModel) async {
    bool isUpdate = false;
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.customers)
          .doc(userModel.id)
          .set(userModel.toJson()));
      // await fireStore.collection(CollectionName.customers).doc(userModel.id).set(userModel.toJson());
      isUpdate = true;
    } catch (e, stack) {
      developer.log('Error updating user: $e', error: e, stackTrace: stack);
      isUpdate = false;
    }
    return isUpdate;
  }

  static Future<bool?> updateOwnerWallet(
      {required String amount, required String ownerID}) async {
    bool isAdded = false;

    try {
      final ownerProfile = await getOwnerProfile(ownerID);

      if (ownerProfile != null) {
        OwnerModel ownerModel = ownerProfile;

        double currentAmount =
            double.tryParse(ownerModel.walletAmount.toString()) ?? 0.0;
        double addAmount = double.tryParse(amount) ?? 0.0;
        ownerModel.walletAmount = (currentAmount + addAmount).toString();

        isAdded = await FireStoreUtils.updateOwner(ownerModel);
      }
    } catch (e, stack) {
      developer.log("Error in updateOwnerWallet", error: e, stackTrace: stack);
      isAdded = false;
    }

    return isAdded;
  }

  static Future<List<WithdrawModel>> getWithDrawRequest() async {
    List<WithdrawModel> withdrawalList = [];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.withdrawalHistory)
          .where('ownerId', isEqualTo: getCurrentUid())
          .orderBy('createdDate', descending: true)
          .get();

      for (var element in querySnapshot.docs) {
        WithdrawModel documentModel = WithdrawModel.fromJson(element.data());
        withdrawalList.add(documentModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching withdrawal requests: $e',
          error: e, stackTrace: stack);
    }
    return withdrawalList;
  }

  static Future<bool?> setWithdrawRequest(WithdrawModel withdrawModel) async {
    try {
      if (withdrawModel.id == null ||
          withdrawModel.type != 'restaurant' ||
          withdrawModel.amount == null ||
          withdrawModel.note == null ||
          withdrawModel.bankDetails?.id == null) {
        return false;
      }
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('requestWithdrawal')
          .call(<String, dynamic>{
        'idempotencyKey': withdrawModel.id,
        'type': 'restaurant',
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

  static Future<bool> addBankDetail(BankDetailsModel bankDetailsModel) async {
    bool isUpdate = false;
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.bankDetails)
          .doc(bankDetailsModel.id)
          .set(bankDetailsModel.toJson()));
      // await fireStore.collection(CollectionName.bankDetails).doc(bankDetailsModel.id).set(bankDetailsModel.toJson());
      isUpdate = true;
    } catch (e, stack) {
      developer.log('Error adding bank details: $e',
          error: e, stackTrace: stack);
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
      developer.log('Error updating bank details: $e',
          error: e, stackTrace: stack);
      isUpdate = false;
    }
    return isUpdate;
  }

  static Future<bool> cancelRestaurantOrder(
      {required String orderId, required String reason}) async {
    try {
      await OrderTransitionService().executeTransition(
        orderId: orderId,
        action: 'restaurant_cancel',
        reason: reason,
      );
      return true;
    } catch (error, stack) {
      developer.log('Error cancelling restaurant order',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateOrder(OrderModel bookingModel,
      {String? reason}) async {
    // Server-authoritative order lifecycle: the strict Firestore rules deny
    // direct order writes. Legacy call sites mutate the order model to
    // express an intent (accept/reject/ready/assign...); that intent is
    // translated here into the matching authorized server action.
    try {
      final String? action = intentFromLegacyStatus(bookingModel);
      if (action == null) {
        developer.log(
          'updateOrder: no authorized server action for status ${bookingModel.orderStatus}; direct write skipped.',
          error: 'unsupported-transition',
        );
        return false;
      }
      await OrderTransitionService().executeTransition(
        orderId: bookingModel.id.toString(),
        action: action,
        driverId: (bookingModel.driverId ?? '').isEmpty
            ? null
            : bookingModel.driverId,
        reason: reason,
      );
      return true;
    } catch (error, stack) {
      developer.log('Error in updateOrder transition',
          error: error, stackTrace: stack);
      return false;
    }
  }

  /// Maps a legacy client-side status intent to the server lifecycle action.
  static String? intentFromLegacyStatus(OrderModel model) {
    switch (model.orderStatus) {
      case OrderStatus.orderAccepted:
        return 'restaurant_accept';
      case OrderStatus.orderRejected:
        return 'restaurant_reject';
      case OrderStatus.orderOnReady:
        return 'restaurant_ready';
      case OrderStatus.orderComplete:
        if (model.deliveryType == 'take_away' ||
            model.deliveryType == 'takeaway') {
          return 'restaurant_complete_takeaway';
        }
        return null;
      case OrderStatus.driverAssigned:
        return 'assign_driver';
      default:
        return null;
    }
  }

  static Future<bool> updateDriver(DriverUserModel driverModel) async {
    final driverId = driverModel.driverId?.trim() ?? '';
    if (driverId.isEmpty) return false;
    try {
      final response =
          await FirebaseFunctions.instanceFor(region: 'us-central1')
              .httpsCallable('manageDriverAccount')
              .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': driverModel.toJson(),
      });
      return response.data['success'] == true;
    } catch (error, stack) {
      developer.log("Failed to update driver: $error",
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<List<OrderModel>> getOrders() async {
    List<OrderModel> bookingsList = [];
    try {
      QuerySnapshot snapshot = await fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: Constant.ownerModel!.vendorId)
          .orderBy('createdAt', descending: true)
          .get();

      for (var doc in snapshot.docs) {
        OrderModel booking =
            OrderModel.fromJson(doc.data() as Map<String, dynamic>);
        bookingsList.add(booking);
      }
    } catch (error, stack) {
      developer.log('Error fetching orders: $error',
          error: error, stackTrace: stack);
    }
    return bookingsList;
  }

  static Future<UserModel?> getCustomerUserProfile(String uuid) async {
    UserModel? userModel;
    try {
      DocumentSnapshot snapshot =
          await fireStore.collection(CollectionName.customers).doc(uuid).get();
      if (snapshot.exists) {
        userModel = UserModel.fromJson(snapshot.data() as Map<String, dynamic>);
      }
    } catch (error, stack) {
      developer.log('Error Customer fetching user profile: $error',
          error: error, stackTrace: stack);
      userModel = null;
    }
    return userModel;
  }

  static Future<List<OnboardingScreenModel>> getOnboardingDataList() async {
    List<OnboardingScreenModel> onboardingList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.onboardingScreen)
          .where('status', isEqualTo: true)
          .where('type', isEqualTo: 'vendor')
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

  static Future<List<DriverUserModel>?> getDriverByVendorId(
      String? vendorId) async {
    List<DriverUserModel> driverList = <DriverUserModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.driver)
          .where("vendorId", isEqualTo: vendorId)
          .get();

      for (var element in querySnapshot.docs) {
        DriverUserModel driverModel = DriverUserModel.fromJson(element.data());
        driverList.add(driverModel);
        log("Driver list length: ${driverList.length}");
      }
    } catch (e, stack) {
      developer.log('Error Driver list: $e', error: e, stackTrace: stack);
    }
    return driverList;
  }

  static Future<List<DriverUserModel>?> getSelfDeliveryDriversByVendorId(
      String? vendorId) async {
    List<DriverUserModel> driverList = <DriverUserModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.driver)
          .where("vendorId", isEqualTo: vendorId)
          .where("active", isEqualTo: true)
          .where("isVerified", isEqualTo: true)
          .where("isOnline", isEqualTo: true)
          .where("status", isEqualTo: "free")
          .get();

      for (var element in querySnapshot.docs) {
        DriverUserModel driverModel = DriverUserModel.fromJson(element.data());
        driverList.add(driverModel);
        log("getSelfDeliveryDriversByVendorId list length: ${driverList.length}");
      }
    } catch (e, stack) {
      developer.log('Error Driver list: $e', error: e, stackTrace: stack);
    }
    return driverList;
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

      return null;
    } catch (error) {
      developer.log("Error getting referral: $error");
      return null;
    }
  }

  static Future<ReferralModel?> getReferralUserByCode(
      String referralCode) async {
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.referral)
          .where("referralCode", isEqualTo: referralCode)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return ReferralModel.fromJson(querySnapshot.docs.first.data());
      }

      return null;
    } catch (e, s) {
      developer.log('Error in getReferralUserByCode: $e $s');
      return null;
    }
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
      developer.log('Error in checkReferralCodeValidOrNot: $e $s');
      return false;
    }
  }

  static Future<bool?> updateWalletForReferral({
    required String userId,
    required String amount,
    required String role,
  }) async {
    try {
      String collection;
      if (role == Constant.user) {
        collection = CollectionName.customers;
      } else if (role == Constant.driver) {
        collection = CollectionName.driver;
      } else if (role == Constant.owner) {
        collection = CollectionName.owner;
      } else {
        return false;
      }

      final docRef =
          FirebaseFirestore.instance.collection(collection).doc(userId);
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        developer
            .log("User not found in $collection collection for ID: $userId");
        return false;
      }

      // 🔹 Safe parsing
      double currentWalletAmount = double.tryParse(
              docSnapshot.data()?['walletAmount']?.toString() ?? '0') ??
          0;

      double updatedWalletAmount =
          currentWalletAmount + double.tryParse(amount)!;

      // 🔹 Update wallet
      // await docRef.update({
      //   'walletAmount': updatedWalletAmount.toStringAsFixed(2),
      // });
      await _safeWrite(() => docRef
          .update({'walletAmount': updatedWalletAmount.toStringAsFixed(2)}));

      return true;
    } catch (error) {
      developer.log('Error updating wallet for referral: $error');
      return false;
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
          .where('vendorId', isEqualTo: Constant.ownerModel!.vendorId)
          .where('orderStatus', whereIn: [
            OrderStatus.orderComplete,
            OrderStatus.lifecycleCompleted
          ])
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      log("Last completed order snapshot size: ${snapshot.docs.length}");
      return snapshot.docs.map((e) => OrderModel.fromJson(e.data())).toList();
    } catch (e, st) {
      log("getLastCompletedOrder error: $e", stackTrace: st);
      return null;
    }
  }

  static Future<List<HelpSupportModel>?>
      getCompletedSupportTicketsByUser() async {
    try {
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await FirebaseFirestore.instance
              .collection(CollectionName.helpSupportChat)
              .where('userId', isEqualTo: getCurrentUid())
              .where('type', isEqualTo: Constant.owner)
              .get();

      return querySnapshot.docs
          .map((e) => HelpSupportModel.fromJson(e.data()))
          .toList();
    } catch (e) {
      log("getCompletedSupportTicketsByUser Error: $e");
      return null;
    }
  }

  static Future<List<SubscriptionPlanModel>> getSubscription() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
          .where('status', isEqualTo: true)
          .orderBy('createdAt', descending: false)
          .get();
      return snap.docs
          .map((doc) => SubscriptionPlanModel.fromJson(doc.data()))
          .toList();
    } catch (error) {
      log('Error fetching subscriptions Plans: $error');
      return [];
    }
  }

  static Future<bool> setSubscriptionHistory(
      SubscriptionHistoryModel subscriptionHistoryModel) async {
    try {
      await _safeWrite(() => fireStore
          .collection(CollectionName.subscriptionHistory)
          .doc(subscriptionHistoryModel.id)
          .set(subscriptionHistoryModel.toJson()));
      // await fireStore.collection(CollectionName.subscriptionHistory).doc(subscriptionHistoryModel.id).set(subscriptionHistoryModel.toJson());
      return true;
    } catch (error) {
      log("Failed to update user: $error");
      return false;
    }
  }

  static Future<void> expireAllOldSubscriptions(String providerId) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionHistory)
          .where('ownerId', isEqualTo: providerId)
          .get();

      for (var doc in query.docs) {
        final data = doc.data();
        final expiryDate = data['expireDate'] as Timestamp?;
        if (expiryDate == null || expiryDate.toDate().isAfter(DateTime.now())) {
          // Mark old as expired
          // await doc.reference.update({'expireDate': Timestamp.now()});
          await _safeWrite(
              () => doc.reference.update({'expireDate': Timestamp.now()}));
        }
      }
    } catch (e) {
      log("Error expiring old subscriptions: $e");
    }
  }

  static Future<List<ProductModel>?> getProductListForSubscription(
      String? restaurantId) async {
    List<ProductModel> productList = <ProductModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.product)
          .where("vendorId", isEqualTo: restaurantId)
          .orderBy("createAt", descending: false)
          .get();

      for (var element in querySnapshot.docs) {
        ProductModel productModel = ProductModel.fromJson(element.data());
        productList.add(productModel);
      }
    } catch (e, stack) {
      developer.log('Error fetching product list: $e',
          error: e, stackTrace: stack);
    }
    return productList;
  }

  static Future<List<ReviewModel>?> getRestaurantReview(String vendorId) async {
    List<ReviewModel> reviewModelList = [];

    try {
      final snapshot = await fireStore
          .collection(CollectionName.review)
          .where("vendorId", isEqualTo: vendorId)
          .where('type', isEqualTo: Constant.restaurant)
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

  // Fetches active taxes of type "product_wise" from country_tax. These are
  // the taxes admin defined specifically for product-wise tax mode. Restaurants
  // pick one or more of these while adding/editing a product.
  static Future<List<TaxModel>> getProductWiseTaxList() async {
    final List<TaxModel> taxes = [];
    try {
      final snapshot = await fireStore
          .collection(CollectionName.countryTax)
          .where('type', isEqualTo: 'product_wise')
          .where('active', isEqualTo: true)
          .get();
      for (final doc in snapshot.docs) {
        taxes.add(TaxModel.fromJson(doc.data()));
      }
    } catch (e) {
      developer.log("Failed to fetch product-wise tax list: $e");
    }
    return taxes;
  }

  // Reads global tax calculation mode from settings/globalValue.taxMode.
  // Returns "order_wise" (default) or "product_wise".
  static Future<String> getTaxMode() async {
    try {
      final doc = await fireStore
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
}
