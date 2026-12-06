import 'dart:developer' as developer;

import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/models/wallet_transaction_model.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class MyWalletController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxBool isTransferring = false.obs;
  final Rx<UserModel> userModel = UserModel().obs;
  final RxList<WalletTransactionModel> walletTransactionList =
      <WalletTransactionModel>[].obs;

  final TextEditingController transferRecipientController =
      TextEditingController();
  final TextEditingController transferAmountController =
      TextEditingController();
  final WalletService _walletService = WalletService();
  String? _pendingTransferFingerprint;
  String? _pendingTransferIdempotencyKey;

  @override
  void onInit() {
    super.onInit();
    loadWallet();
  }

  @override
  void onClose() {
    transferRecipientController.dispose();
    transferAmountController.dispose();
    super.onClose();
  }

  Future<void> loadWallet() async {
    isLoading.value = true;
    try {
      await getProfileData();
      await getWalletTransactions();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getWalletTransactions() async {
    if (FireStoreUtils.getCurrentUid() == null) {
      walletTransactionList.clear();
      return;
    }
    walletTransactionList
        .assignAll(await FireStoreUtils.getWalletTransaction());
  }

  Future<void> getProfileData() async {
    final uid = FireStoreUtils.getCurrentUid();
    if (uid == null) return;
    final user = await FireStoreUtils.getUserProfile(uid);
    if (user != null) userModel.value = user;
  }

  Future<bool> transferToCustomer() async {
    if (isTransferring.value) return false;
    final recipientId = transferRecipientController.text.trim();
    if (recipientId.isEmpty || recipientId == FireStoreUtils.getCurrentUid()) {
      ShowToastDialog.showToast("Enter a valid recipient account.".tr);
      return false;
    }

    isTransferring.value = true;
    ShowToastDialog.showLoader("Please wait..".tr);
    try {
      final fingerprint =
          '$recipientId:${transferAmountController.text.trim()}';
      if (_pendingTransferFingerprint != fingerprint) {
        _pendingTransferFingerprint = fingerprint;
        _pendingTransferIdempotencyKey = const Uuid().v4();
      }
      await _walletService.transfer(
        recipientId: recipientId,
        amount: transferAmountController.text,
        idempotencyKey: _pendingTransferIdempotencyKey!,
      );
      _pendingTransferFingerprint = null;
      _pendingTransferIdempotencyKey = null;
      transferRecipientController.clear();
      transferAmountController.clear();
      await loadWallet();
      ShowToastDialog.showToast("Wallet transfer completed.".tr);
      return true;
    } on FormatException catch (error) {
      ShowToastDialog.showToast(error.message);
      return false;
    } catch (error, stackTrace) {
      developer.log("Wallet transfer failed",
          error: error, stackTrace: stackTrace);
      ShowToastDialog.showToast(
        "Transfer could not be completed. Check your balance and try again.".tr,
      );
      return false;
    } finally {
      isTransferring.value = false;
      ShowToastDialog.closeLoader();
    }
  }
}
