// ignore_for_file: depend_on_referenced_packages, deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:developer' as developer;
import 'dart:developer';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/aI_setting_model.dart';
import 'package:admin_panel/app/models/admin_commission_model.dart';
import 'package:admin_panel/app/models/banner_model.dart';
import 'package:admin_panel/app/models/email_template_model.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
import 'package:admin_panel/app/models/landing_page_model.dart';
import 'package:admin_panel/app/models/notification_model.dart';
import 'package:admin_panel/app/models/platform_fee_setting_model.dart';
import 'package:admin_panel/app/models/reward_setting_model.dart';
import 'package:admin_panel/app/models/batching_setting_model.dart';
import 'package:admin_panel/app/models/push_notification_model.dart';
import 'package:admin_panel/app/models/onboarding_model.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/models/contact_us_model.dart';
import 'package:admin_panel/app/models/coupon_model.dart';
import 'package:admin_panel/app/models/cuisine_model.dart';
import 'package:admin_panel/app/models/currency_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/role_permission_model.dart';
import 'package:admin_panel/app/models/smtp_setting_model.dart';
import 'package:admin_panel/app/models/subscription_history_model.dart';
import 'package:admin_panel/app/models/subscription_plan_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/models/review_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/models/tax_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/models/documents_model.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/global_value_model.dart';
import 'package:admin_panel/app/models/language_model.dart';
import 'package:admin_panel/app/models/payment_method_model.dart';
import 'package:admin_panel/app/models/payout_request_model.dart';
import 'package:admin_panel/app/models/verify_restaurant_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:admin_panel/app/models/zone_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class FireStoreUtils {
  // Legacy orders store their UI label in `orderStatus`; server-lifecycle
  // orders store the canonical state there and the compatible filter label in
  // `adminStatus`. Query both so Admin can operate across the migration.
  static Filter _legacyOrderStatusFilter(String status) => Filter.or(
        Filter('orderStatus', isEqualTo: status),
        Filter('adminStatus', isEqualTo: status),
      );

  static Filter _legacyOrderStatusInFilter(List<String> statuses) => Filter.or(
        Filter('orderStatus', whereIn: statuses),
        Filter('adminStatus', whereIn: statuses),
      );

  static FirebaseFirestore fireStore = FirebaseFirestore.instance;

  static String getCurrentUid() {
    return FirebaseAuth.instance.currentUser!.uid;
  }

  static Future<bool> userExistOrNot(String uid) async {
    bool isExist = false;
    try {
      await fireStore.collection(CollectionName.admin).doc(uid).get().then(
        (value) {
          if (value.exists) {
            Constant.employeeModel = EmployeeModel.fromJson(value.data()!)
              ..id = value.id;
            isExist = true;
          }
        },
      );
    } catch (e, stack) {
      developer.log("Error checking if user exists",
          error: e, stackTrace: stack);
    }
    return isExist;
  }

  static Future<bool> isLogin() async {
    bool isLogin = false;
    if (FirebaseAuth.instance.currentUser != null) {
      isLogin = await userExistOrNot(FirebaseAuth.instance.currentUser!.uid);
    } else {
      isLogin = false;
    }
    return isLogin;
  }

  static Future<EmployeeModel?> getAdminProfile(String uuid) async {
    EmployeeModel? adminModel;

    await fireStore
        .collection(CollectionName.admin)
        .doc(uuid)
        .get(const GetOptions(source: Source.server))
        .then((value) {
      if (value.exists && value.data() != null) {
        adminModel = EmployeeModel.fromJson(value.data()!)..id = value.id;
        Constant.employeeModel = adminModel;
      }
    }).catchError((error) {
      adminModel = null;
    });
    return adminModel;
  }

  static Future<void> getSettings() async {
    // AI provider credentials must not be read into the browser. AI generation
    // remains off until it is implemented through a trusted server function.
    Constant.aiSetting = AISettingModel(active: false);

    try {
      final demoSetting = await fireStore
          .collection(CollectionName.settings)
          .doc("demo_setting")
          .get();
      Constant.isDemoSet(demoSetting.data()?['isDemo']);
    } catch (e, stack) {
      developer.log("Could not read demo mode setting",
          error: e, stackTrace: stack);
      Constant.isDemoSet(false);
    }

    try {
      final model = await getGeneralSetting();
      if (model != null) {
        Constant.appName = model.appName;
        Constant.countryCode = model.countryCode;
        Constant.isDeliveryCharge = model.isDeliveryCharge ?? false;
        Constant.isSelfDelivery = model.isSelfDelivery ?? false;
        Constant.isDriverDocumentVerification =
            model.isDriverDocumentVerification;
        final mapSettings = model.mapSettings;
        if (mapSettings != null) {
          Constant.googleMapKey = mapSettings.googleMapKey ?? "";
          Constant.selectedMap = mapSettings.mapType ?? "OSM Map";
        }
      }
    } catch (e, stack) {
      developer.log("Could not load allowlisted app settings",
          error: e, stackTrace: stack);
    }

    try {
      final adminValue = await fireStore
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      if (adminValue.exists && adminValue.data() != null) {
        Constant.adminCommission =
            TypeWiseAdminCommissionModel.fromJson(adminValue.data()!);
      }
    } catch (e, stack) {
      developer.log("Could not load admin commission settings",
          error: e, stackTrace: stack);
    }

    try {
      final platformFeeSetting = await fireStore
          .collection(CollectionName.settings)
          .doc("platform_fee_settings")
          .get();
      final data = platformFeeSetting.data();
      if (data != null) {
        Constant.platFormFeeSettingModel =
            PlatFormFeeSettingModel.fromJson(data);
      }
    } catch (e, stack) {
      developer.log("Could not load platform fee settings",
          error: e, stackTrace: stack);
    }

    try {
      final helpReasonDoc = await fireStore
          .collection(CollectionName.settings)
          .doc("help_support")
          .get();
      final data = helpReasonDoc.data();
      if (data != null && data['reasons'] is List) {
        Constant.helpReasonList = List<HelpReasonModel>.from(
          (data['reasons'] as List).map(
              (e) => HelpReasonModel.fromJson(Map<String, dynamic>.from(e))),
        );
      }
    } catch (e, stack) {
      developer.log("Could not load help reasons", error: e, stackTrace: stack);
    }
  }

  static Future<CurrencyModel?> getCurrency() async {
    CurrencyModel? currencyModel;
    try {
      final value = await fireStore
          .collection(CollectionName.currencies)
          .where("active", isEqualTo: true)
          .limit(2)
          .get();
      if (value.docs.length == 1) {
        currencyModel = CurrencyModel.fromJson(value.docs.single.data());
      } else if (value.docs.length > 1) {
        developer.log(
            "Multiple active currencies are configured; refusing to choose one.");
      }
    } catch (e, stack) {
      developer.log("Error fetching currency", error: e, stackTrace: stack);
    }
    return currencyModel;
  }

  static Future<int> countUsers() async {
    final CollectionReference<Map<String, dynamic>> userList =
        FirebaseFirestore.instance.collection(CollectionName.customer);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.usersLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countStatusWiseCustomer(
      DateTimeRange? dateTimeRange) async {
    final CollectionReference<Map<String, dynamic>> ordersCollection =
        FirebaseFirestore.instance.collection(CollectionName.customer);

    Query<Map<String, dynamic>> bookingList = ordersCollection;

    if (dateTimeRange != null) {
      bookingList = bookingList
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
    }

    AggregateQuerySnapshot query = await bookingList.count().get();
    Constant.usersLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countStatusWiseEmployee(
      DateTimeRange? dateTimeRange) async {
    final CollectionReference<Map<String, dynamic>> ordersCollection =
        FirebaseFirestore.instance.collection(CollectionName.admin);

    Query<Map<String, dynamic>> bookingList = ordersCollection;

    if (dateTimeRange != null) {
      bookingList = bookingList
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
    }

    AggregateQuerySnapshot query = await bookingList.count().get();
    Constant.employeesLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countProducts() async {
    final CollectionReference<Map<String, dynamic>> userList =
        FirebaseFirestore.instance.collection(CollectionName.product);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.productLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countAdminProducts() async {
    final CollectionReference<Map<String, dynamic>> userList =
        FirebaseFirestore.instance.collection(CollectionName.adminProduct);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.adminProductLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countRestaurantProducts(String restaurantID) async {
    final Query<Map<String, dynamic>> userList = FirebaseFirestore.instance
        .collection(CollectionName.product)
        .where('vendorId', isEqualTo: restaurantID);
    AggregateQuerySnapshot query = await userList.count().get();

    Constant.restaurantProductLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countSubscriptionHistory() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionHistory)
          .count()
          .get();
      Constant.subscriptionHistoryLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      log('Error in countSubscriptionHistory: $error');
      return 0;
    }
  }

  static Future<int> countPendingOrders() async {
    final Query<Map<String, dynamic>> pendingOrderList = FirebaseFirestore
        .instance
        .collection(CollectionName.orders)
        .where(_legacyOrderStatusFilter(OrderStatus.orderPending));
    AggregateQuerySnapshot query = await pendingOrderList.count().get();
    return query.count ?? 0;
  }

  static Future<int> countCompletedOrders() async {
    final Query<Map<String, dynamic>> completedOrderList = FirebaseFirestore
        .instance
        .collection(CollectionName.orders)
        .where(_legacyOrderStatusFilter(OrderStatus.orderComplete));
    AggregateQuerySnapshot query = await completedOrderList.count().get();
    return query.count ?? 0;
  }

  static Future<int> countRejectedOrders() async {
    final Query<Map<String, dynamic>> rejectedOrderList = FirebaseFirestore
        .instance
        .collection(CollectionName.orders)
        .where(_legacyOrderStatusInFilter([
          OrderStatus.orderCancel,
          OrderStatus.orderRejected,
          OrderStatus.driverRejected
        ]));
    AggregateQuerySnapshot query = await rejectedOrderList.count().get();
    Constant.rejectedOrderLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countOrdersByCustomerId(String id) async {
    final Query<Map<String, dynamic>> orderList = FirebaseFirestore.instance
        .collection(CollectionName.orders)
        .where('customerId', isEqualTo: id);
    AggregateQuerySnapshot query = await orderList.count().get();
    Constant.userOrderLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countSearchUsers(
      String searchQuery, String searchType) async {
    final queryLower = searchQuery.trim().toLowerCase();

    Query<Map<String, dynamic>> userList;

    if (searchType == "email") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.customer)
          .where("searchEmailKeywords", arrayContains: queryLower);
    } else if (searchType == "slug") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.customer)
          .where("searchNameKeywords", arrayContains: queryLower);
    } else if (searchType == "phoneNumber") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.customer)
          .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
          .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff");
    } else {
      userList = FirebaseFirestore.instance.collection(CollectionName.customer);
    }

    final AggregateQuerySnapshot query = await userList.count().get();
    Constant.usersLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<int> countSearchDrivers(
      String searchQuery, String searchType) async {
    final queryLower = searchQuery.trim().toLowerCase();

    Query<Map<String, dynamic>> userList;

    if (searchType == "email") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .where("searchEmailKeywords", arrayContains: queryLower);
    } else if (searchType == "slug") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .where("searchNameKeywords", arrayContains: queryLower);
    } else if (searchType == "phoneNumber") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
          .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff");
    } else {
      userList = FirebaseFirestore.instance.collection(CollectionName.driver);
    }

    final AggregateQuerySnapshot query = await userList.count().get();
    Constant.driverLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<int> countSearchProduct(String searchQuery) async {
    final queryLower = searchQuery.trim().toLowerCase();

    final Query<Map<String, dynamic>> productQuery = FirebaseFirestore.instance
        .collection(CollectionName.product)
        .where('searchKeywords', arrayContains: queryLower);

    final AggregateQuerySnapshot querySnapshot =
        await productQuery.count().get();
    Constant.productLength = querySnapshot.count ?? 0;
    return querySnapshot.count ?? 0;
  }

  static Future<int> countSearchAdminProduct(String searchQuery) async {
    final queryLower = searchQuery.trim().toLowerCase();

    final Query<Map<String, dynamic>> productQuery = FirebaseFirestore.instance
        .collection(CollectionName.adminProduct)
        .where('searchKeywords', arrayContains: queryLower);

    final AggregateQuerySnapshot querySnapshot =
        await productQuery.count().get();
    Constant.adminProductLength = querySnapshot.count ?? 0;
    return querySnapshot.count ?? 0;
  }

  static Future<int> countDriverOrders(String driverId) async {
    try {
      var bookingList = FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where('driverId', isEqualTo: driverId);

      var query = await bookingList.count().get();
      Constant.driverOrderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      developer.log('Error in countDriverOrders: $error');
      return 0;
    }
  }

  static Future<List<UserModel>> getUsers(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      DateTimeRange? dateTimeRange) async {
    List<UserModel> userList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collection =
          FirebaseFirestore.instance.collection(CollectionName.customer);
      final queryLower = searchQuery.trim().toLowerCase();

      Query<Map<String, dynamic>> query;

      if (queryLower.isNotEmpty) {
        if (searchType == "email") {
          query = collection
              .where("searchEmailKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "slug") {
          query = collection
              .where("searchNameKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "phoneNumber") {
          query = collection
              .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
              .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff")
              .orderBy('createdAt', descending: true);
        } else {
          query = collection.orderBy('createdAt', descending: true);
        }
      } else {
        query = collection.orderBy('createdAt', descending: true);
      }

      // Pagination
      if (pageNumber > 1) {
        final previousDocs =
            await query.limit(pageSize * (pageNumber - 1)).get();
        if (previousDocs.docs.isNotEmpty) {
          lastDocument = previousDocs.docs.last;
        }
      }

      final finalQuery =
          lastDocument != null ? query.startAfterDocument(lastDocument) : query;

      final result = await finalQuery.limit(pageSize).get();

      userList =
          result.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
    } catch (error) {
      log("get Users  error: $error");
    }

    return userList;
  }

  static Future<List<ProductModel>> getAllProduct(
      int pageNumber, int pageSize, String searchQuery) async {
    List<ProductModel> productList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collectionRef = fireStore
          .collection(CollectionName.product)
          .orderBy('createAt', descending: true);
      if (searchQuery.trim().isNotEmpty) {
        final queryLower = searchQuery.trim().toLowerCase();

        if (pageNumber > 1) {
          final prevDocs = await collectionRef
              .where('searchKeywords', arrayContains: queryLower)
              .limit(pageSize * (pageNumber - 1))
              .get();

          if (prevDocs.docs.isNotEmpty) {
            lastDocument = prevDocs.docs.last;
          }
        }

        Query<Map<String, dynamic>> query = collectionRef.where(
          'searchKeywords',
          arrayContains: queryLower,
        );

        if (lastDocument != null) {
          query = query.startAfterDocument(lastDocument);
        }

        final snapshot = await query.limit(pageSize).get();

        productList = snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data()))
            .toList();
      } else {
        if (pageNumber > 1) {
          final prevDocs =
              await collectionRef.limit(pageSize * (pageNumber - 1)).get();

          if (prevDocs.docs.isNotEmpty) {
            lastDocument = prevDocs.docs.last;
          }
        }

        Query<Map<String, dynamic>> query = collectionRef;

        if (lastDocument != null) {
          query = query.startAfterDocument(lastDocument);
        }

        final snapshot = await query.limit(pageSize).get();

        productList = snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data()))
            .toList();
      }
    } catch (error) {
      developer.log("Error in getAllProduct: $error");
    }

    return productList;
  }

  static Future<List<ProductModel>> getAllAdminProduct(
      int pageNumber, int pageSize, String searchQuery) async {
    List<ProductModel> productList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collectionRef = fireStore
          .collection(CollectionName.adminProduct)
          .orderBy('createAt', descending: true);
      if (searchQuery.trim().isNotEmpty) {
        final queryLower = searchQuery.trim().toLowerCase();

        if (pageNumber > 1) {
          final prevDocs = await collectionRef
              .where('searchKeywords', arrayContains: queryLower)
              .limit(pageSize * (pageNumber - 1))
              .get();

          if (prevDocs.docs.isNotEmpty) {
            lastDocument = prevDocs.docs.last;
          }
        }

        Query<Map<String, dynamic>> query = collectionRef.where(
          'searchKeywords',
          arrayContains: queryLower,
        );

        if (lastDocument != null) {
          query = query.startAfterDocument(lastDocument);
        }

        final snapshot = await query.limit(pageSize).get();

        productList = snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data()))
            .toList();
      } else {
        if (pageNumber > 1) {
          final prevDocs =
              await collectionRef.limit(pageSize * (pageNumber - 1)).get();

          if (prevDocs.docs.isNotEmpty) {
            lastDocument = prevDocs.docs.last;
          }
        }

        Query<Map<String, dynamic>> query = collectionRef;

        if (lastDocument != null) {
          query = query.startAfterDocument(lastDocument);
        }

        final snapshot = await query.limit(pageSize).get();

        productList = snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data()))
            .toList();
      }
    } catch (error) {
      developer.log("Error in getAllProduct: $error");
    }

    return productList;
  }

  static Future<List<ProductModel>> getAllRestaurantProduct(int pageNumber,
      int pageSize, String searchQuery, String restaurantId) async {
    List<ProductModel> productList = [];
    try {
      DocumentSnapshot? lastDocument;
      if (searchQuery.isNotEmpty) {
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .where(
                'productName',
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .where(
                'productName',
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('createAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ProductModel productModel = ProductModel.fromJson(element.data());
              productList.add(productModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .where(
                'productName',
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('createAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ProductModel productModel = ProductModel.fromJson(element.data());
              productList.add(productModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      } else {
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('createAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('createAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ProductModel productModel = ProductModel.fromJson(element.data());
              productList.add(productModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.product)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('createAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ProductModel productModel = ProductModel.fromJson(element.data());
              productList.add(productModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return productList;
  }

  static Future<int> countDrivers() async {
    final CollectionReference<Map<String, dynamic>> userList =
        FirebaseFirestore.instance.collection(CollectionName.driver);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.driverLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countUnverifiedDrivers() async {
    int count = 0;

    final snapshot = await FirebaseFirestore.instance
        .collection(CollectionName.driver)
        .where('isVerified', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      final driver = DriverUserModel.fromJson(doc.data());

      if (driver.verifyDocument != null && driver.verifyDocument!.isNotEmpty) {
        count++;
      }
    }

    Constant.unVerifiedDriver = count;
    return count;
  }

  static Future<int> countDriversWithMonth(DateTimeRange? dateTimeRange) async {
    final CollectionReference<Map<String, dynamic>> ordersCollection =
        FirebaseFirestore.instance.collection(CollectionName.driver);

    Query<Map<String, dynamic>> restaurantList = ordersCollection;

    if (dateTimeRange != null) {
      restaurantList = restaurantList
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
    }

    AggregateQuerySnapshot query = await restaurantList.count().get();
    Constant.driverLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<int> countUnVerifiedOwner() async {
    int count = 0;

    final snapshot = await FirebaseFirestore.instance
        .collection(CollectionName.owner)
        .where('isVerified', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      final owner = OwnerModel.fromJson(doc.data());

      if (owner.verifyDocument != null && owner.verifyDocument!.isNotEmpty) {
        count++;
      }
    }

    Constant.unVerifiedOwner = count;
    return count;
  }

  static Future<int> countRestaurantReview(String restaurantId) async {
    final Query<Map<String, dynamic>> userList = FirebaseFirestore.instance
        .collection(CollectionName.reviewCustomer)
        .where('vendorId', isEqualTo: restaurantId);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.restaurantReviewLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<int> countOrders() async {
    try {
      final CollectionReference<Map<String, dynamic>> bookingList =
          FirebaseFirestore.instance.collection(CollectionName.orders);
      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.orderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      developer.log("countOrders Error: $error");
      return 0;
    }
  }

  static Future<int> countStatusWiseBooking(
      {required String driverId,
      required String status,
      required DateTimeRange dateTimeRange,
      required String restaurantId}) async {
    try {
      final CollectionReference<Map<String, dynamic>> ordersCollection =
          FirebaseFirestore.instance.collection(CollectionName.orders);
      Query<Map<String, dynamic>> bookingList = ordersCollection
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThan: dateTimeRange.end);

      if (status != 'All') {
        bookingList = bookingList.where(_legacyOrderStatusFilter(status));
      }

      if (driverId.isNotEmpty && driverId != 'All') {
        bookingList = bookingList.where('driverId', isEqualTo: driverId);
      }

      if (restaurantId.isNotEmpty && restaurantId != 'All') {
        bookingList = bookingList.where('vendorId', isEqualTo: restaurantId);
      }

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.orderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      developer.log("countStatusWiseBooking Error: $error");
      return 0;
    }
  }

  static Future<int> countRestaurantOrders(String restaurantID) async {
    try {
      final Query<Map<String, dynamic>> bookingList = FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: restaurantID);

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.restaurantOrderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      developer.log("countRestaurantOrders Error: $error");
      return 0;
    }
  }

  static Future<int> countStatusWiseOrder(
      String status, DateTimeRange? dateTimeRange) async {
    try {
      Query<Map<String, dynamic>> bookingList =
          FirebaseFirestore.instance.collection(CollectionName.orders);

      if (status == 'All') {
        bookingList = bookingList
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange!.start)
            .where('createdAt', isLessThan: dateTimeRange.end);
      } else {
        bookingList = bookingList
            .where(_legacyOrderStatusFilter(status))
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange!.start)
            .where('createdAt', isLessThan: dateTimeRange.end);
      }

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.orderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (error) {
      developer.log("countStatusWiseOrder Error: $error");
      return 0;
    }
  }

  static Future<int> countStatusWiseRestaurantOrder(
      String status, DateTimeRange? dateTimeRange, String restaurantID) async {
    try {
      Query<Map<String, dynamic>> bookingList = FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: restaurantID)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThan: dateTimeRange.end);

      if (status != 'All') {
        bookingList = bookingList.where(_legacyOrderStatusFilter(status));
      }

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.restaurantOrderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (e) {
      developer.log("countStatusWiseRestaurantOrder Error: $e");
      return 0;
    }
  }

  static Future<int> countStatusWiseUserOrder(
      String status, DateTimeRange? dateTimeRange, String customerId) async {
    try {
      Query<Map<String, dynamic>> bookingList = FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where('customerId', isEqualTo: customerId)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThan: dateTimeRange.end);

      if (status != 'All') {
        bookingList = bookingList.where(_legacyOrderStatusFilter(status));
      }

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.userOrderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (e) {
      developer.log("countStatusWiseRestaurantOrder Error: $e");
      return 0;
    }
  }

  static Future<int> countStatusWiseOrderDriver(
      {required String status,
      required DateTimeRange dateTimeRange,
      required String driverId}) async {
    try {
      Query<Map<String, dynamic>> bookingList = FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where('driverId', isEqualTo: driverId)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange.start,
              isLessThan: dateTimeRange.end);

      if (status != 'All') {
        bookingList = bookingList.where(_legacyOrderStatusFilter(status));
      }

      AggregateQuerySnapshot query = await bookingList.count().get();
      Constant.driverOrderLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (e) {
      developer.log("countStatusWiseOrderDriver Error: $e");
      return 0;
    }
  }

  static Future<int> countRestaurants() async {
    try {
      final CollectionReference<Map<String, dynamic>> restaurantList =
          FirebaseFirestore.instance.collection(CollectionName.vendors);
      AggregateQuerySnapshot query = await restaurantList.count().get();
      Constant.restaurantLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (e) {
      developer.log("countRestaurants Error: $e");
      return 0;
    }
  }

  static Future<int> countOwners() async {
    try {
      final CollectionReference<Map<String, dynamic>> ownerList =
          FirebaseFirestore.instance.collection(CollectionName.owner);
      AggregateQuerySnapshot query = await ownerList.count().get();
      Constant.ownerLength = query.count ?? 0;
      return query.count ?? 0;
    } catch (e) {
      developer.log("countOwners Error: $e");
      return 0;
    }
  }

  static Future<int> countRestaurantsWithMonth(
      DateTimeRange? dateTimeRange) async {
    final CollectionReference<Map<String, dynamic>> ordersCollection =
        FirebaseFirestore.instance.collection(CollectionName.vendors);

    Query<Map<String, dynamic>> restaurantList = ordersCollection;

    if (dateTimeRange != null) {
      restaurantList = restaurantList
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
    }

    AggregateQuerySnapshot query = await restaurantList.count().get();
    Constant.restaurantLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<int> countOwnersWithMonth(DateTimeRange? dateTimeRange) async {
    final CollectionReference<Map<String, dynamic>> ownerCollection =
        FirebaseFirestore.instance.collection(CollectionName.owner);

    Query<Map<String, dynamic>> ownerList = ownerCollection;

    if (dateTimeRange != null) {
      ownerList = ownerList
          .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
          .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
    }

    AggregateQuerySnapshot query = await ownerList.count().get();
    Constant.ownerLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<int> countSearchRestaurant(String searchQuery) async {
    try {
      final queryLower = searchQuery.trim().toLowerCase();

      final Query<Map<String, dynamic>> productQuery = FirebaseFirestore
          .instance
          .collection(CollectionName.vendors)
          .where('searchKeywords', arrayContains: queryLower);

      final AggregateQuerySnapshot querySnapshot =
          await productQuery.count().get();
      Constant.restaurantLength = querySnapshot.count ?? 0;
      return querySnapshot.count ?? 0;
    } catch (e) {
      developer.log("count Search Restaurant Error: $e");
      return 0;
    }
  }

  static Future<int> countSearchOwner(
      String searchQuery, String searchType) async {
    final queryLower = searchQuery.trim().toLowerCase();

    Query<Map<String, dynamic>> userList;

    if (searchType == "email") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .where("searchEmailKeywords", arrayContains: queryLower);
    } else if (searchType == "slug") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .where("searchNameKeywords", arrayContains: queryLower);
    } else if (searchType == "phoneNumber") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
          .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff");
    } else {
      userList = FirebaseFirestore.instance.collection(CollectionName.owner);
    }

    final AggregateQuerySnapshot query = await userList.count().get();
    Constant.ownerLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<List<DriverUserModel>> getAllDriver() async {
    List<DriverUserModel> driverUserModelList = [];
    await fireStore
        .collection(CollectionName.driver)
        .orderBy('createdAt', descending: true)
        .get()
        .then((value) {
      for (var element in value.docs) {
        DriverUserModel driverUserModel =
            DriverUserModel.fromJson(element.data());
        driverUserModelList.add(driverUserModel);
      }
    }).catchError((error) {
      developer.log(error.toString());
    });
    return driverUserModelList;
  }

  static Future<List<OwnerModel>> getAllOwner() async {
    List<OwnerModel> ownerList = [];
    try {
      final snapshot = await fireStore
          .collection(CollectionName.owner)
          .orderBy('createdAt', descending: true)
          .get();
      for (var doc in snapshot.docs) {
        ownerList.add(OwnerModel.fromJson(doc.data()));
      }
    } catch (error) {
      log(error.toString());
    }
    return ownerList;
  }

  static Future<List<OrderModel>> getOrders(
      int pageNumber,
      int pageSize,
      String status,
      DateTimeRange? dateTimeRange,
      String driverId,
      String restaurantId) async {
    List<OrderModel> ordersList = [];

    try {
      bool isDriverAll = driverId == '' || driverId == 'All';
      bool isStatusAll = status == 'All';
      bool isRestaurantAll = restaurantId == '' || restaurantId == 'All';

      if (isStatusAll && isDriverAll) {
        DocumentSnapshot? lastDocument;
        var baseQuery = fireStore.collection(CollectionName.orders).where(
            'createdAt',
            isGreaterThanOrEqualTo: dateTimeRange!.start,
            isLessThanOrEqualTo: dateTimeRange.end);

        if (!isRestaurantAll) {
          baseQuery = baseQuery.where('vendorId', isEqualTo: restaurantId);
        }

        baseQuery = baseQuery.orderBy('createdAt', descending: true);

        if (pageNumber > 1) {
          var documents =
              await baseQuery.limit(pageSize * (pageNumber - 1)).get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }

        var pagedQuery = baseQuery;
        if (lastDocument != null) {
          pagedQuery = baseQuery.startAfterDocument(lastDocument);
        }

        await pagedQuery.limit(pageSize).get().then((value) {
          for (var element in value.docs) {
            ordersList.add(OrderModel.fromJson(element.data()));
          }
        }).catchError((error) {
          developer.log(error.toString());
        });
      } else if (!isDriverAll) {
        DocumentSnapshot? lastDocument;
        var baseQuery = fireStore
            .collection(CollectionName.orders)
            .where('driverId', isEqualTo: driverId)
            .where('createdAt',
                isGreaterThanOrEqualTo: dateTimeRange!.start,
                isLessThanOrEqualTo: dateTimeRange.end);

        if (!isStatusAll) {
          baseQuery = baseQuery.where(_legacyOrderStatusFilter(status));
        }

        if (!isRestaurantAll) {
          baseQuery = baseQuery.where('vendorId', isEqualTo: restaurantId);
        }

        baseQuery = baseQuery.orderBy('createdAt', descending: true);

        if (pageNumber > 1) {
          var documents =
              await baseQuery.limit(pageSize * (pageNumber - 1)).get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }

        var pagedQuery = baseQuery;
        if (lastDocument != null) {
          pagedQuery = baseQuery.startAfterDocument(lastDocument);
        }

        await pagedQuery.limit(pageSize).get().then((value) {
          for (var element in value.docs) {
            ordersList.add(OrderModel.fromJson(element.data()));
          }
        }).catchError((error) {
          developer.log(error.toString());
        });
      } else {
        DocumentSnapshot? lastDocument;
        var baseQuery = fireStore
            .collection(CollectionName.orders)
            .where(_legacyOrderStatusFilter(status))
            .where('createdAt',
                isGreaterThanOrEqualTo: dateTimeRange!.start,
                isLessThanOrEqualTo: dateTimeRange.end);

        if (!isRestaurantAll) {
          baseQuery = baseQuery.where('vendorId', isEqualTo: restaurantId);
        }

        baseQuery = baseQuery.orderBy('createdAt', descending: true);

        if (pageNumber > 1) {
          var documents =
              await baseQuery.limit(pageSize * (pageNumber - 1)).get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }

        var pagedQuery = baseQuery;
        if (lastDocument != null) {
          pagedQuery = baseQuery.startAfterDocument(lastDocument);
        }

        await pagedQuery.limit(pageSize).get().then((value) {
          for (var element in value.docs) {
            ordersList.add(OrderModel.fromJson(element.data()));
          }
        }).catchError((error) {
          developer.log(error.toString());
        });
      }
    } catch (error) {
      developer.log(error.toString());
    }

    return ordersList;
  }

  static Future<List<OrderModel>> getRestaurantOrders(
      int pageNumber,
      int pageSize,
      String status,
      DateTimeRange? dateTimeRange,
      String restaurantID) async {
    List<OrderModel> bookingList = [];
    try {
      if (status == 'All') {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      } else {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('vendorId', isEqualTo: restaurantID)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return bookingList;
  }

  static Future<List<OrderModel>> getUserOrder(int pageNumber, int pageSize,
      String status, DateTimeRange? dateTimeRange, String customerId) async {
    List<OrderModel> bookingList = [];
    try {
      if (status == 'All') {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      } else {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('customerId', isEqualTo: customerId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return bookingList;
  }

  static Future<List<DriverUserModel>> getDriver(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      DateTimeRange? dateTimeRange) async {
    List<DriverUserModel> userList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collection =
          FirebaseFirestore.instance.collection(CollectionName.driver);
      final queryLower = searchQuery.trim().toLowerCase();

      Query<Map<String, dynamic>> query;

      if (queryLower.isNotEmpty) {
        if (searchType == "email") {
          query = collection
              .where("searchEmailKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "slug") {
          query = collection
              .where("searchNameKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "phoneNumber") {
          query = collection
              .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
              .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff")
              .orderBy('createdAt', descending: true);
        } else {
          query = collection.orderBy('createdAt', descending: true);
        }
      } else {
        query = collection.orderBy('createdAt', descending: true);
      }

      // Pagination
      if (pageNumber > 1) {
        final previousDocs =
            await query.limit(pageSize * (pageNumber - 1)).get();
        if (previousDocs.docs.isNotEmpty) {
          lastDocument = previousDocs.docs.last;
        }
      }

      final finalQuery =
          lastDocument != null ? query.startAfterDocument(lastDocument) : query;

      final result = await finalQuery.limit(pageSize).get();

      userList = result.docs
          .map((doc) => DriverUserModel.fromJson(doc.data()))
          .toList();
    } catch (error) {
      log("get Users  error: $error");
    }

    return userList;
  }

  static Future<List<DriverUserModel>> getUnverifiedDriver(
      int pageNumber, int pageSize) async {
    List<DriverUserModel> driverList = [];
    try {
      DocumentSnapshot? lastDocument;

      if (pageNumber > 1) {
        var documents = await fireStore
            .collection(CollectionName.driver)
            .where("isVerified", isEqualTo: false)
            .orderBy('createdAt', descending: true)
            .limit(pageSize * (pageNumber - 1))
            .get();

        if (documents.docs.isNotEmpty) {
          lastDocument = documents.docs.last;
        }
      }

      Query query = fireStore
          .collection(CollectionName.driver)
          .where("isVerified", isEqualTo: false)
          .orderBy('createdAt', descending: true)
          .limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      var snapshot = await query.get();
      for (var element in snapshot.docs) {
        DriverUserModel driverUserModel =
            DriverUserModel.fromJson(element.data() as Map<String, dynamic>);
        if (driverUserModel.verifyDocument != null &&
            driverUserModel.verifyDocument!.isNotEmpty) {
          driverList.add(driverUserModel);
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return driverList;
  }

  static Future<List<OwnerModel>> getNewOwner(
      int pageNumber, int pageSize) async {
    List<OwnerModel> ownerList = [];
    try {
      DocumentSnapshot? lastDocument;

      if (pageNumber > 1) {
        var documents = await fireStore
            .collection(CollectionName.owner)
            .where("isVerified", isEqualTo: false)
            .orderBy('createdAt', descending: true)
            .limit(pageSize * (pageNumber - 1))
            .get();

        if (documents.docs.isNotEmpty) {
          lastDocument = documents.docs.last;
        }
      }

      Query query = fireStore
          .collection(CollectionName.owner)
          .where("isVerified", isEqualTo: false)
          .orderBy('createdAt', descending: true)
          .limit(pageSize);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      var snapshot = await query.get();
      for (var element in snapshot.docs) {
        OwnerModel ownerModel =
            OwnerModel.fromJson(element.data() as Map<String, dynamic>);
        if (ownerModel.verifyDocument != null &&
            ownerModel.verifyDocument!.isNotEmpty) {
          ownerList.add(ownerModel);
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return ownerList;
  }

  static Future<List<ReviewModel>> getRestaurantReview(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      String restaurantId) async {
    List<ReviewModel> restaurantReviewList = [];
    try {
      DocumentSnapshot? lastDocument;
      if (searchQuery.isNotEmpty) {
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .where('type', isEqualTo: Constant.restaurant)
              .where(
                searchType,
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('date', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .where('type', isEqualTo: Constant.restaurant)
              .where(
                searchType,
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('date', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ReviewModel driverModel = ReviewModel.fromJson(element.data());
              restaurantReviewList.add(driverModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .where('type', isEqualTo: Constant.restaurant)
              .where(
                searchType,
                isGreaterThanOrEqualTo: searchQuery,
                isLessThan: "$searchQuery\uf8ff",
              )
              .orderBy('date', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ReviewModel driverModel = ReviewModel.fromJson(element.data());
              restaurantReviewList.add(driverModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      } else {
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('date', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('date', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ReviewModel driverModel = ReviewModel.fromJson(element.data());
              restaurantReviewList.add(driverModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.reviewCustomer)
              .where('vendorId', isEqualTo: restaurantId)
              .orderBy('date', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              ReviewModel driverModel = ReviewModel.fromJson(element.data());
              restaurantReviewList.add(driverModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return restaurantReviewList;
  }

  static Future<List<OrderModel>> getDriverOrders(int pageNumber, int pageSize,
      String status, DateTimeRange? dateTimeRange, String driverId) async {
    List<OrderModel> bookingList = [];
    try {
      if (status == 'All') {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      } else {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.orders)
              .where('driverId', isEqualTo: driverId)
              .where(_legacyOrderStatusFilter(status))
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              OrderModel bookingModel = OrderModel.fromJson(element.data());
              bookingList.add(bookingModel);
            }
          }).catchError((error) {
            developer.log(error.toString());
          });
        }
      }
    } catch (error) {
      developer.log(error.toString());
    }
    return bookingList;
  }

  static Future<bool> updateDriver(DriverUserModel driverUserModel) async {
    final driverId = driverUserModel.driverId?.trim() ?? '';
    if (driverId.isEmpty) return false;
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('manageDriverAccount')
          .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': driverUserModel.toJson(),
      });
      return result.data['success'] == true;
    } catch (error, stack) {
      developer.log("updateDriver Error: $error",
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateDriverZoneIds(
      {required String driverId, required List<String> zoneIds}) async {
    final safeDriverId = driverId.trim();
    if (safeDriverId.isEmpty) return false;
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('manageDriverAccount')
          .call<Map<String, dynamic>>({
        'driverId': safeDriverId,
        'profile': {'zoneIds': zoneIds},
      });
      return result.data['success'] == true;
    } catch (error, stack) {
      developer.log('Failed to update driver zones through manageDriverAccount',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> deleteDriverAccount(String driverId) async {
    final safeDriverId = driverId.trim();
    if (safeDriverId.isEmpty) return false;
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('deleteDriverAccount')
          .call<Map<String, dynamic>>({'driverId': safeDriverId});
      return result.data['success'] == true;
    } catch (error, stack) {
      developer.log('Failed to remove driver through deleteDriverAccount',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> updateNewOwner(OwnerModel ownerModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .doc(ownerModel.id)
          .set(ownerModel.toJson());
      return true;
    } catch (error) {
      developer.log("updateOwner Error: $error");
      return false;
    }
  }

  static Future<bool> addRestaurant(VendorModel vendorModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.vendors)
          .doc(vendorModel.id)
          .set(vendorModel.toJson());
      return true;
    } catch (error) {
      developer.log("addRestaurant Error: $error");
      return false;
    }
  }

  static Future<bool> addUser(UserModel userModel) async {
    bool isUpdate = false;
    try {
      await fireStore
          .collection(CollectionName.customer)
          .doc(userModel.id)
          .set(userModel.toJson());
      isUpdate = true;
    } catch (e, stack) {
      developer.log("Failed to update user", error: e, stackTrace: stack);
    }
    return isUpdate;
  }

  static Future<bool> addOwner(OwnerModel ownerModel) async {
    bool isUpdate = false;
    try {
      await fireStore
          .collection(CollectionName.owner)
          .doc(ownerModel.id)
          .set(ownerModel.toJson());
      isUpdate = true;
    } catch (e, stack) {
      developer.log("Failed to update user", error: e, stackTrace: stack);
    }
    return isUpdate;
  }

  static Future<bool> addDeliveryBoy(DriverUserModel driverUserModel) async {
    final driverId = driverUserModel.driverId?.trim() ?? '';
    if (driverId.isEmpty) return false;
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('manageDriverAccount')
          .call<Map<String, dynamic>>({
        'driverId': driverId,
        'profile': driverUserModel.toJson(),
      });
      return result.data['success'] == true;
    } catch (error, stack) {
      developer.log("Failed to create driver profile",
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<DocumentsModel?> getDocumentByDocumentId(String id) async {
    DocumentsModel? documentModel;

    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.documents)
          .doc(id)
          .get();
      if (value.exists) {
        documentModel = DocumentsModel.fromJson(value.data()!);
      }
    } catch (e, stack) {
      developer.log("Error fetching document by id",
          error: e, stackTrace: stack);
    }
    return documentModel;
  }

  static Future<List<DocumentModel>?> getDocumentsList(
      {required String? userType}) async {
    List<DocumentModel> documentList = <DocumentModel>[];

    try {
      var value = await fireStore
          .collection(CollectionName.documents)
          .where("type", isEqualTo: userType)
          .where('active', isEqualTo: true)
          .get();
      for (var element in value.docs) {
        DocumentModel categoryModel = DocumentModel.fromJson(element.data());
        documentList.add(categoryModel);
      }
    } catch (e, stack) {
      developer.log("Error fetching documents list",
          error: e, stackTrace: stack);
    }
    return documentList;
  }

  static Future<DriverUserModel?> getDriverByDriverID(String id) async {
    DriverUserModel? driverUserModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.driver)
          .doc(id)
          .get();
      if (value.exists) {
        driverUserModel = DriverUserModel.fromJson(value.data()!);
      } else {
        driverUserModel = DriverUserModel(firstName: "Unknown Driver");
      }
    } catch (e, stack) {
      developer.log("Error fetching driver by id", error: e, stackTrace: stack);
    }
    return driverUserModel;
  }

  static Future<OwnerModel?> getOwnerByOwnerId(String ownerId) async {
    OwnerModel? ownerModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .doc(ownerId)
          .get();
      if (value.exists) {
        ownerModel = OwnerModel.fromJson(value.data()!);
      } else {
        ownerModel = OwnerModel(firstName: "Unknown Owner");
      }
    } catch (e, stack) {
      developer.log("Error fetching owner by id", error: e, stackTrace: stack);
    }
    return ownerModel;
  }

  static Future<UserModel?> getCustomerByCustomerID(String id) async {
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.customer)
          .doc(id)
          .get();
      if (value.exists) {
        return UserModel.fromJson(value.data()!);
      } else {
        return UserModel(firstName: "Unknown User");
      }
    } catch (e) {
      developer.log("getCustomerByCustomerID Error: $e");
      return null;
    }
  }

  static Future<VendorModel?> getRestaurantByRestaurantId(String uuid) async {
    try {
      var value =
          await fireStore.collection(CollectionName.vendors).doc(uuid).get();
      if (value.exists) {
        return VendorModel.fromJson(value.data()!);
      }
    } catch (e) {
      developer.log("getRestaurantByRestaurantId Error: $e");
    }
    return null;
  }

  static Future<OrderModel?> getOrderByOrderId(String orderId) async {
    OrderModel? orderModel;

    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .doc(orderId)
          .get();
      if (value.exists) {
        orderModel = OrderModel.fromJson(value.data()!);
      } else {
        log("No Order Found for $orderId");
      }
    } catch (e, stack) {
      developer.log("Error fetching order by id", error: e, stackTrace: stack);
    }
    return orderModel;
  }

  static Future<List<OrderModel>> getOrderByUserId(String? userId) async {
    List<OrderModel> orderList = [];
    try {
      var querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('customerId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      developer.log("📦 Orders docs found: ${querySnapshot.docs.length}");
      for (var element in querySnapshot.docs) {
        orderList.add(OrderModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log('Error fetching orders for user $userId: $e');
    }
    return orderList;
  }

  static Future<List<OrderModel>> getAllOrderByRestaurant(
      String? restaurantId) async {
    List<OrderModel> orderList = [];
    try {
      var querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: restaurantId)
          .orderBy('createdAt', descending: true)
          .get();

      orderList =
          querySnapshot.docs.map((e) => OrderModel.fromJson(e.data())).toList();
    } catch (error) {
      developer.log('Error in getAllOrderByRestaurant: $error');
    }
    return orderList;
  }

  static Future<ProductModel?> getProductByProductId(String productId) async {
    try {
      var value = await fireStore
          .collection(CollectionName.product)
          .where('id', isEqualTo: productId)
          .get();

      if (value.docs.isNotEmpty) {
        return ProductModel.fromJson(value.docs.first.data());
      }

      // Fall back to admin-managed products (not tied to a vendor).
      final admin = await fireStore
          .collection(CollectionName.adminProduct)
          .where('id', isEqualTo: productId)
          .get();
      if (admin.docs.isNotEmpty) {
        return ProductModel.fromJson(admin.docs.first.data());
      }
    } catch (error) {
      developer.log('Error in getProductByProductId: $error');
    }
    return null;
  }

  static Future<List<OrderModel>> dataForOrdersPdf(DateTimeRange? dateTimeRange,
      String driverId, String bookingStatus, String selectTimeStatus) async {
    List<OrderModel> ordersList = [];

    try {
      Query query = fireStore.collection(CollectionName.orders);

      if (bookingStatus != 'All') {
        query = query.where(_legacyOrderStatusFilter(bookingStatus));
      }

      if (driverId != 'All') {
        query = query.where('driverId', isEqualTo: driverId);
      }

      if (selectTimeStatus != 'All' && dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      query = query.orderBy('createdAt', descending: true);

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        OrderModel orderModel =
            OrderModel.fromJson(element.data() as Map<String, dynamic>);
        ordersList.add(orderModel);
      }
    } catch (error) {
      developer.log('Error fetching PDF cab data: $error');
    }

    return ordersList;
  }

  static Future<List<OrderModel>> dataForOrdersPdfFromRestaurant(
      DateTimeRange? dateTimeRange,
      String bookingStatus,
      String restaurantId,
      String selectTimeStatus) async {
    List<OrderModel> ordersList = [];

    try {
      Query query = fireStore.collection(CollectionName.orders);

      if (bookingStatus != 'All') {
        query = query.where(_legacyOrderStatusFilter(bookingStatus));
      }

      if (restaurantId != '') {
        query = query.where('vendorId', isEqualTo: restaurantId);
      }

      if (selectTimeStatus != 'All' && dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      query = query.orderBy('createdAt', descending: true);

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        OrderModel orderModel =
            OrderModel.fromJson(element.data() as Map<String, dynamic>);
        ordersList.add(orderModel);
      }
    } catch (error) {
      developer.log('Error fetching PDF cab data: $error');
    }

    return ordersList;
  }

  static Future<List<OrderModel>> dataForOrdersPdfFromDriver(
      DateTimeRange? dateTimeRange,
      String bookingStatus,
      String driverId,
      String selectTimeStatus) async {
    List<OrderModel> ordersList = [];

    try {
      Query query = fireStore.collection(CollectionName.orders);

      // 🔹 Filter by order status
      if (bookingStatus != 'All') {
        query = query.where(_legacyOrderStatusFilter(bookingStatus));
      }

      // 🔹 Filter by driver
      if (driverId.isNotEmpty) {
        query = query.where('driverId', isEqualTo: driverId);
      }

      // 🔹 Filter by date range
      if (selectTimeStatus != 'All' && dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      // 🔹 Order by date
      query = query.orderBy('createdAt', descending: true);

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        OrderModel orderModel =
            OrderModel.fromJson(element.data() as Map<String, dynamic>);
        ordersList.add(orderModel);
      }
    } catch (error) {
      developer.log('Error fetching Driver PDF data: $error');
    }

    return ordersList;
  }

  static Future<List<OrderModel>> dataForOrdersPdfFromCustomer(
      DateTimeRange? dateTimeRange,
      String bookingStatus,
      String customerId,
      String selectTimeStatus) async {
    List<OrderModel> ordersList = [];

    try {
      Query query = fireStore.collection(CollectionName.orders);

      // 🔹 Filter by order status
      if (bookingStatus != 'All') {
        query = query.where(_legacyOrderStatusFilter(bookingStatus));
      }

      // 🔹 Filter by driver
      if (customerId.isNotEmpty) {
        query = query.where('customerId', isEqualTo: customerId);
      }

      // 🔹 Filter by date range
      if (selectTimeStatus != 'All' && dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      // 🔹 Order by date
      query = query.orderBy('createdAt', descending: true);

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        OrderModel orderModel =
            OrderModel.fromJson(element.data() as Map<String, dynamic>);
        ordersList.add(orderModel);
      }
    } catch (error) {
      developer.log('Error fetching Customer PDF data: $error');
    }

    return ordersList;
  }

  static Future<List<WithdrawModel>> dataForPayOutRequestPdf(
      DateTimeRange? dateTimeRange, String type, String status) async {
    List<WithdrawModel> payoutRequestList = [];

    try {
      Query query = fireStore.collection(CollectionName.withDrawHistory);
      if (dateTimeRange != null) {
        query = query
            .where('createdDate', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdDate', isLessThanOrEqualTo: dateTimeRange.end);
      }
      if (status != "All") {
        query = query.where('paymentStatus', isEqualTo: status);
      }
      if (type != "All") {
        if (type == "Driver") {
          query = query.where('type', isEqualTo: 'driver');
        } else if (type == "Restaurant") {
          query = query.where('type', isEqualTo: 'restaurant');
        }
      }
      query = query.orderBy('createdDate', descending: true);

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        WithdrawModel orderModel =
            WithdrawModel.fromJson(element.data() as Map<String, dynamic>);
        payoutRequestList.add(orderModel);
      }
    } catch (error) {
      if (kDebugMode) {
        print('Error in get payout request PDF: $error');
      }
    }
    return payoutRequestList;
  }

  static Future<List<DriverUserModel>> dataForDriverUserPdf(
      DateTimeRange? dateTimeRange) async {
    List<DriverUserModel> driverUserList = [];
    try {
      QuerySnapshot querySnapshot;
      querySnapshot = await fireStore
          .collection(CollectionName.driver)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThanOrEqualTo: dateTimeRange.end)
          .orderBy('createdAt', descending: true)
          .get();
      for (var element in querySnapshot.docs) {
        DriverUserModel orderModel =
            DriverUserModel.fromJson(element.data() as Map<String, dynamic>);
        driverUserList.add(orderModel);
      }
    } catch (error) {
      developer.log("error in get Driver history $error");
    }
    return driverUserList;
  }

  static Future<List<VendorModel>> dataForRestaurantPdf(
      DateTimeRange? dateTimeRange) async {
    List<VendorModel> restaurantList = [];
    try {
      QuerySnapshot querySnapshot;
      querySnapshot = await fireStore
          .collection(CollectionName.vendors)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThanOrEqualTo: dateTimeRange.end)
          .orderBy('createdAt', descending: true)
          .get();
      for (var element in querySnapshot.docs) {
        VendorModel orderModel =
            VendorModel.fromJson(element.data() as Map<String, dynamic>);
        restaurantList.add(orderModel);
      }
    } catch (error) {
      developer.log("error in get restaurant history $error");
    }
    return restaurantList;
  }

  static Future<List<OwnerModel>> dataForOwnerPdf(
      DateTimeRange? dateTimeRange) async {
    List<OwnerModel> ownerList = [];
    try {
      QuerySnapshot querySnapshot;
      querySnapshot = await fireStore
          .collection(CollectionName.owner)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThanOrEqualTo: dateTimeRange.end)
          .orderBy('createdAt', descending: true)
          .get();
      for (var element in querySnapshot.docs) {
        OwnerModel ownerModel =
            OwnerModel.fromJson(element.data() as Map<String, dynamic>);
        ownerList.add(ownerModel);
      }
    } catch (error) {
      developer.log("error in get restaurant history $error");
    }
    return ownerList;
  }

  static Future<List<UserModel>> dataForCustomersPdf(
      DateTimeRange? dateTimeRange) async {
    List<UserModel> customerList = [];
    try {
      QuerySnapshot querySnapshot;
      querySnapshot = await fireStore
          .collection(CollectionName.customer)
          .where('createdAt',
              isGreaterThanOrEqualTo: dateTimeRange!.start,
              isLessThanOrEqualTo: dateTimeRange.end)
          .orderBy('createdAt', descending: true)
          .get();
      for (var element in querySnapshot.docs) {
        UserModel orderModel =
            UserModel.fromJson(element.data() as Map<String, dynamic>);
        customerList.add(orderModel);
      }
    } catch (error) {
      developer.log("error in get customer history $error");
    }
    return customerList;
  }

  static Future<bool> setLandingPageData(String data) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("landing_page")
          .set({"content": data}, SetOptions(merge: true));
      return true;
    } catch (error) {
      return false;
    }
  }

  static Future<List<LanguageModel>> getLanguage() async {
    List<LanguageModel> languageModelList = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.languages)
          .get();

      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          languageModelList.add(LanguageModel.fromJson(data));
        } else {
          developer.log("getLanguage: Document data is null");
        }
      }
    } catch (error) {
      developer.log("getLanguage Error: $error");
    }
    return languageModelList;
  }

  static Future<bool> addLanguage(LanguageModel languageModel) async {
    try {
      await fireStore
          .collection(CollectionName.languages)
          .doc(languageModel.id)
          .set(languageModel.toJson());
      return true;
    } catch (error) {
      developer.log("addLanguage Error: $error");
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> updateLanguage(LanguageModel languageModel) async {
    try {
      await fireStore
          .collection(CollectionName.languages)
          .doc(languageModel.id)
          .update(languageModel.toJson());
      return true;
    } catch (error) {
      developer.log("updateLanguage Error: $error");
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<PaymentModel?> getPayment() async {
    // Provider credentials are server-side only; never fetch settings/payment
    // into the Admin Panel browser session.
    return null;
  }

  static Future<bool> setPayment(PaymentModel paymentModel) async {
    // Refuse client-side writes of gateway credentials and activation flags.
    ShowToastDialog.errorToast(
      "Online payments are disabled until a provider is approved and integrated on the server."
          .tr,
    );
    return false;
  }

  static Future<ConstantModel?> getGeneralSetting() async {
    try {
      final response = await FirebaseFunctions.instance
          .httpsCallable("getAdminGeneralSettings")
          .call();
      final data = Map<String, dynamic>.from(response.data as Map);
      final model = ConstantModel.fromJson(data);
      Constant.constantModel = model;
      Constant.webNotificationKey = model.webNotificationKey ?? "";
      return model;
    } catch (error) {
      developer.log(
          "Failed to fetch allowlisted app settings: ${error.runtimeType}");
      return null;
    }
  }

  static Future<GlobalValueModel?> getGlobalValueSetting() async {
    GlobalValueModel? globalValueModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("globalValue")
          .get();
      if (value.exists) {
        globalValueModel = GlobalValueModel.fromJson(value.data()!);
      }
    } catch (e, stack) {
      developer.log("Failed to fetch global value settings",
          error: e, stackTrace: stack);
    }
    return globalValueModel;
  }

  static Future<bool> setGlobalValueSetting(GlobalValueModel globalValueModel) {
    return FirebaseFirestore.instance
        .collection(CollectionName.settings)
        .doc("globalValue")
        .set(globalValueModel.toJson(), SetOptions(merge: true))
        .then(
      (value) {
        return true;
      },
    ).catchError((error) {
      developer.log("error in set Global value $error");
      return false;
    });
  }

  static Future<bool> setGeneralSetting(ConstantModel constantModel) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable("updateAdminGeneralSettings")
          .call({"patch": constantModel.toJson()});
      return true;
    } catch (error) {
      developer.log("App settings update failed: ${error.runtimeType}");
      return false;
    }
  }

  // ---------------------------------------------------------------
  // Landing page content (public marketing site)
  //
  // Stored at: settings/landing_page
  // Consumed by:
  //   1. Admin panel LandingPageController (read/write)
  //   2. Static HTML landing page at Koolbox/landing_page/ (read only, via
  //      Firebase Web SDK) — changes the admin makes here are reflected on
  //      the marketing site automatically.
  // ---------------------------------------------------------------
  static Future<LandingPageModel?> getLandingPage() async {
    final value = await FirebaseFirestore.instance
        .collection(CollectionName.settings)
        .doc("landing_page")
        .get(const GetOptions(source: Source.server));
    if (value.exists && value.data() != null) {
      return LandingPageModel.fromJson(value.data()!);
    }
    return null;
  }

  static Future<bool> setLandingPage(LandingPageModel model) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("landing_page")
          .set(model.toJson(), SetOptions(merge: true));
      return true;
    } catch (error) {
      developer.log("setLandingPage Error: $error");
      return false;
    }
  }

  static Future<bool> addCurrency(CurrencyModel currencyModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.currencies)
          .doc(currencyModel.id)
          .set(currencyModel.toJson());
      return true;
    } catch (error) {
      developer.log("addCurrency Error: $error");
      return false;
    }
  }

  static Future<bool> updateCurrency(CurrencyModel currencyModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.currencies)
          .doc(currencyModel.id)
          .update(currencyModel.toJson());
      return true;
    } catch (error) {
      developer.log("updateCurrency Error: $error");
      return false;
    }
  }

  static Future<List<CurrencyModel>> getCurrencyList() async {
    List<CurrencyModel> currencyModelList = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.currencies)
          .get();

      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          currencyModelList.add(CurrencyModel.fromJson(data));
        }
      }
    } catch (error) {
      developer.log("getCurrencyList Error: $error");
    }
    return currencyModelList;
  }

  static Future<bool> setContactusSetting(ContactUsModel contactUsModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("contact_us")
          .set(contactUsModel.toJson());
      return true;
    } catch (error) {
      developer.log("setContactusSetting Error: $error");
      return false;
    }
  }

  static Future<ContactUsModel?> getContactusSetting() async {
    ContactUsModel? contactUsModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("contact_us")
          .get();

      if (value.exists) {
        contactUsModel = ContactUsModel.fromJson(value.data()!);
      }
    } catch (e) {
      developer.log("getContactusSetting Error: $e");
    }
    return contactUsModel;
  }

  static Future<Map<String, AdminCommission>> getAdminCommission() async {
    try {
      var doc = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .get();
      if (!doc.exists) return {};
      var data = doc.data()!;
      return {
        "vendor": data["admin_commission_vendor"] != null
            ? AdminCommission.fromJson(data["admin_commission_vendor"])
            : AdminCommission(),
        "driver": data["admin_commission_driver"] != null
            ? AdminCommission.fromJson(data["admin_commission_driver"])
            : AdminCommission(),
      };
    } catch (e) {
      developer.log("getAdminCommission Error: $e");
      return {};
    }
  }

  static Future<bool> setAdminCommission(
      String type, Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("admin_commission")
          .set({"admin_commission_$type": data}, SetOptions(merge: true));

      return true;
    } catch (error) {
      return false;
    }
  }

  static Future<bool> removeRestaurantReview(ReviewModel reviewModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.reviewCustomer)
          .doc(reviewModel.id)
          .delete();
      return true;
    } catch (error) {
      developer.log("removeRestaurantReview Error: $error");
      return false;
    }
  }

  static Future<String> uploadPic(PickedFile image, String fileName,
      String filePath, String mimeType) async {
    UploadTask uploadTask;
    Reference ref =
        FirebaseStorage.instance.ref().child(fileName).child(filePath);

    uploadTask = ref.putData(
        await image.readAsBytes(),
        SettableMetadata(
          contentType: mimeType,
          customMetadata: {'picked-file-path': image.path},
        ));

    String url = await uploadTask.then((taskSnapshot) async {
      String url = await taskSnapshot.ref.getDownloadURL();
      return url;
    });
    return url;
  }

  static Future<List<DocumentsModel>> getDocument() async {
    List<DocumentsModel> documentModelList = [];
    try {
      var value = await fireStore.collection(CollectionName.documents).get();
      for (var element in value.docs) {
        DocumentsModel documentModel = DocumentsModel.fromJson(element.data());
        documentModelList.add(documentModel);
      }
    } catch (error) {
      developer.log("getDocument Error: $error");
    }
    return documentModelList;
  }

  static Future<bool> addDocument(DocumentsModel documentModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.documents)
          .doc(documentModel.id)
          .set(documentModel.toJson());
      return true;
    } catch (error) {
      developer.log("addDocument Error: $error");
      return false;
    }
  }

  /// Fetches every withdraw / payout request for a single driver. Used
  /// by the delivery-boy detail view, which paginates the resulting list
  /// client-side (the per-driver history is small enough that one
  /// round-trip + in-memory paging is simpler than the cursor approach
  /// `getPayoutRequest` uses for the global view).
  static Future<List<WithdrawModel>> getWithdrawRequestsByDriverId(
      String driverId) async {
    final List<WithdrawModel> list = [];
    try {
      final snap = await FirebaseFirestore.instance
          .collection(CollectionName.withDrawHistory)
          .where('driverId', isEqualTo: driverId)
          .orderBy('createdDate', descending: true)
          .get();
      for (final doc in snap.docs) {
        list.add(WithdrawModel.fromJson(doc.data()));
      }
    } catch (e) {
      developer
          .log("Error fetching withdraw requests for driver $driverId: $e");
    }
    return list;
  }

  static Future<List<WithdrawModel>> getPayoutRequest(
      {String status = "All",
      required String type,
      DateTimeRange? dateTimeRange}) async {
    List<WithdrawModel> payoutRequestList = [];
    try {
      CollectionReference collection =
          FirebaseFirestore.instance.collection(CollectionName.withDrawHistory);
      Query query = collection;

      if (dateTimeRange != null) {
        query = query
            .where('createdDate', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdDate', isLessThanOrEqualTo: dateTimeRange.end);
      }

      if (status != "All") {
        query = query.where('paymentStatus', isEqualTo: status);
      }

      if (type == "Driver") {
        query = query.where('type', isEqualTo: 'driver');
      } else if (type == "Restaurant") {
        query = query.where('type', isEqualTo: 'restaurant');
      }

      QuerySnapshot querySnapshot = await query.get();

      for (var element in querySnapshot.docs) {
        WithdrawModel payoutRequest =
            WithdrawModel.fromJson(element.data() as Map<String, dynamic>);
        payoutRequestList.add(payoutRequest);
      }
    } catch (error) {
      developer.log("getPayoutRequest Error: $error");
    }
    return payoutRequestList;
  }

  static Future<bool> updatePayoutRequest(
      WithdrawModel payoutRequestModel) async {
    try {
      if (payoutRequestModel.id == null || payoutRequestModel.id!.isEmpty)
        return false;
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('updateWithdrawalStatus')
          .call(<String, dynamic>{
        'withdrawalId': payoutRequestModel.id,
        'paymentStatus': payoutRequestModel.paymentStatus,
        'adminNote': payoutRequestModel.adminNote ?? '',
        'paymentId': payoutRequestModel.paymentId ?? '',
      });
      if (result.data is! Map || result.data['updated'] != true) return false;
      ShowToastDialog.successToast("Payout request submitted.".tr);
      return true;
    } catch (error, stack) {
      developer.log('Payout status update failed',
          error: error, stackTrace: stack);
      return false;
    }
  }

  static Future<List<CategoryModel>> getCategory() async {
    List<CategoryModel> categoryModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.category)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          categoryModel.add(CategoryModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("getCategory Error: $e");
    }
    return categoryModel;
  }

  static Future<List<SubCategoryModel>?>
      getSubCategoryListWithoutCategoryId() async {
    List<SubCategoryModel> subCateGoryList = <SubCategoryModel>[];
    try {
      final querySnapshot =
          await fireStore.collection(CollectionName.subCategory).get();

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

  static Future<CategoryModel?> getCategoryByCategoryID(String id) async {
    CategoryModel? categoryModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.category)
          .doc(id)
          .get();
      if (value.exists) {
        categoryModel = CategoryModel.fromJson(value.data()!);
      }
    } catch (e) {
      developer.log("getCategoryByCategoryID Error: $e");
    }
    return categoryModel;
  }

  static Future<List<SubCategoryModel>> getSubCategory() async {
    List<SubCategoryModel> subCategoryModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.subCategory)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          subCategoryModel.add(SubCategoryModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("getSubCategory Error: $e");
    }
    return subCategoryModel;
  }

  static Future<bool> addSubCategory(SubCategoryModel subCategoryModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.subCategory)
          .doc(subCategoryModel.id)
          .set(subCategoryModel.toJson());

      ShowToastDialog.successToast("Subcategory saved.".tr);
      return true;
    } catch (e) {
      developer.log("addSubCategory Error: $e");
      return false;
    }
  }

  static Future<List<SubCategoryModel>?> getSubCategoryList(
      String? categoryId) async {
    List<SubCategoryModel> subCategoryList = [];
    try {
      var value = await fireStore
          .collection(CollectionName.subCategory)
          .where("categoryId", isEqualTo: categoryId)
          .get();

      for (var element in value.docs) {
        SubCategoryModel subCategoryModel =
            SubCategoryModel.fromJson(element.data());
        subCategoryList.add(subCategoryModel);
      }
    } catch (e) {
      developer.log("getSubCategoryList Error: $e");
    }
    return subCategoryList;
  }

  static Future<List<CouponModel>> getCoupon() async {
    List<CouponModel> couponModelList = [];
    try {
      var value = await fireStore
          .collection(CollectionName.coupon)
          .where('isVendorOffer', isEqualTo: false)
          .get();

      for (var element in value.docs) {
        CouponModel couponModel = CouponModel.fromJson(element.data());
        couponModelList.add(couponModel);
      }
    } catch (e) {
      developer.log("getCoupon Error: $e");
    }
    return couponModelList;
  }

  static Future<List<CouponModel>> getRestaurantOffer() async {
    List<CouponModel> couponModelList = [];
    try {
      var value = await fireStore
          .collection(CollectionName.coupon)
          .where('isVendorOffer', isEqualTo: true)
          .get();

      for (var element in value.docs) {
        CouponModel couponModel = CouponModel.fromJson(element.data());
        couponModelList.add(couponModel);
      }
    } catch (e) {
      developer.log("getRestaurantOffer Error: $e");
    }
    return couponModelList;
  }

  static Future<bool> addCoupon(CouponModel couponModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .set(couponModel.toJson());
      return true;
    } catch (e) {
      developer.log("addCoupon Error: $e");
      return false;
    }
  }

  static Future<bool> addRestaurantOffer(CouponModel couponModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .set(couponModel.toJson());
      return true;
    } catch (e) {
      developer.log("addRestaurantOffer Error: $e");
      return false;
    }
  }

  static Future<bool> updateCoupon(CouponModel couponModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .update(couponModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateCoupon Error: $e");
      return false;
    }
  }

  static Future<bool> updateRestaurantOffer(CouponModel couponModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.coupon)
          .doc(couponModel.id)
          .update(couponModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateRestaurantOffer Error: $e");
      return false;
    }
  }

  static Future<bool> updateDocument(DocumentsModel documentModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.documents)
          .doc(documentModel.id)
          .update(documentModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateDocument Error: $e");
      return false;
    }
  }

  /// Wallet mutations must use the idempotent server-side adminCreditWallet callable.
  static Future<bool?> updateDriverWallet(
      {required String amount, required String userId}) async {
    developer.log(
        'Direct driver wallet updates are disabled; use adminCreditWallet.');
    return false;
  }

  static Future<bool?> updateOwnerWallet(
      {required String amount, required String userId}) async {
    developer.log(
        'Direct owner wallet updates are disabled; use adminCreditWallet.');
    return false;
  }

  static Future<bool?> updateUserWallet(
      {required String amount, required String userId}) async {
    developer.log(
        'Direct customer wallet updates are disabled; use an authorized wallet callable.');
    return false;
  }

  static Future<bool> updateUsers(UserModel userModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.customer)
          .doc(userModel.id)
          .update(userModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateUsers Error: $e");
      return false;
    }
  }

  static Future<bool> updateOwner(OwnerModel ownerModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.owner)
          .doc(ownerModel.id)
          .set(ownerModel.toJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      developer.log("updateOwners Error: $e");
      return false;
    }
  }

  static Future<bool> updateItems(ProductModel productModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.product)
          .doc(productModel.id)
          .update(productModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateItems Error: $e");
      return false;
    }
  }

  static Future<bool> updateCategory(CategoryModel map) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.category)
          .doc(map.id)
          .update(map.toJson());
      return true;
    } catch (e) {
      developer.log("updateCategory Error: $e");
      return false;
    }
  }

  static Future<bool> addBanner(BannerModel bannerModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.banner)
          .doc(bannerModel.id)
          .set(bannerModel.toJson());
      return true;
    } catch (e) {
      developer.log("addBanner Error: $e");
      return false;
    }
  }

  static Future<bool> updateBanner(BannerModel bannerModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.banner)
          .doc(bannerModel.id)
          .update(bannerModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateBanner Error: $e");
      return false;
    }
  }

  static Future<List<VendorModel>> getRestaurants(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      DateTimeRange? dateTimeRange) async {
    List<VendorModel> restaurantList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collectionRef = FirebaseFirestore.instance
          .collection(CollectionName.vendors)
          .orderBy('createdAt', descending: true);

      Query query = collectionRef;

      if (searchQuery.trim().isNotEmpty) {
        final queryLower = searchQuery.trim().toLowerCase();
        query = query.where('searchKeywords', arrayContains: queryLower);
      }

      if (dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      if (pageNumber > 1) {
        final previousDocs =
            await query.limit(pageSize * (pageNumber - 1)).get();
        if (previousDocs.docs.isNotEmpty) {
          lastDocument = previousDocs.docs.last;
        }
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final snapshot = await query.limit(pageSize).get();

      for (var doc in snapshot.docs) {
        restaurantList.add(
          VendorModel.fromJson(doc.data() as Map<String, dynamic>),
        );
      }
    } catch (e) {
      developer.log("getRestaurants Error: $e");
    }

    return restaurantList;
  }

  static Future<List<OwnerModel>> getOwner(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      DateTimeRange? dateTimeRange) async {
    List<OwnerModel> ownerList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collection =
          FirebaseFirestore.instance.collection(CollectionName.owner);
      final queryLower = searchQuery.trim().toLowerCase();

      Query<Map<String, dynamic>> query;

      if (queryLower.isNotEmpty) {
        if (searchType == "email") {
          query = collection
              .where("searchEmailKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "slug") {
          query = collection
              .where("searchNameKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "phoneNumber") {
          query = collection
              .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
              .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff")
              .orderBy('createdAt', descending: true);
        } else {
          query = collection.orderBy('createdAt', descending: true);
        }
      } else {
        query = collection.orderBy('createdAt', descending: true);
      }

      // Pagination
      if (pageNumber > 1) {
        final previousDocs =
            await query.limit(pageSize * (pageNumber - 1)).get();
        if (previousDocs.docs.isNotEmpty) {
          lastDocument = previousDocs.docs.last;
        }
      }

      final finalQuery =
          lastDocument != null ? query.startAfterDocument(lastDocument) : query;

      final result = await finalQuery.limit(pageSize).get();

      ownerList =
          result.docs.map((doc) => OwnerModel.fromJson(doc.data())).toList();
    } catch (error) {
      log("get Owners  error: $error");
    }

    return ownerList;
  }

  static Future<bool> updateNewRestaurant(VendorModel restaurantModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.vendors)
          .doc(restaurantModel.id)
          .update(restaurantModel.toJson());
      return true;
    } catch (e) {
      developer.log("updateRestaurant Error: $e");
      return false;
    }
  }

  static Future<List<BannerModel>> getBanner() async {
    List<BannerModel> bannerModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.banner)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          bannerModel.add(BannerModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("getBanner Error: $e");
    }
    return bannerModel;
  }

  static Future<bool> addCancellingReason(List<String> reasonList) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("cancelling_reason")
          .set({"reasons": reasonList});
      ShowToastDialog.successToast("Cancellation reason saved.".tr);
      return true;
    } catch (e) {
      developer.log("addCancellingReason Error: $e");
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> addDriverCancellingReason(List<String> reasonList) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("driver_reject_reason")
          .set({"reasons": reasonList});
      ShowToastDialog.successToast("Driver Cancelling Reason Saved...!".tr);
      return true;
    } catch (e) {
      developer.log("addDriverCancellingReason Error: $e");
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> addItemTags(List<String> tags) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("item_tags")
          .set({"tags": tags});
      ShowToastDialog.successToast("Item Tag Saved...!".tr);
      return true;
    } catch (e) {
      developer.log("addItemTags Error: $e");
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<List<String>> getCancellingReason() async {
    List<String> reasonList = [];
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("cancelling_reason")
          .get();
      if (value.exists) {
        List<dynamic> data = value.data()?["reasons"] ?? [];
        reasonList.addAll(data.map((e) => e.toString()));
      }
    } catch (e) {
      developer.log("getCancellingReason Error: $e");
    }
    return reasonList;
  }

  static Future<List<String>> getDriverCancellingReason() async {
    final List<String> reasonList = [];
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("driver_reject_reason")
          .get();
      if (value.exists) {
        final List<dynamic> data = value.data()?["reasons"] ?? [];
        reasonList.addAll(data.map((element) => element.toString()));
      }
    } catch (e) {
      developer.log('Error fetching driver cancelling reasons: $e');
    }
    return reasonList;
  }

  static Future<List<String>> getItemTags() async {
    final List<String> tagsList = [];
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("item_tags")
          .get();
      if (value.exists) {
        final List<dynamic> data = value.data()?["tags"] ?? [];
        tagsList.addAll(data.map((element) => element.toString()));
      }
    } catch (e) {
      developer.log('Error fetching item tags: $e');
    }
    return tagsList;
  }

  static Future<List<TaxModel>> getTax() async {
    List<TaxModel> taxList = [];
    try {
      var value = await fireStore.collection(CollectionName.countryTax).get();
      for (var element in value.docs) {
        taxList.add(TaxModel.fromJson(element.data()));
      }
    } catch (e) {
      developer.log('Error fetching tax: $e');
    }
    return taxList;
  }

  static Future<bool> addTax(TaxModel taxModel) async {
    try {
      await fireStore
          .collection(CollectionName.countryTax)
          .doc(taxModel.id)
          .set(taxModel.toJson());
      return true;
    } catch (e) {
      developer.log('Error adding tax: $e');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> updateTax(TaxModel taxModel) async {
    try {
      await fireStore
          .collection(CollectionName.countryTax)
          .doc(taxModel.id)
          .update(taxModel.toJson());
      return true;
    } catch (e) {
      developer.log('Error updating tax: $e');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> addCategory(CategoryModel categoryModel) async {
    try {
      await fireStore
          .collection(CollectionName.category)
          .doc(categoryModel.id)
          .set(categoryModel.toJson());

      ShowToastDialog.successToast("Category Saved...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in addCategory: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<List<OrderModel>> getRecentBooking({String? status}) async {
    List<OrderModel> bookingModelList = [];
    try {
      var querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .orderBy('createdAt', descending: true)
          .get();

      bookingModelList =
          querySnapshot.docs.map((e) => OrderModel.fromJson(e.data())).toList();
    } catch (error) {
      developer.log('Error in getRecentBooking: $error');
    }
    return bookingModelList;
  }

  static Future<List<OrderModel>> getCompletedOrder(String restaurantId) async {
    List<OrderModel> bookingModelList = [];
    try {
      var querySnapshot = await fireStore
          .collection(CollectionName.orders)
          .where('vendorId', isEqualTo: restaurantId)
          .where(_legacyOrderStatusFilter('order_complete'))
          .orderBy('createdAt', descending: true)
          .get();

      bookingModelList =
          querySnapshot.docs.map((e) => OrderModel.fromJson(e.data())).toList();
    } catch (error) {
      developer.log('Error in getCompletedOrder: $error');
    }
    return bookingModelList;
  }

  static Future<List<CuisineModel>> getCuisineList() async {
    List<CuisineModel> cuisineList = [];
    try {
      var snapshot = await fireStore
          .collection(CollectionName.cuisine)
          .where("active", isEqualTo: true)
          .get();

      cuisineList =
          snapshot.docs.map((e) => CuisineModel.fromJson(e.data())).toList();
    } catch (error) {
      developer.log('Error in getCuisineList: $error');
    }
    return cuisineList;
  }

  static Future<List<OwnerModel>> getFreeOwnerList() async {
    try {
      final snapshot = await fireStore
          .collection(CollectionName.owner)
          .where('active', isEqualTo: true)
          .get();

      return snapshot.docs.map((e) => OwnerModel.fromJson(e.data())).toList();
    } catch (e, st) {
      developer.log('======================>Error in getFreeOwnerList',
          error: e, stackTrace: st);
      return [];
    }
  }

  static Future<bool> addCuisine(CuisineModel cuisineModel) async {
    try {
      await fireStore
          .collection(CollectionName.cuisine)
          .doc(cuisineModel.id)
          .set(cuisineModel.toJson());

      ShowToastDialog.successToast("Cuisine Saved...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in addCuisine: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<List<CuisineModel>> getAllCuisine() async {
    List<CuisineModel> cuisineModelList = [];
    try {
      var snap = await FirebaseFirestore.instance
          .collection(CollectionName.cuisine)
          .get();

      cuisineModelList =
          snap.docs.map((doc) => CuisineModel.fromJson(doc.data())).toList();
    } catch (error) {
      developer.log('Error in getAllCuisine: $error');
    }
    return cuisineModelList;
  }

  static Future<bool> updateCuisine(CuisineModel cuisineModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.cuisine)
          .doc(cuisineModel.id)
          .update(cuisineModel.toJson());
      return true;
    } catch (error) {
      developer.log('Error in updateCuisine: $error');
      return false;
    }
  }

  static Future<List<VendorModel>> getAllRestaurant() async {
    List<VendorModel> restaurantList = [];
    try {
      var snap = await FirebaseFirestore.instance
          .collection(CollectionName.vendors)
          .get();

      restaurantList =
          snap.docs.map((doc) => VendorModel.fromJson(doc.data())).toList();
    } catch (error) {
      developer.log('Error in getAllRestaurant: $error');
    }
    return restaurantList;
  }

  static Future<bool> addProduct(ProductModel productModel) async {
    try {
      await fireStore
          .collection(CollectionName.product)
          .doc(productModel.id)
          .set(productModel.toJson());
      ShowToastDialog.successToast("Item Saved...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in addProduct: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> addAdminProduct(ProductModel productModel) async {
    try {
      await fireStore
          .collection(CollectionName.adminProduct)
          .doc(productModel.id)
          .set(productModel.toJson());
      ShowToastDialog.successToast("Product Saved...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in add admin Product: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> updateProduct(ProductModel productModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.product)
          .doc(productModel.id)
          .update(productModel.toJson());
      ShowToastDialog.successToast("Item Updated...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in updateProduct: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<bool> updateAdminProduct(ProductModel productModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.adminProduct)
          .doc(productModel.id)
          .update(productModel.toJson());
      ShowToastDialog.successToast("Product Updated...!".tr);
      return true;
    } catch (error) {
      developer.log('Error in update admin Product: $error');
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
      return false;
    }
  }

  static Future<List<OrderModel>> getAllOrderByDriver(
      String? status, String? driverId) async {
    try {
      final collection = fireStore.collection(CollectionName.orders);
      Query query = collection.where('driverId', isEqualTo: driverId);

      if (status != null && status != 'All') {
        query = query.where(_legacyOrderStatusFilter(status));
      }

      final querySnapshot =
          await query.orderBy('createdAt', descending: true).get();
      return querySnapshot.docs
          .map((doc) => OrderModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (error) {
      developer.log('Error in getAllOrderByDriver: $error');
      return [];
    }
  }

  static Future<bool> addWalletTransaction(
      WalletTransactionModel walletTransactionModel) async {
    developer.log(
        'Direct wallet ledger writes are disabled; use an authorized wallet callable.');
    return false;
  }

  static Future<List<WalletTransactionModel>> getWalletTransactionByUserId(
      {required String userId, required String type}) async {
    List<WalletTransactionModel> transactionList = [];
    await FirebaseFirestore.instance
        .collection(CollectionName.walletTransaction)
        .where('userId', isEqualTo: userId)
        .where('type', isEqualTo: type)
        .orderBy('createdDate', descending: true)
        .get()
        .then((value) {
      transactionList = value.docs
          .map((e) => WalletTransactionModel.fromJson(e.data()))
          .toList();
    });
    return transactionList;
  }

  static Future<List<BankDetailsModel>> getBankDetailsByUserId(
      String driverId) async {
    List<BankDetailsModel> bankDetailsList = [];
    try {
      final snapshot = await fireStore
          .collection(CollectionName.bankDetails)
          .where('driverId', isEqualTo: driverId)
          .get();

      bankDetailsList = snapshot.docs
          .map((doc) {
            try {
              return BankDetailsModel.fromJson(doc.data());
            } catch (e) {
              developer.log('Error parsing BankDetailsModel: $e');
              return null;
            }
          })
          .whereType<BankDetailsModel>()
          .toList();
    } catch (error) {
      developer.log('Error in getBankDetailsByUserId: $error');
    }
    return bankDetailsList;
  }

  static Future<List<VendorModel>> getVendorListByOwnerId(
      String ownerId) async {
    List<VendorModel> vendorList = [];
    await FirebaseFirestore.instance
        .collection(
            CollectionName.vendors) // use your actual restaurant collection
        .where("ownerId", isEqualTo: ownerId)
        .get()
        .then((value) {
      vendorList =
          value.docs.map((e) => VendorModel.fromJson(e.data())).toList();
    });
    return vendorList;
  }

  static Future<bool> addOnboardingScreen(
      OnboardingScreenModel onboardingModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.onboardingScreen)
          .doc(onboardingModel.id)
          .set(onboardingModel.toJson());
      return true;
    } catch (e) {
      developer.log("Error in add onboarding: $e");
      return false;
    }
  }

  static Future<bool> updateOnboardingScreen(
      OnboardingScreenModel onboardingModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.onboardingScreen)
          .doc(onboardingModel.id)
          .update(onboardingModel.toJson());
      return true;
    } catch (e) {
      developer.log("Error in update onboarding: $e");
      return false;
    }
  }

  static Future<List<OnboardingScreenModel>> getOnboardingScreen() async {
    List<OnboardingScreenModel> onboardingModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.onboardingScreen)
          .orderBy("createdAt", descending: true)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          onboardingModel.add(OnboardingScreenModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("Error in getOnboarding: $e");
    }
    return onboardingModel;
  }

  static Future<List<PushNotificationModel>> getNotificationScreen() async {
    List<PushNotificationModel> notificationModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.notificationFromAdmin)
          .orderBy("createdAt", descending: true)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          notificationModel.add(PushNotificationModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("Error in notification: $e");
    }
    return notificationModel;
  }

  static Future<bool> addNotificationScreen(
      PushNotificationModel notificationModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.notificationFromAdmin)
          .doc(notificationModel.id)
          .set(notificationModel.toJson());
      return true;
    } catch (e) {
      developer.log("Error in add notification: $e");
      return false;
    }
  }

  static Future<bool> setSMTPSettings(SMTPSettingModel smtpSettingModel) async {
    ShowToastDialog.errorToast(
      "Email delivery credentials are server-managed and cannot be saved from this browser."
          .tr,
    );
    return false;
  }

  static Future<SMTPSettingModel?> getSMTPSettings() async {
    // Never fetch SMTP credentials into the Admin Panel browser.
    return null;
  }

  static Future<bool> setPlatFormFeeSettings(
      PlatFormFeeSettingModel platFormFeeModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("platform_fee_settings")
          .set(platFormFeeModel.toJson());
      return true;
    } catch (error) {
      log('Error setting platFormFee Setting: $error');
      return false;
    }
  }

  static Future<PlatFormFeeSettingModel?> getPlatFormFeeSettings() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("platform_fee_settings")
          .get();
      if (doc.exists && doc.data() != null) {
        return PlatFormFeeSettingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (error) {
      log("Failed to get AI Settings: $error");
      return null;
    }
  }

  static Future<bool> setRewardSetting(
      RewardSettingModel rewardSettingModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("reward_setting")
          .set(rewardSettingModel.toJson());
      return true;
    } catch (error) {
      log('Error setting Reward Setting: $error');
      return false;
    }
  }

  static Future<RewardSettingModel?> getRewardSetting() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("reward_setting")
          .get();
      if (doc.exists && doc.data() != null) {
        return RewardSettingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (error) {
      log("Failed to get Reward Setting: $error");
      return null;
    }
  }

  static Future<bool> setBatchingSetting(
      BatchingSettingModel batchingSettingModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("batching_setting")
          .set(batchingSettingModel.toJson());
      return true;
    } catch (error) {
      log('Error setting Batching Setting: $error');
      return false;
    }
  }

  static Future<BatchingSettingModel?> getBatchingSetting() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("batching_setting")
          .get();
      if (doc.exists && doc.data() != null) {
        return BatchingSettingModel.fromJson(doc.data()!);
      }
      return null;
    } catch (error) {
      log("Failed to get Batching Setting: $error");
      return null;
    }
  }

  static Future<bool> setAiSettings(AISettingModel aiSettingModel) async {
    // A provider API key must never be persisted from this browser client.
    ShowToastDialog.errorToast(
      "AI generation is unavailable until a trusted server integration is configured."
          .tr,
    );
    return false;
  }

  static Future<AISettingModel?> getAiSettings() async {
    // Do not fetch AI provider credentials into the Admin Panel browser.
    return null;
  }

  static Future<List<EmailTemplateModel>> getEmailTemplate() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection(CollectionName.emailTemplate)
          .get();
      return snap.docs
          .map((doc) => EmailTemplateModel.fromJson(doc.data()))
          .toList();
    } catch (error) {
      log('Error fetching Email Template: $error');
      return [];
    }
  }

  static Future<bool> updateEmailTemplate(
      EmailTemplateModel templateModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.emailTemplate)
          .doc(templateModel.id)
          .update(templateModel.toJson());
      return true;
    } catch (error) {
      log('Error updating Email Template: $error');
      return false;
    }
  }

  static Future<bool?> setNotification(
      NotificationModel notificationModel) async {
    try {
      await fireStore
          .collection(CollectionName.notification)
          .doc(notificationModel.id)
          .set(notificationModel.toJson());
      return true;
    } catch (e, stack) {
      developer.log('Error setting notification: $e',
          error: e, stackTrace: stack);
      return false;
    }
  }

  static Future<bool> addZones(ZoneModel zoneModel) {
    return FirebaseFirestore.instance
        .collection(CollectionName.zones)
        .doc(zoneModel.id)
        .set(zoneModel.toJson())
        .then(
      (value) {
        return true;
      },
    ).catchError((error) {
      return false;
    });
  }

  static Future<bool> updateZone(ZoneModel zoneModel) {
    return FirebaseFirestore.instance
        .collection(CollectionName.zones)
        .doc(zoneModel.id)
        .update(zoneModel.toJson())
        .then(
      (value) {
        return true;
      },
    ).catchError((error) {
      return false;
    });
  }

  static Future<List<ZoneModel>?> getZones() async {
    List<ZoneModel> zoneList = [];
    try {
      final snapshot = await fireStore.collection(CollectionName.zones).get();
      for (var doc in snapshot.docs) {
        zoneList.add(ZoneModel.fromJson(doc.data()));
      }
    } catch (error) {
      log(error.toString());
    }
    return zoneList;
  }

  static Future<ZoneModel?> getZoneByZoneId(String bookingId) async {
    ZoneModel? zoneModel;
    try {
      final doc = await FirebaseFirestore.instance
          .collection(CollectionName.zones)
          .doc(bookingId)
          .get();
      if (doc.exists) {
        zoneModel = ZoneModel.fromJson(doc.data()!);
      } else {
        zoneModel = ZoneModel();
      }
    } catch (error) {
      return null;
    }
    return zoneModel;
  }

  static Future<bool> updateHelpSupport(HelpReasonModel updatedReason) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("help_support");
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        List reasons = snapshot.data()?['reasons'] ?? [];
        final updatedList = reasons.map((r) {
          if (r['title'] == updatedReason.title) {
            return updatedReason.toJson();
          }
          return r;
        }).toList();
        await docRef.set({"reasons": updatedList});
        return true;
      } else {
        return false;
      }
    } catch (e) {
      developer.log("updateHelpSupport Error: $e");
      return false;
    }
  }

  static Future<List<HelpReasonModel>> getHelpReason() async {
    List<HelpReasonModel> reasonList = [];
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("help_support")
          .get();
      if (value.exists) {
        List<dynamic> data = value.data()?["reasons"] ?? [];
        for (var e in data) {
          reasonList.add(HelpReasonModel.fromJson(e));
        }
      }
    } catch (e) {
      developer.log("getHelpReason Error: $e");
    }
    return reasonList;
  }

  static Future<bool> addHelpReason(List<HelpReasonModel> reasonList) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.settings)
          .doc("help_support")
          .set({"reasons": reasonList.map((e) => e.toJson()).toList()});
      return true;
    } catch (e) {
      developer.log("add Help Reason Error: $e");
      return false;
    }
  }

  static Future<bool> updateEmployee(EmployeeModel employee) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .doc(employee.id)
          .set(employee.toJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      developer.log("update employee Error: $e");
      return false;
    }
  }

  static Future<bool> addRole(RolePermissionModel permissionModel) async {
    try {
      await fireStore
          .collection(CollectionName.rolePermissions)
          .doc(permissionModel.id)
          .set(permissionModel.toJson(), SetOptions(merge: true));
      return true;
    } catch (e) {
      developer.log('Error adding tax: $e');
      return false;
    }
  }

  static Future<List<RolePermissionModel>> getRole() async {
    List<RolePermissionModel> permissionModel = [];
    try {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection(CollectionName.rolePermissions)
          .where("isEdit", isEqualTo: true)
          .get();
      for (var document in snap.docs) {
        Map<String, dynamic>? data = document.data() as Map<String, dynamic>?;
        if (data != null) {
          permissionModel.add(RolePermissionModel.fromJson(data));
        }
      }
    } catch (e) {
      developer.log("getBanner Error: $e");
    }
    return permissionModel;
  }

  static Future<EmployeeModel?> getAllEmployee() async {
    EmployeeModel? employeeModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .doc(FireStoreUtils.getCurrentUid())
          .get();
      if (value.exists) {
        Constant.employeeModel = EmployeeModel.fromJson(value.data()!);
        employeeModel = EmployeeModel.fromJson(value.data()!);
      }
    } catch (e, stack) {
      developer.log("Failed to fetch admin data", error: e, stackTrace: stack);
    }
    return employeeModel;
  }

  static Future<int> countEmployees() async {
    final Query<Map<String, dynamic>> userList = FirebaseFirestore.instance
        .collection(CollectionName.admin)
        .where('roleId', isNotEqualTo: Constant.adminRoleId);
    AggregateQuerySnapshot query = await userList.count().get();
    Constant.employeesLength = query.count ?? 0;
    return query.count ?? 0;
  }

  static Future<bool> addEmployee(EmployeeModel employee) async {
    bool isUpdate = false;
    try {
      await fireStore
          .collection(CollectionName.admin)
          .doc(employee.id)
          .set(employee.toJson());
      isUpdate = true;
    } catch (e, stack) {
      developer.log("Failed to add employee", error: e, stackTrace: stack);
    }
    return isUpdate;
  }

  static Future<EmployeeModel?> getEmployeeByEmployeeId(
      String employeeId) async {
    EmployeeModel? employeeModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .doc(employeeId)
          .get();
      if (value.exists) {
        employeeModel = EmployeeModel.fromJson(value.data()!);
      } else {
        employeeModel = EmployeeModel(firstName: "Unknown Employee");
      }
    } catch (e, stack) {
      developer.log("Error fetching Employee by id",
          error: e, stackTrace: stack);
    }
    return employeeModel;
  }

  static Future<RolePermissionModel?> getRoleByRoleId(String employeeId) async {
    RolePermissionModel? employeeModel;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.rolePermissions)
          .doc(employeeId)
          .get();
      if (value.exists) {
        employeeModel = RolePermissionModel.fromJson(value.data()!);
      } else {
        employeeModel = RolePermissionModel();
      }
    } catch (e, stack) {
      developer.log("Error fetching Employee by id",
          error: e, stackTrace: stack);
    }
    return employeeModel;
  }

  static Future<List<EmployeeModel>> getEmployees(
      int pageNumber,
      int pageSize,
      String searchQuery,
      String searchType,
      DateTimeRange? dateTimeRange) async {
    List<EmployeeModel> userList = [];
    DocumentSnapshot? lastDocument;

    try {
      final collection = FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .where('roleId', isNotEqualTo: Constant.adminRoleId);
      final queryLower = searchQuery.trim().toLowerCase();

      Query<Map<String, dynamic>> query;

      if (queryLower.isNotEmpty) {
        if (searchType == "email") {
          query = collection
              .where("searchEmailKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "slug") {
          query = collection
              .where("searchNameKeywords", arrayContains: queryLower)
              .orderBy('createdAt', descending: true);
        } else if (searchType == "phoneNumber") {
          query = collection
              .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
              .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff")
              .orderBy('createdAt', descending: true);
        } else {
          query = collection.orderBy('createdAt', descending: true);
        }
      } else {
        query = collection.orderBy('createdAt', descending: true);
      }

      // Pagination
      if (pageNumber > 1) {
        final previousDocs =
            await query.limit(pageSize * (pageNumber - 1)).get();
        if (previousDocs.docs.isNotEmpty) {
          lastDocument = previousDocs.docs.last;
        }
      }

      final finalQuery =
          lastDocument != null ? query.startAfterDocument(lastDocument) : query;

      final result = await finalQuery.limit(pageSize).get();

      userList =
          result.docs.map((doc) => EmployeeModel.fromJson(doc.data())).toList();
    } catch (error) {
      log("get Employee error: $error");
    }

    return userList;
  }

  static Future<int> countSearchEmployee(
      String searchQuery, String searchType) async {
    final queryLower = searchQuery.trim().toLowerCase();

    Query<Map<String, dynamic>> userList;

    if (searchType == "email") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .where("searchEmailKeywords", arrayContains: queryLower);
    } else if (searchType == "slug") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .where("searchNameKeywords", arrayContains: queryLower);
    } else if (searchType == "phoneNumber") {
      userList = FirebaseFirestore.instance
          .collection(CollectionName.admin)
          .where("phoneNumber", isGreaterThanOrEqualTo: queryLower)
          .where("phoneNumber", isLessThanOrEqualTo: "$queryLower\uf8ff");
    } else {
      userList = FirebaseFirestore.instance.collection(CollectionName.admin);
    }

    final AggregateQuerySnapshot query = await userList.count().get();
    Constant.employeesLength = query.count ?? 0;

    return query.count ?? 0;
  }

  static Future<bool> updateTicket(HelpSupportModel helpSupportModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.helpSupportChat)
          .doc(helpSupportModel.id)
          .update(helpSupportModel.toJson());
      ShowToastDialog.successToast("Ticket Update successful.".tr);
      return true;
    } catch (e) {
      developer.log("updateCoupon Error: $e");
      return false;
    }
  }

  static Future<HelpSupportModel?> getTicketByTicketId(String id) async {
    HelpSupportModel? support;

    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.helpSupportChat)
          .doc(id)
          .get();
      if (value.exists) {
        support = HelpSupportModel.fromJson(value.data()!);
      } else {
        log("No Ticket Found for $id");
      }
    } catch (e, stack) {
      developer.log("Error fetching Ticket by id", error: e, stackTrace: stack);
    }
    return support;
  }

  static Future<WithdrawModel?> getWithdrawRequestById(String id) async {
    WithdrawModel? withdraw;
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.withDrawHistory)
          .doc(id)
          .get();
      if (value.exists) {
        withdraw = WithdrawModel.fromJson(value.data()!);
      } else {
        log("No Withdraw Request Found for $id");
      }
    } catch (e, stack) {
      developer.log("Error fetching Withdraw Request  by id",
          error: e, stackTrace: stack);
    }
    return withdraw;
  }

  static Future<List<NotificationModel>> getNotificationList() async {
    List<NotificationModel> onboardingModel = [];
    try {
      await fireStore
          .collection(CollectionName.notification)
          .where('employeeId', isEqualTo: FireStoreUtils.getCurrentUid())
          .orderBy('createdAt', descending: true)
          .get()
          .then(
        (value) {
          log("Notification Count: ${value.docs.length}");
          for (var document in value.docs) {
            Map<String, dynamic>? data =
                document.data() as Map<String, dynamic>?;
            if (data != null) {
              onboardingModel.add(NotificationModel.fromJson(data));
              log("Notification: ${NotificationModel.fromJson(data).title}");
            }
          }
        },
      );
    } catch (e) {
      developer.log("Error in getOnboarding: $e");
    }
    return onboardingModel;
  }

  static Future<String?> adminCreditWallet({
    required String recipientId,
    required String recipientType,
    required int amountMinor,
    required String reason,
    required String idempotencyKey,
  }) async {
    try {
      final result = await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('adminCreditWallet')
          .call<Map<String, dynamic>>({
        'recipientId': recipientId,
        'recipientType': recipientType,
        'amountMinor': amountMinor,
        'reason': reason,
        'idempotencyKey': idempotencyKey,
      });
      final transactionId = result.data['transactionId'];
      return transactionId is String && transactionId.isNotEmpty
          ? transactionId
          : null;
    } catch (error, stack) {
      developer.log('Error crediting wallet through adminCreditWallet',
          error: error, stackTrace: stack);
      return null;
    }
  }

  static Future<bool?> setWalletTransaction(
      WalletTransactionModel walletTransactionModel) async {
    developer.log(
        'Direct wallet ledger writes are disabled; use an authorized wallet callable.');
    return false;
  }

  static Future<bool> assignOrderDriver(
      {required String orderId, required String driverId}) async {
    final safeOrderId = orderId.trim();
    final safeDriverId = driverId.trim();
    if (safeOrderId.isEmpty || safeDriverId.isEmpty) return false;

    try {
      await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('transitionOrder')
          .call(<String, dynamic>{
        'orderId': safeOrderId,
        'action': 'assign_driver',
        'driverId': safeDriverId,
        'idempotencyKey': Constant.getUuid(),
      });
      return true;
    } catch (error, stack) {
      developer.log('Error assigning order driver through transitionOrder',
          error: error, stackTrace: stack);
      return false;
    }
  }

  /// Admin order state changes other than assignment are deliberately not
  /// issued from the client. Restaurant, driver, and customer lifecycle actions
  /// must be performed by their owning actors through the callable flow.
  static Future<bool> updateOrder(OrderModel bookingModel) async {
    developer.log(
      'Admin direct order update skipped for ${bookingModel.id}; use an authorized lifecycle action.',
    );
    return false;
  }

  static Future<bool?> updateOwnerWalletDebited(
      {required String amount, required String ownerID}) async {
    bool isAdded = false;

    try {
      final ownerProfile = await getOwnerByOwnerId(ownerID);

      if (ownerProfile != null) {
        OwnerModel ownerModel = ownerProfile;

        double currentAmount =
            double.tryParse(ownerModel.walletAmount.toString()) ?? 0.0;
        double debitAmount = double.tryParse(amount) ?? 0.0;
        ownerModel.walletAmount = (currentAmount - debitAmount).toString();

        isAdded = await FireStoreUtils.updateOwner(ownerModel);
      }
    } catch (e, stack) {
      developer.log("Error in updateOwnerWalletDebited",
          error: e, stackTrace: stack);
      isAdded = false;
    }

    return isAdded;
  }

  static Future<bool> addSubscriptionPlan(
      SubscriptionPlanModel subscriptionModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
          .doc(subscriptionModel.id)
          .set(subscriptionModel.toJson());
      return true;
    } catch (e) {
      developer.log("Error in add Subscription plan: $e");
      return false;
    }
  }

  static Future<bool> updateSubscriptionPlan(
      SubscriptionPlanModel subscriptionModel) async {
    try {
      await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
          .doc(subscriptionModel.id)
          .update(subscriptionModel.toJson());
      return true;
    } catch (e) {
      developer.log("Error in update Subscription plan: $e");
      return false;
    }
  }

  static Future<List<SubscriptionPlanModel>> getSubscription() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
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

  static Future<void> disableSelfDeliveryInSubscriptions() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
          .where("isSelfDelivery", isEqualTo: true)
          .get();
      for (var doc in snapshot.docs) {
        SubscriptionPlanModel subscription =
            SubscriptionPlanModel.fromJson(doc.data() as Map<String, dynamic>);
        subscription.isSelfDelivery = false;
        await updateSubscriptionPlan(subscription);
      }
    } catch (e) {
      log("Error disabling self delivery in subscriptions: $e");
    }
  }

  static Future<void> disableAdminCommissionInSubscriptions() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection(CollectionName.subscriptionPlans)
          .where("isAdminCommissionDeduct", isEqualTo: true)
          .get();
      for (var doc in snapshot.docs) {
        SubscriptionPlanModel subscription =
            SubscriptionPlanModel.fromJson(doc.data() as Map<String, dynamic>);
        subscription.isAdminCommissionDeduct = false;
        await updateSubscriptionPlan(subscription);
      }
    } catch (e) {
      log("Error disabling Admin Commission in subscriptions: $e");
    }
  }

  /// Fetches every subscription-history entry for a single owner without
  /// date filtering. Used by the owner-detail view, which paginates the
  /// resulting list client-side (the per-owner history is small enough
  /// that one round-trip + in-memory paging is simpler than the cursor
  /// approach `getSubscriptionHistory` uses for the global view).
  static Future<List<SubscriptionHistoryModel>> getSubscriptionHistoryByOwnerId(
      String ownerId) async {
    final List<SubscriptionHistoryModel> list = [];
    try {
      final snap = await fireStore
          .collection(CollectionName.subscriptionHistory)
          .where('ownerId', isEqualTo: ownerId)
          .orderBy('createdAt', descending: true)
          .get();
      for (final doc in snap.docs) {
        list.add(SubscriptionHistoryModel.fromJson(doc.data()));
      }
    } catch (e) {
      log("Error fetching subscription history for owner $ownerId: $e");
    }
    return list;
  }

  static Future<List<SubscriptionHistoryModel>> getSubscriptionHistory(
      String ownerId,
      int pageNumber,
      int pageSize,
      DateTimeRange? dateTimeRange) async {
    List<SubscriptionHistoryModel> subscriptionHistoryList = [];
    try {
      if (ownerId == '' || ownerId == 'All') {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        }
      } else if (ownerId != 'All' && ownerId != '') {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('ownerId', isEqualTo: ownerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('ownerId', isEqualTo: ownerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('ownerId', isEqualTo: ownerId)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        }
      } else {
        DocumentSnapshot? lastDocument;
        if (pageNumber > 1) {
          var documents = await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize * (pageNumber - 1))
              .get();
          if (documents.docs.isNotEmpty) {
            lastDocument = documents.docs.last;
          }
        }
        if (lastDocument != null) {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .startAfterDocument(lastDocument)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        } else {
          await fireStore
              .collection(CollectionName.subscriptionHistory)
              .where('createdAt',
                  isGreaterThanOrEqualTo: dateTimeRange!.start,
                  isLessThanOrEqualTo: dateTimeRange.end)
              .orderBy('createdAt', descending: true)
              .limit(pageSize)
              .get()
              .then((value) {
            for (var element in value.docs) {
              SubscriptionHistoryModel subscriptionModel =
                  SubscriptionHistoryModel.fromJson(element.data());
              subscriptionHistoryList.add(subscriptionModel);
            }
          }).catchError((error) {
            log(error.toString());
          });
        }
      }
    } catch (error) {
      log(error.toString());
    }
    return subscriptionHistoryList;
  }

  static Future<int> countSubscriptionPlan(
      String? ownerId, DateTimeRange? dateTimeRange) async {
    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection(CollectionName.subscriptionHistory);

      if (dateTimeRange != null) {
        query = query.where('createdAt',
            isGreaterThanOrEqualTo: dateTimeRange.start,
            isLessThan: dateTimeRange.end);
      }
      if (ownerId != null && ownerId != '' && ownerId != 'All') {
        query = query.where('ownerId', isEqualTo: ownerId);
      }

      final result = await query.count().get();
      Constant.subscriptionHistoryLength = result.count ?? 0;
      log('The number of Subscription Plans: ${result.count}');
      return result.count ?? 0;
    } catch (error) {
      log('Error in countSubscriptionPlan: $error');
      return 0;
    }
  }

  static Future<List<SubscriptionHistoryModel>> dataForSubscriptionHistoryPdf(
    DateTimeRange? dateTimeRange,
    String ownerId,
    String selectTimeStatus,
  ) async {
    List<SubscriptionHistoryModel> subscriptionHistoryList = [];

    try {
      Query query = fireStore.collection(CollectionName.subscriptionHistory);

      if (ownerId != 'All') {
        query = query.where('ownerId', isEqualTo: ownerId);
      }

      if (selectTimeStatus != 'All' && dateTimeRange != null) {
        query = query
            .where('createdAt', isGreaterThanOrEqualTo: dateTimeRange.start)
            .where('createdAt', isLessThanOrEqualTo: dateTimeRange.end);
      }

      query = query.orderBy('createdAt', descending: true);
      QuerySnapshot querySnapshot = await query.get();
      for (var element in querySnapshot.docs) {
        SubscriptionHistoryModel subScriptionModel =
            SubscriptionHistoryModel.fromJson(
                element.data() as Map<String, dynamic>);
        subscriptionHistoryList.add(subScriptionModel);
      }
    } catch (error) {
      log('Error fetching PDF cab data: $error');
    }

    return subscriptionHistoryList;
  }

  static Future<List<DriverUserModel>?>
      getAvailableSelfDeliveryDriversByVendorId(String? vendorId) async {
    if (vendorId == null || vendorId.trim().isEmpty) return <DriverUserModel>[];
    try {
      final snapshot = await fireStore
          .collection(CollectionName.driver)
          .where('vendorId', isEqualTo: vendorId)
          .where('active', isEqualTo: true)
          .where('isVerified', isEqualTo: true)
          .where('isOnline', isEqualTo: true)
          .where('status', isEqualTo: 'free')
          .get();
      return snapshot.docs
          .map((doc) => DriverUserModel.fromJson(doc.data()))
          .toList();
    } catch (error, stack) {
      developer.log('Error loading available self-delivery drivers',
          error: error, stackTrace: stack);
      return <DriverUserModel>[];
    }
  }

  static Future<List<DriverUserModel>?> getDriverByVendorId(
      String? vendorId) async {
    List<DriverUserModel> driverList = <DriverUserModel>[];
    try {
      final querySnapshot = await fireStore
          .collection(CollectionName.driver)
          .where("vendorId", isEqualTo: vendorId)
          .where("isVerified", isEqualTo: true)
          .where("isOnline", isEqualTo: true)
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

  static Future<ZoneModel?> getZoneByZoneID(String zoneId) async {
    try {
      var value = await FirebaseFirestore.instance
          .collection(CollectionName.zones)
          .doc(zoneId)
          .get();
      if (value.exists) {
        return ZoneModel.fromJson(value.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
