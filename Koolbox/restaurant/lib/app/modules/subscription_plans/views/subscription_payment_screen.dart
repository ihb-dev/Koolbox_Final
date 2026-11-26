import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/app/modules/subscription_plans/controllers/subscription_plans_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class SubscriptionPaymentScreen extends StatelessWidget {
  final bool isFromProfile;

  const SubscriptionPaymentScreen({super.key, required this.isFromProfile});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: SubscriptionPlansController(),
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration:
                            BoxDecoration(color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite, borderRadius: BorderRadius.circular(50)),
                        child: SvgPicture.asset(
                          "assets/icons/ic_arrow_left.svg",
                          height: 22,
                          width: 22,
                          colorFilter: ColorFilter.mode(themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack, BlendMode.srcIn),
                        ),
                      ),
                    ),
                    spaceW(width: 12),
                    TextCustom(
                      title: "Payment Methods".tr,
                      fontSize: 20,
                      fontFamily: FontFamily.medium,
                    ),
                  ],
                ),
                SizedBox(
                  height: 24,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: RadioGroup(
                      groupValue: controller.selectedPaymentMethod.value,
                      onChanged: (value) {
                        controller.selectedPaymentMethod.value = value!;
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Visibility(
                            visible: isFromProfile && Constant.paymentModel!.wallet != null && Constant.paymentModel!.wallet!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.wallet!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        SvgPicture.asset(
                                          "assets/icons/ic_wallet.svg",
                                          height: 40,
                                          width: 40,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.wallet!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.paypal != null && Constant.paymentModel!.paypal!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.paypal!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_paypal.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.paypal!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.strip != null && Constant.paymentModel!.strip!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.strip!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_stripe.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.strip!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.razorpay != null && Constant.paymentModel!.razorpay!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.razorpay!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_razorpay.png",
                                          height: 32,
                                          width: 32,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.razorpay!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.flutterWave != null && Constant.paymentModel!.flutterWave!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.flutterWave!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_flutterwave.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.flutterWave!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.payStack != null && Constant.paymentModel!.payStack!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.payStack!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_paystack.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.payStack!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.mercadoPago != null && Constant.paymentModel!.mercadoPago!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.mercadoPago!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_marcadopago.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.mercadoPago!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.payFast != null && Constant.paymentModel!.payFast!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.payFast!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_payfast.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.payFast!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.midtrans != null && Constant.paymentModel!.midtrans!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.midtrans!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_midtrans.png",
                                          height: 50,
                                          width: 50,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.midtrans!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                          Visibility(
                            visible: Constant.paymentModel!.xendit != null && Constant.paymentModel!.xendit!.isActive == true,
                            child: Column(
                              children: [
                                Container(
                                  transform: Matrix4.translationValues(0.0, -10.0, 0.0),
                                  child: RadioListTile(
                                    value: Constant.paymentModel!.xendit!.name.toString(),
                                    controlAffinity: ListTileControlAffinity.trailing,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppThemeData.primary300,
                                    title: Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/ig_xendit.png",
                                          height: 32,
                                          width: 32,
                                        ),
                                        const SizedBox(width: 12),
                                        TextCustom(
                                          title: Constant.paymentModel!.xendit!.name ?? "",
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 40, right: 10),
                                  transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                                  child: const Divider(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                        child: RoundShapeButton(
                            title: "Pay Now".tr,
                            buttonColor: AppThemeData.primary300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () async {
                              if (controller.selectedPaymentMethod.value == Constant.paymentModel!.wallet!.name) {
                                double walletAmount = double.tryParse(Constant.ownerModel!.walletAmount.toString()) ?? 0;
                                double minRequired = double.tryParse(controller.selectedSubscription.value.price.toString()) ?? 0;
                                if (walletAmount >= minRequired) {
                                  ShowToastDialog.showLoader("Please Wait..".tr);
                                  WalletTransactionModel walletTransactionModel = WalletTransactionModel(
                                      id: Constant.getUuid(),
                                      amount: "${double.parse(controller.selectedSubscription.value.price.toString())}",
                                      type: Constant.owner,
                                      userId: FireStoreUtils.getCurrentUid(),
                                      isCredit: false,
                                      paymentType: controller.selectedPaymentMethod.value,
                                      createdDate: Timestamp.now(),
                                      transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
                                      note: "Subscription Amount Debited");

                                  bool? value = await FireStoreUtils.setWalletTransaction(walletTransactionModel);
                                  if (value == true) {
                                    bool? isUpdated = await FireStoreUtils.updateOwnerWallet(
                                      amount: "-${double.parse(controller.selectedSubscription.value.price.toString())}",
                                      ownerID: FireStoreUtils.getCurrentUid().toString(),
                                    );
                                    if (isUpdated == true) {
                                      OwnerModel? ownerModel = await FireStoreUtils.getOwnerProfile(FireStoreUtils.getCurrentUid().toString());
                                      if (ownerModel != null) {
                                        controller.ownerModel.value = ownerModel;
                                      }
                                      controller.completeSubscription();
                                      ShowToastDialog.toast("Payment Successful!".tr);
                                    }
                                  }
                                  ShowToastDialog.closeLoader();
                                } else {
                                  ShowToastDialog.toast("Wallet Amount Insufficient".tr);
                                }
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.razorpay!.name) {
                                await controller.razorpayMakePayment(amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.strip!.name) {
                                await controller.stripeMakePayment(amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.flutterWave!.name) {
                                await controller.flutterWaveInitiatePayment(context: context, amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.mercadoPago!.name) {
                                controller.mercadoPagoMakePayment(context: context, amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.payFast!.name) {
                                controller.payFastPayment(context: context, amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.paypal!.name) {
                                await controller.payPalPayment(amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.payStack!.name) {
                                await controller.payStackPayment("${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.xendit!.name) {
                                await controller.xenditPayment(amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else if (controller.selectedPaymentMethod.value == Constant.paymentModel!.midtrans!.name) {
                                await controller.midtransPayment(amount: "${double.parse(controller.selectedSubscription.value.price.toString())}");
                              } else {
                                ShowToastDialog.toast("Select Payment Method".tr);
                              }
                            },
                            size: Size(0, 52)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        });
  }
}
