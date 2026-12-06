import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';

import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/variation_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/database_helper.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:get/get.dart';

class FavouritesScreenController extends GetxController {
  RxBool isLoading = true.obs;
  RxInt selectedType = 0.obs;
  RxList<ProductModel> favouriteDishesList = <ProductModel>[].obs;
  RxList<VendorModel> favouriteRestaurantList = <VendorModel>[].obs;
  RxInt quantity = 1.obs;
  Rx<OptionModel> selectedOption = OptionModel().obs;
  Rx<VariationModel> selectedVariationName = VariationModel().obs;

  RxList selectedAddons = [].obs;
  CartDatabaseHelper cartDatabaseHelper = CartDatabaseHelper();
  RxList<CartModel> cartItemsList = <CartModel>[].obs;
  Rx<VendorModel> restaurantModel = VendorModel().obs;

  @override
  Future<void> onInit() async {
    if (FireStoreUtils.getCurrentUid() != null) {
      getFavouriteDishes();
      getFavouriteRestaurant();
      if (FireStoreUtils.getCurrentUid() != null) {
        cartItemsList.value = await cartDatabaseHelper
            .getAllCartItems(FireStoreUtils.getCurrentUid().toString());
        if (cartItemsList.isNotEmpty) {
          String? vendorId = cartItemsList.first.vendorId;
          if (vendorId!.isNotEmpty) {
            restaurantModel.value =
                (await FireStoreUtils.getRestaurant(vendorId))!;
          }
        }
      }
    } else {
      favouriteDishesList.clear();
      favouriteRestaurantList.clear();
      isLoading.value = false;
    }

    super.onInit();
  }

  Future<void> getFavouriteDishes() async {
    final favoriteDish = await FireStoreUtils.getFavouriteDishes();
    favouriteDishesList.value = favoriteDish;
    isLoading.value = false;
  }

  Future<void> getFavouriteRestaurant() async {
    final favoriteRestaurant = await FireStoreUtils.getFavouriteRestaurant();
    favouriteRestaurantList.value = favoriteRestaurant;
    isLoading.value = false;
  }

  void updateQuantity(CartModel cartModel, int newQuantity) async {
    try {
      String addOnsJson =
          cartModel.addOns != null ? jsonEncode(cartModel.addOns) : '[]';
      String variationJson = cartModel.variation != null
          ? jsonEncode(cartModel.variation)
          : 'null';

      int index = cartItemsList.indexWhere((item) {
        String itemAddOns =
            item.addOns != null ? jsonEncode(item.addOns) : '[]';
        String itemVariation =
            item.variation != null ? jsonEncode(item.variation) : 'null';

        return item.productId == cartModel.productId &&
            itemAddOns == addOnsJson &&
            itemVariation == variationJson;
      });

      if (index != -1) {
        CartModel oldCart = cartItemsList[index];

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

        cartItemsList[index] = newCart;
        cartItemsList.refresh();

        await cartDatabaseHelper.updateCartItem(
            oldCart: oldCart, newCart: newCart);
      }
    } catch (e, stackTrace) {
      developer.log("Error updating quantity: $e", stackTrace: stackTrace);
    }
  }

  void removeItem(CartModel cartModel) async {
    try {
      String addOnsJson =
          cartModel.addOns != null ? jsonEncode(cartModel.addOns) : '[]';
      String variationJson = cartModel.variation != null
          ? jsonEncode(cartModel.variation)
          : 'null';

      await cartDatabaseHelper.deleteCartItemByProductId(
          cartModel.productId ?? "", variationJson, addOnsJson);

      cartItemsList.removeWhere((item) {
        String itemAddOns =
            item.addOns != null ? jsonEncode(item.addOns) : '[]';
        String itemVariation =
            item.variation != null ? jsonEncode(item.variation) : 'null';

        return item.productId == cartModel.productId &&
            itemAddOns == addOnsJson &&
            itemVariation == variationJson;
      });

      cartItemsList.refresh();
      favouriteDishesList.refresh();
      update();
      ShowToastDialog.showToast("Item Removed From Cart..".tr);
    } catch (error, stack) {
      developer.log("Error removing item from cart: $error", stackTrace: stack);
    }
  }

  double calculateItemTotal({ProductModel? productModel}) {
    try {
      double total = calculateItemPrice(productModel: productModel);
      return total * quantity.value;
    } catch (e, stack) {
      developer.log("Error calculating item total: $e", stackTrace: stack);
      return 0.0;
    }
  }

  double calculateItemPrice({ProductModel? productModel}) {
    try {
      double price = 0.0;
      double addOnsTotal = 0.0;

      if (selectedOption.value.name == null ||
          selectedOption.value.name!.isEmpty) {
        price += double.tryParse(productModel!.price.toString()) ?? 0.0;
      } else {
        price += double.tryParse(selectedOption.value.price.toString()) ?? 0.0;
      }

      for (var addon in selectedAddons) {
        addOnsTotal += double.tryParse(addon.price.toString()) ?? 0.0;
      }

      price += addOnsTotal;
      return price;
    } catch (e, stack) {
      developer.log("Error calculating item price: $e", stackTrace: stack);
      return 0.0;
    }
  }

  int getProductTotalQty(String productId) {
    int total = 0;

    for (var item in cartItemsList) {
      if (item.productId == productId) {
        total += item.quantity ?? 0;
        log("Matched ProductId: ${item.productId}, Qty: ${item.quantity}, Running Total: $total");
      }
    }

    return total;
  }
}
