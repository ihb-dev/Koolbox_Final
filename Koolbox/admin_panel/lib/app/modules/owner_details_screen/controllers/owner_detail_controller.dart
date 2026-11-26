// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/subscription_history_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../constant/constants.dart';
import '../../../constant/show_toast.dart';
import '../../../utils/fire_store_utils.dart';

class OwnerDetailController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  RxString title = "Owner Details".tr.obs;
  RxString transactionTitle = "Wallet Transaction".tr.obs;
  RxString restaurantTitle = "Restaurants".tr.obs;
  RxString subscriptionTitle = "Subscription History".tr.obs;

  /// Loader gates the profile / KPI / tabs section. Stays true until
  /// `getArgument()` finishes its parallel fetches in the finally block.
  RxBool isLoading = true.obs;

  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  RxList<VendorModel> restaurantList = <VendorModel>[].obs;
  Rx<TextEditingController> topUpAmountController = TextEditingController().obs;
  RxList<WalletTransactionModel> walletTransactionList = <WalletTransactionModel>[].obs;
  RxList<SubscriptionHistoryModel> subscriptionHistoryList = <SubscriptionHistoryModel>[].obs;

  /// Drives the section shown below the KPI tiles:
  ///   0 → Restaurants, 1 → Wallet Transactions, 2 → Subscription History.
  /// Updated when an admin taps one of the switcher tiles.
  RxInt selectedTabIndex = 0.obs;

  // Restaurant pagination
  var restaurantCurrentPage = 1.obs;
  var restaurantStartIndex = 1.obs;
  var restaurantEndIndex = 1.obs;
  var restaurantTotalPage = 1.obs;
  RxString restaurantTotalItemPerPage = '0'.obs;
  RxList<VendorModel> currentPageRestaurants = <VendorModel>[].obs;

  // Wallet pagination
  var walletCurrentPage = 1.obs;
  var walletStartIndex = 1.obs;
  var walletEndIndex = 1.obs;
  var walletTotalPage = 1.obs;
  RxString walletTotalItemPerPage = '0'.obs;
  RxList<WalletTransactionModel> currentPageWalletTransactions = <WalletTransactionModel>[].obs;

  // Subscription-history pagination (client-side — list size per owner is
  // small enough that one fetch + in-memory paging is simplest).
  var subscriptionCurrentPage = 1.obs;
  var subscriptionStartIndex = 1.obs;
  var subscriptionEndIndex = 1.obs;
  var subscriptionTotalPage = 1.obs;
  RxString subscriptionTotalItemPerPage = '0'.obs;
  RxList<SubscriptionHistoryModel> currentPageSubscriptionHistory = <SubscriptionHistoryModel>[].obs;

  @override
  void onInit() {
    walletTotalItemPerPage.value = Constant.numOfPageIemList.first;
    restaurantTotalItemPerPage.value = Constant.numOfPageIemList.first;
    subscriptionTotalItemPerPage.value = Constant.numOfPageIemList.first;
    // Loader stays visible until getArgument() finishes — it sets
    // isLoading=false in its finally block, so the view never flashes
    // empty profile fields before the owner data lands.
    isLoading.value = true;
    getArgument();
    super.onInit();
  }

  Future<void> getArgument() async {
    try {
      final String ownerId = Get.parameters['ownerId']!;

      // Step 1: load the owner profile first — both the restaurants list
      // and wallet transactions key off `ownerModel.value.id`.
      final OwnerModel? owner = await FireStoreUtils.getOwnerByOwnerId(ownerId);
      if (owner == null) {
        log("Owner $ownerId not found.");
        return;
      }
      ownerModel.value = owner;

      // Step 2: fan out the independent secondary fetches in parallel so
      // the loader lifts as soon as the slowest one finishes — rather
      // than waiting restaurants → wallet → subscriptions sequentially.
      await Future.wait<void>([
        getRestaurantsForOwner(),
        getWalletTransaction(),
        getSubscriptionHistory(),
      ]);
    } catch (e, stack) {
      log("Error fetching owner detail: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getRestaurantsForOwner() async {
    try {
      restaurantList.value = await FireStoreUtils.getVendorListByOwnerId(ownerModel.value.id ?? "");
      setRestaurantPagination(restaurantTotalItemPerPage.value);
    } catch (e) {
      log("Error fetching restaurants for owner: $e");
      ShowToastDialog.errorToast("Failed to fetch restaurants".tr);
    }
  }

  Future<void> getWalletTransaction() async {
    await FireStoreUtils.getWalletTransactionByUserId(
      type: "owner",
      userId: ownerModel.value.id.toString(),
    ).then((value) {
      walletTransactionList.value = value;
      setWalletPagination(walletTotalItemPerPage.value);
    }).catchError((error) {
      log("Error fetching wallet transactions: $error");
      ShowToastDialog.errorToast("Failed to fetch wallet transactions".tr);
    });
  }

  Future<void> getSubscriptionHistory() async {
    try {
      final list = await FireStoreUtils.getSubscriptionHistoryByOwnerId(
        ownerModel.value.id.toString(),
      );
      subscriptionHistoryList.value = list;
      setSubscriptionPagination(subscriptionTotalItemPerPage.value);
    } catch (e) {
      log("Error fetching subscription history: $e");
    }
  }

  Future<void> completeTopUp(String transactionId) async {
    final enteredAmount = double.tryParse(topUpAmountController.value.text.trim()) ?? 0;
    if (enteredAmount <= 0) {
      ShowToastDialog.errorToast("Please enter a valid amount.".tr);
      return;
    }
    Constant.waitingLoader();
    WalletTransactionModel walletTransactionModel = WalletTransactionModel(
      id: Constant.getUuid(),
      amount: topUpAmountController.value.text,
      createdDate: Timestamp.now(),
      userId: ownerModel.value.id,
      transactionId: transactionId,
      paymentType: "admin",
      note: "Wallet Top up by admin",
      type: "owner",
      isCredit: true,
    );
    await FireStoreUtils.addWalletTransaction(walletTransactionModel).then((value) {
      if (value == true) {
        FireStoreUtils.updateOwnerWallet(
          amount: topUpAmountController.value.text,
          userId: ownerModel.value.id.toString(),
        ).then((value) async {
          if (value == true) {
            Get.back();
            String formattedAmount = Constant.amountShow(amount: topUpAmountController.value.text);
            ShowToastDialog.successToast("$formattedAmount has been added to the wallet.".tr);
            ownerModel.value = (await FireStoreUtils.getOwnerByOwnerId(ownerModel.value.id.toString()))!;
            getWalletTransaction();
            Map<String, dynamic> payLoad = <String, dynamic>{
              'ownerId': ownerModel.value.id.toString(),
              'senderId': FireStoreUtils.getCurrentUid(),
              'type': 'wallet-topup',
              'userType': Constant.restaurant
            };
            if (ownerModel.value.fcmToken != null && ownerModel.value.fcmToken!.isNotEmpty) {
              await SendNotification.sendOneNotification(
                isSaveNotification: true,
                isNewOrder: false,
                token: ownerModel.value.fcmToken.toString(),
                title: "Wallet Top-Up Successful",
                body: "${Constant.amountShow(amount: topUpAmountController.value.text)} has been successfully added to your wallet by the Admin.",
                payload: payLoad,
              );
            }
            topUpAmountController.value.clear();
          } else {
            log("Failed to update wallet");
          }
        });
      }
    }).catchError((error) {
      ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
    });
  }

  // ---------------------------------------------------------------------
  //  Pagination helpers
  // ---------------------------------------------------------------------

  int pageRestaurantValue(String data) {
    if (data == 'All') return restaurantList.length;
    return int.parse(data);
  }

  Future<void> setRestaurantPagination(String page) async {
    restaurantTotalItemPerPage.value = page;
    final int itemPerPage = pageRestaurantValue(page);
    if (itemPerPage <= 0) {
      currentPageRestaurants.value = restaurantList.toList();
      restaurantTotalPage.value = 1;
      restaurantStartIndex.value = 0;
      restaurantEndIndex.value = restaurantList.length;
      return;
    }
    restaurantTotalPage.value = (restaurantList.length / itemPerPage).ceil();
    restaurantStartIndex.value = (restaurantCurrentPage.value - 1) * itemPerPage;
    restaurantEndIndex.value = (restaurantCurrentPage.value * itemPerPage) > restaurantList.length
        ? restaurantList.length
        : (restaurantCurrentPage.value * itemPerPage);
    if (restaurantEndIndex.value < restaurantStartIndex.value) {
      restaurantCurrentPage.value = 1;
      setRestaurantPagination(page);
    } else {
      currentPageRestaurants.value = restaurantList.sublist(restaurantStartIndex.value, restaurantEndIndex.value);
    }
  }

  int pageWalletValue(String data) {
    if (data == 'All') return walletTransactionList.length;
    return int.parse(data);
  }

  Future<void> setWalletPagination(String page) async {
    walletTotalItemPerPage.value = page;
    final int itemPerPage = pageWalletValue(page);
    if (itemPerPage <= 0) {
      currentPageWalletTransactions.value = walletTransactionList.toList();
      walletTotalPage.value = 1;
      walletStartIndex.value = 0;
      walletEndIndex.value = walletTransactionList.length;
      return;
    }
    walletTotalPage.value = (walletTransactionList.length / itemPerPage).ceil();
    walletStartIndex.value = (walletCurrentPage.value - 1) * itemPerPage;
    walletEndIndex.value = (walletCurrentPage.value * itemPerPage) > walletTransactionList.length
        ? walletTransactionList.length
        : (walletCurrentPage.value * itemPerPage);
    if (walletEndIndex.value < walletStartIndex.value) {
      walletCurrentPage.value = 1;
      setWalletPagination(page);
    } else {
      currentPageWalletTransactions.value = walletTransactionList.sublist(walletStartIndex.value, walletEndIndex.value);
    }
  }

  int pageSubscriptionValue(String data) {
    if (data == 'All') return subscriptionHistoryList.length;
    return int.parse(data);
  }

  Future<void> setSubscriptionPagination(String page) async {
    subscriptionTotalItemPerPage.value = page;
    final int itemPerPage = pageSubscriptionValue(page);
    if (itemPerPage <= 0) {
      currentPageSubscriptionHistory.value = subscriptionHistoryList.toList();
      subscriptionTotalPage.value = 1;
      subscriptionStartIndex.value = 0;
      subscriptionEndIndex.value = subscriptionHistoryList.length;
      return;
    }
    subscriptionTotalPage.value = (subscriptionHistoryList.length / itemPerPage).ceil();
    subscriptionStartIndex.value = (subscriptionCurrentPage.value - 1) * itemPerPage;
    subscriptionEndIndex.value = (subscriptionCurrentPage.value * itemPerPage) > subscriptionHistoryList.length
        ? subscriptionHistoryList.length
        : (subscriptionCurrentPage.value * itemPerPage);
    if (subscriptionEndIndex.value < subscriptionStartIndex.value) {
      subscriptionCurrentPage.value = 1;
      setSubscriptionPagination(page);
    } else {
      currentPageSubscriptionHistory.value =
          subscriptionHistoryList.sublist(subscriptionStartIndex.value, subscriptionEndIndex.value);
    }
  }
}
