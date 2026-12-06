import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:developer';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/category_model.dart';
import 'package:customer/app/models/coupon_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/sub_category_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/models/variation_model.dart';
import 'package:customer/app/modules/my_cart/controllers/my_cart_controller.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/database_helper.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RestaurantDetailScreenController extends GetxController {
  RxBool isLoading = true.obs;
  RxBool isEditing = false.obs;

  ScrollController scrollController = ScrollController();
  MyCartController cartController = Get.put(MyCartController());

  String searchQuery = "";
  Rx<TextEditingController> searchController = TextEditingController().obs;

  CartDatabaseHelper cartDatabaseHelper = CartDatabaseHelper();

  Rx<VendorModel> restaurantModel = VendorModel().obs;
  Rx<OptionModel> selectedOption = OptionModel().obs;

  RxList<CartModel> cartItemsList = <CartModel>[].obs;
  RxList<ProductModel> productList = <ProductModel>[].obs;
  RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  RxList<ProductModel> filteredProductList = <ProductModel>[].obs;
  RxList<CouponModel> restaurantOfferList = <CouponModel>[].obs;
  RxList<TaxModel> taxList = (Constant.taxList ?? []).obs;
  RxList<SubCategoryModel> subCategoryList = <SubCategoryModel>[].obs;
  RxList<bool> isOpen = <bool>[].obs;

  Rx<CategoryModel> selectedCategory = CategoryModel().obs;
  Rx<SubCategoryModel> selectedSubCategory = SubCategoryModel().obs;
  Rx<VariationModel> selectedVariationName = VariationModel().obs;
  RxList selectedAddons = [].obs;
  RxInt quantity = 1.obs;

  RxBool isVeg = true.obs;
  List<String> foodTypeList = ["All", "Veg", "NonVeg"];
  var selectedFoodTypes = <String>[].obs;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    try {
      dynamic argumentData = Get.arguments;
      if (argumentData != null) {
        restaurantModel.value = argumentData["restaurantModel"];
        final restaurantData = await FireStoreUtils.getRestaurant(
            restaurantModel.value.id.toString());
        if (restaurantData != null) {
          restaurantModel.value = restaurantData;
        }
        await getData();
        selectedFoodTypes.clear();
        filterProductList();
      }
    } catch (e, stack) {
      developer.log("Error getting arguments: ", error: e, stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getData() async {
    try {
      productList.clear();
      categoryList.clear();
      filteredProductList.clear();

      if (FireStoreUtils.getCurrentUid() != null) {
        getCartItems();
      }

      final products = await FireStoreUtils.getProductRestaurantWise(
          restaurantModel.value.id.toString());
      productList.addAll(products);

      final categories = await FireStoreUtils.getCategoryList();
      categoryList.addAll(categories.where((category) {
        return productList.any((product) => product.categoryId == category.id);
      }).toList());

      restaurantOfferList.clear();
      final offers = await FireStoreUtils.getRestaurantOffer(
          restaurantModel.value.id.toString());
      restaurantOfferList.addAll(offers);

      if (categoryList.isNotEmpty) {
        selectedCategory.value = categoryList.first;
        await getSubCategory(categoryList.first.id.toString());
      }
      isLoading.value = false;

      update();
    } catch (e, stack) {
      developer.log("Error loading data: $e", stackTrace: stack);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCartItems() async {
    try {
      List<CartModel> items = await cartDatabaseHelper
          .getAllCartItems(FireStoreUtils.getCurrentUid().toString());
      cartItemsList.assignAll(items);
      cartItemsList.refresh();
      update();
    } catch (e) {
      developer.log("Error fetching cart items: $e");
    }
  }

  Future<void> getTax() async {
    try {
      final taxValues = await FireStoreUtils().getTaxList();
      Constant.taxList = taxValues;
      taxList.value = taxValues;
    } catch (e, stack) {
      developer.log("Error getting tax data: $e", stackTrace: stack);
    }
  }

  Future<void> getSubCategory(String categoryId) async {
    try {
      subCategoryList.clear();
      final value = await FireStoreUtils.getSubCategoryList(categoryId);
      subCategoryList.addAll(value.where((subCategory) {
        return productList.any((product) =>
            product.categoryId == categoryId &&
            product.subCategoryId == subCategory.id);
      }).toList());
      isOpen.value = List.generate(subCategoryList.length, (index) => true);
      filterProductList();
    } catch (e, stack) {
      developer.log("Error getting subcategories: $e", stackTrace: stack);
    }
  }

  void searchProducts(String query) {
    try {
      searchQuery = query.toLowerCase(); // convert query to lowercase
      filterProductList(); // instead of directly filtering here
    } catch (e, stack) {
      developer.log("Error searching products: $e", stackTrace: stack);
    }
  }

  void filterProductList() {
    try {
      filteredProductList.clear();
      isOpen.clear();
      filteredProductList.addAll(productList.where((product) {
        final matchesCategory = selectedCategory.value.id == null ||
            product.categoryId == selectedCategory.value.id;
        final matchesSubCategory = selectedSubCategory.value.id == null ||
            product.subCategoryId == selectedSubCategory.value.id;

        // Veg/NonVeg filter logic
        bool matchesVeg = true;
        if (selectedFoodTypes.isNotEmpty &&
            !selectedFoodTypes.contains("All")) {
          if (selectedFoodTypes.contains("Veg") &&
              selectedFoodTypes.contains("NonVeg")) {
            matchesVeg = true;
          } else if (selectedFoodTypes.contains("Veg")) {
            matchesVeg = product.foodType == "Veg";
          } else if (selectedFoodTypes.contains("NonVeg")) {
            matchesVeg = product.foodType == "Non veg";
          } else {
            matchesVeg = true;
          }
        }

        // Search filter
        final productName = (product.productName ?? "").toLowerCase();
        final matchesSearch = searchQuery.isEmpty ||
            productName.contains(searchQuery.toLowerCase());

        return matchesCategory &&
            matchesSubCategory &&
            matchesVeg &&
            matchesSearch;
      }).toList());
      filteredProductList.refresh();
      update();
    } catch (e, stack) {
      developer.log("Error filtering products: $e", stackTrace: stack);
    }
  }

  int getCartItemCount() {
    try {
      int totalQty = 0;

      for (var item in cartItemsList) {
        totalQty += item.quantity ?? 0;
      }

      return totalQty;
    } catch (e, stack) {
      developer.log("Error getting cart item count: $e", stackTrace: stack);
      return 0;
    }
  }

  double calculateItemPrice({ProductModel? productModel}) {
    try {
      double price = 0;
      double addOnsTotal = 0;

      if (selectedOption.value.name == null ||
          selectedOption.value.name!.isEmpty) {
        price += Constant.getDiscountedPrice(productModel!);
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

  double calculateItemTotal({ProductModel? productModel}) {
    try {
      double total = calculateItemPrice(productModel: productModel);
      log("Calculated item total (price * quantity): $total * ${quantity.value} = ${total * quantity.value}");
      return total * quantity.value;
    } catch (e, stack) {
      developer.log("Error calculating item total: $e", stackTrace: stack);
      return 0.0;
    }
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
      update();
      ShowToastDialog.showToast("Item Removed From Cart..".tr);
    } catch (error, stack) {
      developer.log("Error removing item from cart: $error", stackTrace: stack);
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
