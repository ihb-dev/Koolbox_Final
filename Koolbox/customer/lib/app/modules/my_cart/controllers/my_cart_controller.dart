// ignore_for_file: non_constant_identifier_names, depend_on_referenced_packages
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:customer/app/models/owner_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/dependency/geoflutterfire/src/geoflutterfire.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/coupon_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/my_cart/views/widget/order_placed_view.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/payment_method_code.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/database_helper.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class MyCartController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<CartModel> cartItems = <CartModel>[].obs;
  Rx<TextEditingController> deliveryInstruction = TextEditingController().obs;
  Rx<TextEditingController> cookingInstruction = TextEditingController().obs;
  final CartDatabaseHelper cartDatabaseHelper = CartDatabaseHelper();

  RxList<ProductModel> productList = <ProductModel>[].obs;
  Rx<ProductModel> productModel = ProductModel().obs;
  Rx<UserModel> userModel = UserModel().obs;
  Rx<OrderModel> orderModel = OrderModel().obs;
  RxString selectedPaymentMethod = "".obs;
  RxDouble couponAmount = 0.0.obs;
  RxInt deliveryFee = 0.obs;
  Rx<CouponModel> selectedCoupon = CouponModel().obs;
  RxString couponCode = "".obs;
  RxString selectedDeliveryType = 'home_delivery'.obs;
  String? _pendingOrderSignature;
  String? _pendingOrderIdempotencyKey;

  Rx<OwnerModel> ownerModel = OwnerModel().obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;

  RxList<TaxModel> allTaxList = (Constant.taxList ?? []).obs;
  RxList<TaxModel> restaurantTaxList = <TaxModel>[].obs;
  RxList<TaxModel> packagingTaxList = <TaxModel>[].obs;
  RxList<TaxModel> deliveryTaxList = <TaxModel>[].obs;

  RxList<String> tipAmountList = <String>['20', '30', '50', 'other'].obs;
  RxString selectedTip = "".obs;
  Rx<TextEditingController> deliveryTipAmountController =
      TextEditingController().obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  Future<void> getData() async {
    isLoading.value = true;
    try {
      await getCartItems();
      await getProfileData();
      await getTax();
    } catch (e, stackTrace) {
      developer.log("Error in MyCartController: $e", stackTrace: stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getRestaurantData() async {
    try {
      if (cartItems.isEmpty) {
        return;
      }
      final restaurant =
          await FireStoreUtils.getRestaurant(cartItems[0].vendorId!);
      if (restaurant != null) {
        restaurantModel.value = restaurant;

        final owner =
            await FireStoreUtils.getOwnerProfile(restaurant.ownerId.toString());
        if (owner != null) {
          ownerModel.value = owner;
        }

        calculationOfDeliveryCharge();
      } else {
        ShowToastDialog.showToast("Restaurant not found.".tr);
      }
    } catch (e, stackTrace) {
      developer.log("Error fetching restaurant data: $e",
          stackTrace: stackTrace);
    }
  }

  void calculationOfDeliveryCharge() {
    try {
      final userLocation = Constant.currentLocation.value!.location;
      final restaurantLocation = restaurantModel.value.address?.location;

      if (userLocation == null || restaurantLocation == null) {
        throw Exception("Location data is missing.".tr);
      }

      double totalKm = double.parse(Constant.calculateDistance(
        userLocation.latitude!,
        userLocation.longitude!,
        restaurantLocation.latitude!,
        restaurantLocation.longitude!,
      ));

      log("Total :::::::${totalKm}");
      if (selectedDeliveryType.value != "take_away") {
        if (totalKm <=
            (double.parse(Constant
                .driverDeliveryChargeModel!.minimumChargeWithinKm
                .toString()))) {
          double fareMinimumCharge = double.parse(
              Constant.driverDeliveryChargeModel!.fareMinimumCharge.toString());
          deliveryFee.value = (fareMinimumCharge * totalKm).round();
        } else {
          double perKmCharge = double.parse(
              Constant.driverDeliveryChargeModel!.farPerKm.toString());
          deliveryFee.value = (perKmCharge * totalKm).round();
        }
      } else {
        deliveryFee.value = 0;
      }
    } catch (e, stackTrace) {
      developer.log("Error calculating delivery fee: $e",
          stackTrace: stackTrace);
      deliveryFee.value = 0;
    }
  }

  Future<void> getCartItems() async {
    isLoading.value = true;
    try {
      cartItems.clear();
      if (FireStoreUtils.getCurrentUid() != null) {
        cartItems.value = await cartDatabaseHelper
            .getAllCartItems(FireStoreUtils.getCurrentUid()!);
        await getRestaurantData();
        await getProduct();
        // Keep restaurantTaxList in sync with the freshly loaded cart so
        // product-wise aggregation reflects the current item set before the
        // cart view renders totals.
        rebuildRestaurantTaxList();
        updateAllTotals();
      }
    } catch (e, stackTrace) {
      developer.log("Error fetching cart items: $e", stackTrace: stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getProduct() async {
    try {
      if (cartItems.isNotEmpty) {
        String? restaurantId = cartItems[0].vendorId;
        var value = await FireStoreUtils.getProductRestaurantWise(restaurantId);
        productList.value = value;
      }
    } catch (e, stackTrace) {
      developer.log("Error fetching products: $e", stackTrace: stackTrace);
    }
  }

  Future<void> getTax() async {
    try {
      var value = await FireStoreUtils().getTaxList();
      Constant.taxList = value;
      allTaxList.value = value;
      // Refresh global tax mode so rebuildRestaurantTaxList knows whether to
      // use country_tax (order_wise) or aggregate per-product cart taxes
      // (product_wise). Missing setting defaults to "order_wise".
      Constant.taxMode = await FireStoreUtils.getTaxMode();
      packagingTaxList.value = allTaxList
          .where((tax) => tax.type == 'packaging' && tax.active == true)
          .toList();
      deliveryTaxList.value = allTaxList
          .where((tax) => tax.type == 'delivery' && tax.active == true)
          .toList();
      rebuildRestaurantTaxList();
      // Tax list is now authoritative; recompute totals so the cart UI shows
      // the right restaurant tax amount (especially on first load where
      // getCartItems ran before the mode was known).
      updateAllTotals();
      log("Fetched ${allTaxList.length} tax entries. Mode: ${Constant.taxMode}");
    } catch (e, stackTrace) {
      developer.log("Error fetching tax data: $e", stackTrace: stackTrace);
    }
  }

  // Recomputes the `restaurantTaxList` used by the cart view & total math.
  //
  // • order_wise (default, unchanged) — uses country_tax entries of
  //   type == "restaurant". `Constant.calculateTax` then multiplies each
  //   tax's rate against the subtotal as before.
  // • product_wise — sums every tax across every cart item into ONE synthetic
  //   "Product Tax" entry with `isFix = true`, so the existing tax summary
  //   renders a single "Product Tax — <total>" line. Per-item taxes are still
  //   visible on each cart row (rendered directly from cartItem.taxes).
  //
  // Called whenever cart items change or the mode toggles.
  void rebuildRestaurantTaxList() {
    if (Constant.taxMode != 'product_wise') {
      restaurantTaxList.value = allTaxList
          .where((tax) => tax.type == 'restaurant' && tax.active == true)
          .toList();
      return;
    }
    double total = 0.0;
    for (final item in cartItems) {
      final itemTaxes = item.taxes;
      if (itemTaxes == null || itemTaxes.isEmpty) continue;
      final base = item.totalAmount ?? 0.0;
      for (final t in itemTaxes) {
        final rate = double.tryParse(t.value ?? '0') ?? 0.0;
        total += t.isFix == true ? rate : (base * rate / 100);
      }
    }
    if (total <= 0) {
      restaurantTaxList.clear();
      return;
    }
    restaurantTaxList.value = [
      TaxModel(
        id: 'product_tax_total',
        name: 'Product Tax',
        // Pre-summed amount stuffed into `value` with isFix=true so the
        // existing Constant.calculateTax helper returns it verbatim.
        value: total.toStringAsFixed(2),
        isFix: true,
        active: true,
        type: 'product_wise',
      ),
    ];
  }

  void removeItem(CartModel cartModel) async {
    try {
      String productId = cartModel.productId ?? "";

      String addOnsJson =
          cartModel.addOns != null ? jsonEncode(cartModel.addOns) : '[]';
      String variationJson = cartModel.variation != null
          ? jsonEncode(cartModel.variation)
          : 'null';
      await cartDatabaseHelper.deleteCartItemByProductId(
          productId, variationJson, addOnsJson);
      cartItems.removeWhere((item) =>
          item.productId == productId &&
          jsonEncode(item.addOns) == addOnsJson &&
          jsonEncode(item.variation) == variationJson);

      cartItems.refresh();
      rebuildRestaurantTaxList();
      updateAllTotals();
      update();
      ShowToastDialog.showToast("Item Removed From Cart..".tr);
    } catch (error, stack) {
      developer.log("Error removing item from cart: $error", stackTrace: stack);
    }
  }

  Future<bool> validateBeforeCheckout() async {
    try {
      if (cartItems.isEmpty) {
        ShowToastDialog.showToast("Your cart is empty.".tr);
        return false;
      }

      VendorModel? vendor = await FireStoreUtils.getRestaurant(
          cartItems.first.vendorId.toString());

      if (vendor == null || vendor.active != true || vendor.isOnline != true) {
        ShowToastDialog.showToast(
            "Restaurant is currently offline or unavailable.".tr);
        return false;
      }

      if (!Constant.isRestaurantOpen(vendor)) {
        final nextTime = Constant.getNextOpeningTime(vendor);
        ShowToastDialog.showToast(
            "Restaurant is currently closed.\nNext opening: $nextTime".tr);
        return false;
      }

      for (var item in cartItems) {
        if (item.productId == null) {
          ShowToastDialog.showToast("Some items are no longer available.".tr);
          return false;
        }

        ProductModel? product =
            await FireStoreUtils.getProductByID(item.productId.toString());

        if (product == null || product.inStock != true) {
          ShowToastDialog.showToast(
              "${product?.productName ?? "Item"} is currently out of stock."
                  .tr);
          return false;
        }
      }

      return true;
    } catch (e) {
      developer.log("Validation error: $e");
      ShowToastDialog.showToast("Something went wrong. Try again.".tr);
      return false;
    }
  }

  void updateQuantity(CartModel cartModel, int newQuantity) async {
    try {
      String addOnsJson =
          cartModel.addOns != null ? jsonEncode(cartModel.addOns) : '[]';
      String variationJson = cartModel.variation != null
          ? jsonEncode(cartModel.variation)
          : 'null';

      int index = cartItems.indexWhere((item) {
        String itemAddOns =
            item.addOns != null ? jsonEncode(item.addOns) : '[]';
        String itemVariation =
            item.variation != null ? jsonEncode(item.variation) : 'null';

        return item.productId == cartModel.productId &&
            itemAddOns == addOnsJson &&
            itemVariation == variationJson;
      });

      if (index != -1) {
        CartModel oldCart = cartItems[index];

        CartModel newCart = CartModel(
          productId: oldCart.productId,
          productName: oldCart.productName,
          customerId: oldCart.customerId,
          vendorId: oldCart.vendorId,
          itemPrice: oldCart.itemPrice,
          quantity: newQuantity,
          addOns: oldCart.addOns,
          variation: oldCart.variation,
          totalAmount: oldCart.itemPrice! * newQuantity,
          preparationTime: oldCart.preparationTime,
          taxes: oldCart.taxes,
        );

        cartItems[index] = newCart;
        cartItems.refresh();

        await cartDatabaseHelper.updateCartItem(
            oldCart: oldCart, newCart: newCart);
      }
      calculateDiscount();
      // Item totals changed → product-wise tax amounts need re-aggregation.
      rebuildRestaurantTaxList();
      updateAllTotals();
    } catch (e, stackTrace) {
      developer.log("Error updating quantity: $e", stackTrace: stackTrace);
    }
  }

  double calculateItemTotal() {
    double subTotal = 0.0;
    try {
      for (var item in cartItems) {
        subTotal += (item.totalAmount ?? 0.0);
      }
    } catch (e, stackTrace) {
      developer.log("Error calculating item total: $e", stackTrace: stackTrace);
    }
    return subTotal;
  }

  void calculateDiscount() {
    try {
      double subTotal = calculateItemTotal();

      if (selectedCoupon.value.code?.isNotEmpty == true) {
        double minAmount =
            double.tryParse(selectedCoupon.value.minAmount.toString()) ?? 0.0;

        if (subTotal < minAmount) {
          ShowToastDialog.showToast(
              "Coupon removed: Minimum amount not added in your cart.".tr);
          selectedCoupon.value = CouponModel();
          couponAmount.value = 0.0;
          couponCode.value = "";
          update();
        } else {
          double amount =
              double.tryParse(selectedCoupon.value.amount.toString()) ?? 0.0;
          if (selectedCoupon.value.isFix == true) {
            couponAmount.value = amount;
          } else {
            couponAmount.value = subTotal * amount / 100;
          }
        }
      }

      calculateFinalAmount();
    } catch (e, stackTrace) {
      developer.log("Error calculating discount: $e", stackTrace: stackTrace);
    }
  }

  RxDouble subTotal = 0.0.obs;
  RxDouble restaurantTaxAmount = 0.0.obs;
  RxDouble packagingTaxAmount = 0.0.obs;
  RxDouble deliveryTaxAmount = 0.0.obs;
  RxDouble packagingFee = 0.0.obs;
  RxDouble platformFee = 0.0.obs;

  void updateCartTotals() {
    subTotal.value = calculateItemTotal();
  }

  double calculateFinalAmount() {
    double finalAmount = 0.0;

    try {
      double subTotalLocal = calculateItemTotal();
      double amountAfterDiscount = subTotalLocal - couponAmount.value;

      double restaurantTaxLocal = 0.0;
      for (var taxes in restaurantTaxList) {
        restaurantTaxLocal += Constant.calculateTax(
          amount: amountAfterDiscount.toString(),
          taxModel: taxes,
        );
      }

      double packagingTaxLocal = 0.0;
      double packagingFeeLocal = 0.0;

      if (Constant.platFormFeeSetting != null &&
          Constant.platFormFeeSetting?.packagingFeeActive == true &&
          restaurantModel.value.packagingFee?.active == true &&
          restaurantModel.value.packagingFee?.price != null) {
        packagingFeeLocal =
            double.tryParse(restaurantModel.value.packagingFee!.price ?? "0") ??
                0.0;

        for (var taxes in packagingTaxList) {
          packagingTaxLocal += Constant.calculateTax(
            amount: packagingFeeLocal.toString(),
            taxModel: taxes,
          );
        }
      }

      double deliveryTaxLocal = 0.0;
      final bool isSelfDelivery = restaurantModel.value.isSelfDelivery == true;

      if (Constant.isDeliveryCharge == true && !isSelfDelivery) {
        for (var taxes in deliveryTaxList) {
          deliveryTaxLocal += Constant.calculateTax(
            amount: deliveryFee.value.toString(),
            taxModel: taxes,
          );
        }
      }

      double platformFeeLocal = 0.0;
      if (Constant.platFormFeeSetting != null &&
          Constant.platFormFeeSetting!.platformFeeActive == true) {
        platformFeeLocal =
            double.tryParse(Constant.platFormFeeSetting!.platformFee ?? "0") ??
                0.0;
      }

      double tipAmount = double.tryParse(selectedTip.value) ?? 0.0;

      finalAmount = amountAfterDiscount +
          restaurantTaxLocal +
          packagingTaxLocal +
          deliveryTaxLocal +
          ((Constant.isDeliveryCharge == true && !isSelfDelivery)
              ? deliveryFee.value
              : 0.0) +
          platformFeeLocal +
          packagingFeeLocal +
          tipAmount;
    } catch (e, stackTrace) {
      developer.log("Error calculating final amount: $e",
          stackTrace: stackTrace);
    }

    return finalAmount;
  }

  void updateAllTotals() {
    double subTotalLocal = calculateItemTotal();
    double amountAfterDiscount = subTotalLocal - couponAmount.value;

    double restaurantTaxLocal = 0.0;
    for (var taxes in restaurantTaxList) {
      restaurantTaxLocal += Constant.calculateTax(
        amount: amountAfterDiscount.toString(),
        taxModel: taxes,
      );
    }

    double packagingTaxLocal = 0.0;
    double packagingFeeLocal = 0.0;

    if (Constant.platFormFeeSetting != null &&
        Constant.platFormFeeSetting?.packagingFeeActive == true &&
        restaurantModel.value.packagingFee?.active == true &&
        restaurantModel.value.packagingFee?.price != null) {
      packagingFeeLocal =
          double.tryParse(restaurantModel.value.packagingFee!.price ?? "0") ??
              0.0;

      for (var taxes in packagingTaxList) {
        packagingTaxLocal += Constant.calculateTax(
          amount: packagingFeeLocal.toString(),
          taxModel: taxes,
        );
      }
    }

    double deliveryTaxLocal = 0.0;
    final bool isSelfDelivery = restaurantModel.value.isSelfDelivery == true;

    if (Constant.isDeliveryCharge == true && !isSelfDelivery) {
      for (var taxes in deliveryTaxList) {
        deliveryTaxLocal += Constant.calculateTax(
          amount: deliveryFee.value.toString(),
          taxModel: taxes,
        );
      }
    }

    double platformFeeLocal = 0.0;
    if (Constant.platFormFeeSetting != null &&
        Constant.platFormFeeSetting!.platformFeeActive == true) {
      platformFeeLocal =
          double.tryParse(Constant.platFormFeeSetting!.platformFee ?? "0") ??
              0.0;
    }

    // ✅ SAFE UPDATE HERE
    subTotal.value = subTotalLocal;
    restaurantTaxAmount.value = restaurantTaxLocal;
    packagingTaxAmount.value = packagingTaxLocal;
    deliveryTaxAmount.value = deliveryTaxLocal;
    packagingFee.value = packagingFeeLocal;
    platformFee.value = platformFeeLocal;
  }

  Future<void> getProfileData() async {
    try {
      if (FireStoreUtils.getCurrentUid() != null) {
        final value = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
        if (value != null) {
          userModel.value = value;
        }
      }
    } catch (e, stackTrace) {
      developer.log("Error fetching user profile: $e", stackTrace: stackTrace);
    }
  }

  final geo = Geoflutterfire();

  Future<bool> checkNearestDriverAvailable(
      double customerLat, double customerLng) async {
    try {
      // Use restaurant location (matches Cloud Function assignment logic)
      final restaurantLoc = restaurantModel.value.address?.location;
      final double searchLat = restaurantLoc?.latitude ?? customerLat;
      final double searchLng = restaurantLoc?.longitude ?? customerLng;

      final center = geo.point(latitude: searchLat, longitude: searchLng);
      double radius = double.tryParse(Constant.driverRadius) ?? 50;
      final String? orderZoneId = Constant.selectedZone?.id;

      var stream = geo
          .collection(
              collectionRef:
                  FirebaseFirestore.instance.collection(CollectionName.driver))
          .within(
              center: center,
              radius: radius,
              field: 'position',
              strictMode: true);

      final List<DocumentSnapshot> drivers = await stream.first;

      if (drivers.isEmpty) {
        debugPrint("❌ No drivers nearby restaurant");
        return false;
      }

      // Check batching settings to know if busy drivers count
      bool batchingEnabled = false;
      int maxOrdersPerDriver = 1;
      try {
        final batchSnap = await FirebaseFirestore.instance
            .collection(CollectionName.settings)
            .doc('batching_setting')
            .get();
        if (batchSnap.exists) {
          final bs = batchSnap.data() ?? {};
          batchingEnabled = bs['isActive'] == true;
          maxOrdersPerDriver =
              int.tryParse(bs['maxOrdersPerDriver']?.toString() ?? '1') ?? 1;
        }
      } catch (_) {}

      for (final doc in drivers) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) continue;
        if (data['isOnline'] != true) continue;
        if (data['isVerified'] != true) continue;

        // Skip self-delivery drivers
        final vendorId = data['vendorId']?.toString() ?? '';
        if (vendorId.isNotEmpty) continue;

        // Zone check
        if (orderZoneId != null && orderZoneId.isNotEmpty) {
          final driverZones =
              (data['zoneIds'] as List?)?.map((e) => e.toString()).toList() ??
                  [];
          if (!driverZones.contains(orderZoneId)) continue;
        }

        final status = data['status']?.toString() ?? '';

        // Free driver — available
        if (status == 'free') {
          debugPrint("✅ Found free driver near restaurant: ${doc.id}");
          return true;
        }

        // Busy driver — eligible only if batching is on and under capacity
        if (status == 'busy' && batchingEnabled && maxOrdersPerDriver >= 2) {
          final activeIds = (data['activeOrderIds'] as List?)
                  ?.where((e) => e != null && e.toString().isNotEmpty)
                  .toList() ??
              [];
          if (activeIds.length < maxOrdersPerDriver) {
            debugPrint("✅ Found busy driver eligible for batching: ${doc.id}");
            return true;
          }
        }
      }

      return false;
    } catch (e) {
      debugPrint("Error checking driver availability: $e");
      return false;
    }
  }

  Future<void> completeOrder(String transactionId, bool? isPayment) async {
    try {
      ShowToastDialog.showLoader("Please Wait..".tr);

      orderModel.value.paymentStatus = isPayment ?? false;
      orderModel.value.transactionPaymentId = transactionId;
      // orderModel.value.deliveryCharge = deliveryFee.value.toString();
      if (selectedDeliveryType.value != "take_away" &&
          Constant.isDeliveryCharge == true &&
          restaurantModel.value.isSelfDelivery != true) {
        orderModel.value.deliveryCharge = deliveryFee.value.toString();
      } else {
        orderModel.value.deliveryCharge = "0.0";
      }
      orderModel.value.customerAddress = Constant.currentLocation.value;
      orderModel.value.cookingInstruction = cookingInstruction.value.text;
      orderModel.value.deliveryInstruction = deliveryInstruction.value.text;

      final isBooked = await FireStoreUtils.setOrder(orderModel.value);
      if (isBooked) {
        ShowToastDialog.showToast("Order placed successfully!".tr);
        ShowToastDialog.closeLoader();
        await Future.delayed(const Duration(milliseconds: 100));
        Get.offAll(() => const OrderPlacedView(),
            arguments: {"bookingModel": orderModel.value});
        cartDatabaseHelper.clearCart();
      }
    } catch (e, stackTrace) {
      ShowToastDialog.closeLoader();
      developer.log("Error completing order: $e", stackTrace: stackTrace);
    }
  }

  // ::::::::::::::::::::::::::::::::::::::::::::Wallet::::::::::::::::::::::::::::::::::::::::::::::::::::
  Future<void> walletPayment() async {
    await _placeServerOrder(PaymentMethodCode.wallet);
  }

  Future<void> placeCashOnDeliveryOrder() async {
    await _placeServerOrder(PaymentMethodCode.cashOnDelivery);
  }

  Future<void> _placeServerOrder(String paymentMethod) async {
    if (cartItems.isEmpty) {
      ShowToastDialog.showToast("Your cart is empty.".tr);
      return;
    }

    ShowToastDialog.showLoader("Please Wait..".tr);
    try {
      final address = Constant.currentLocation.value?.toJson();
      final items = cartItems.map((item) => item.toJson()).toList();
      final tipMinor =
          _toMinorUnits(selectedTip.value.isEmpty ? "0" : selectedTip.value);
      final signature = jsonEncode({
        'paymentMethod': paymentMethod,
        'deliveryType': selectedDeliveryType.value,
        'items': items,
        'addressId': address?['id'],
        'couponCode': selectedCoupon.value.code,
        'tipMinor': tipMinor,
        'deliveryInstruction': deliveryInstruction.value.text,
        'cookingInstruction': cookingInstruction.value.text,
      });
      if (_pendingOrderSignature != signature ||
          _pendingOrderIdempotencyKey == null) {
        _pendingOrderSignature = signature;
        _pendingOrderIdempotencyKey = const Uuid().v4();
      }
      final createdOrder = await WalletService().createOrder(
        paymentType: paymentMethod == PaymentMethodCode.wallet
            ? "wallet"
            : "cash_on_delivery",
        idempotencyKey: _pendingOrderIdempotencyKey!,
        deliveryType: selectedDeliveryType.value,
        items: items,
        customerAddress: address,
        tipMinor: tipMinor,
        couponCode: selectedCoupon.value.code,
        deliveryInstruction: deliveryInstruction.value.text,
        cookingInstruction: cookingInstruction.value.text,
      );
      _pendingOrderIdempotencyKey = null;
      _pendingOrderSignature = null;
      orderModel.value.id = createdOrder.orderId;
      orderModel.value.customerId = FireStoreUtils.getCurrentUid();
      orderModel.value.paymentType = paymentMethod;
      orderModel.value.paymentStatus = createdOrder.paymentState == 'paid';
      orderModel.value.paymentState = createdOrder.paymentState;
      orderModel.value.totalAmount = createdOrder.totalAmount;
      orderModel.value.orderStatus = OrderStatus.orderPending;
      orderModel.value.customerStatus = 'pending';
      orderModel.value.deliveryType = selectedDeliveryType.value;
      orderModel.value.customerAddress = Constant.currentLocation.value;
      orderModel.value.items = cartItems.toList();
      orderModel.value.deliveryTip = selectedTip.value;
      orderModel.value.deliveryInstruction = deliveryInstruction.value.text;
      orderModel.value.cookingInstruction = cookingInstruction.value.text;
      await cartDatabaseHelper.clearCart();
      ShowToastDialog.closeLoader();
      Get.offAll(() => const OrderPlacedView(),
          arguments: {"bookingModel": orderModel.value});
    } on FirebaseException catch (error) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(
          error.message ?? "Order could not be placed.".tr);
    } catch (error) {
      ShowToastDialog.closeLoader();
      developer.log("Secure order placement failed", error: error);
      ShowToastDialog.showToast("Order could not be placed.".tr);
    }
  }

  int _toMinorUnits(String rawAmount) {
    final match =
        RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(rawAmount.trim());
    if (match == null) return 0;
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return int.parse(match.group(1)!) * 100 +
        int.parse(fraction.isEmpty ? '0' : fraction);
  }
}
