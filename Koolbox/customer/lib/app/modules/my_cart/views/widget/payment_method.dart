import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/modules/my_cart/controllers/my_cart_controller.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/payment_method_code.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../../../themes/screen_size.dart';

class PaymentMethodView extends StatelessWidget {
  const PaymentMethodView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<MyCartController>(
      init: MyCartController(),
      builder: (controller) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 6,
                    width: 56,
                    decoration: BoxDecoration(
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey600
                          : AppThemeData.grey400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                spaceH(height: 20),
                TextCustom(
                  title: "Payment Method".tr,
                  fontSize: 20,
                  fontFamily: FontFamily.bold,
                  color: themeChange.isDarkTheme()
                      ? AppThemeData.grey50
                      : AppThemeData.grey1000,
                ),
                spaceH(height: 12),
                RadioListTile<String>(
                  value: PaymentMethodCode.cashOnDelivery,
                  groupValue: controller.selectedPaymentMethod.value,
                  title: Text("Cash on Delivery".tr),
                  secondary: const Icon(Icons.payments_outlined),
                  onChanged: (value) =>
                      controller.selectedPaymentMethod.value = value!,
                ),
                RadioListTile<String>(
                  value: PaymentMethodCode.wallet,
                  groupValue: controller.selectedPaymentMethod.value,
                  title: Text("Koolbox Wallet".tr),
                  secondary: const Icon(Icons.account_balance_wallet_outlined),
                  subtitle: Text(
                    Constant.amountShow(
                      amount: controller.userModel.value.walletAmount ?? '0',
                    ),
                  ),
                  onChanged: (value) =>
                      controller.selectedPaymentMethod.value = value!,
                ),
                spaceH(height: 12),
                RoundShapeButton(
                  title: "Confirm".tr,
                  buttonColor: AppThemeData.orange300,
                  buttonTextColor: AppThemeData.primaryWhite,
                  onTap: () async {
                    if (controller.selectedPaymentMethod.value !=
                            PaymentMethodCode.cashOnDelivery &&
                        controller.selectedPaymentMethod.value !=
                            PaymentMethodCode.wallet) {
                      ShowToastDialog.showToast("Select a payment method.".tr);
                      return;
                    }

                    if (Constant.currentLocation.value?.location != null) {
                      await Constant.checkZoneAvailability(
                        Constant.currentLocation.value!.location!,
                      );
                    }

                    final order = _buildOrder(controller);
                    controller.orderModel.value =
                        OrderModel.fromJson(order.toJson());
                    Get.back();
                  },
                  size: Size(358, ScreenSize.height(6, context)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  OrderModel _buildOrder(MyCartController controller) {
    final order = OrderModel()
      ..id = Constant.getUuid()
      ..customerId = FireStoreUtils.getCurrentUid()
      ..otp = Constant.getOTPCode()
      ..vendorId = controller.cartItems.first.vendorId
      ..orderStatus = OrderStatus.orderPending
      ..paymentType = controller.selectedPaymentMethod.value
      ..subTotal = controller.calculateItemTotal().toString()
      ..totalAmount = controller.calculateFinalAmount().toString()
      ..zoneId = Constant.selectedZone?.id
      ..discount = controller.couponAmount.value.toString()
      ..paymentStatus = false
      ..taxList = controller.restaurantTaxList
      ..taxMode = Constant.taxMode
      ..deliveryTaxList = controller.selectedDeliveryType.value == "take_away"
          ? null
          : controller.deliveryTaxList
      ..deliveryTip = controller.selectedTip.value.isEmpty
          ? "0.0"
          : controller.selectedTip.value
      ..platFormFee = Constant.platFormFeeSetting?.platformFeeActive == true
          ? Constant.platFormFeeSetting?.platformFee
          : "0"
      ..packagingFee = controller.packagingFee.value.toString()
      ..vendorAddress = controller.restaurantModel.value.address
      ..customerAddress = Constant.currentLocation.value
      ..deliveryInstruction = controller.deliveryInstruction.value.text
      ..cookingInstruction = controller.cookingInstruction.value.text
      ..adminCommissionDriver = Constant.adminCommissionDriver
      ..adminCommissionVendor = Constant.adminCommissionVendor
      ..createdAt = Timestamp.now()
      ..deliveryType = controller.selectedDeliveryType.value
      ..estimatedDeliveryTime = ETAModel();

    order.items = controller.cartItems.map((cartItem) {
      final taxes = cartItem.taxes
          ?.map((tax) => TaxModel(
                id: tax.id,
                name: tax.name,
                value: tax.value,
                isFix: tax.isFix,
                active: tax.active,
                country: tax.country,
              ))
          .toList();
      return cartItem.copyWith(taxes: taxes);
    }).toList();

    if (controller.selectedCoupon.value.id != null) {
      order.coupon = controller.selectedCoupon.value;
    }

    if (Constant.platFormFeeSetting?.packagingFeeActive == true &&
        controller.restaurantModel.value.packagingFee?.active == true) {
      order.packagingTaxList = controller.packagingTaxList;
    }

    final selfDelivery = controller.restaurantModel.value.isSelfDelivery == true;
    order.deliveryCharge = controller.selectedDeliveryType.value != "take_away" &&
            Constant.isDeliveryCharge == true &&
            !selfDelivery
        ? controller.deliveryFee.value.toString()
        : "0.0";
    return order;
  }
}
