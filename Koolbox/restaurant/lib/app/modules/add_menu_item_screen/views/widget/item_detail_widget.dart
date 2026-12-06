// ignore_for_file: must_be_immutable, deprecated_member_use, depend_on_referenced_packages

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/models/category_model.dart';
import 'package:restaurant/app/models/sub_category_model.dart';
import 'package:restaurant/app/modules/add_menu_item_screen/controllers/add_menu_item_screen_controller.dart';
import 'package:restaurant/app/modules/subscription_plans/views/subscription_plans_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_field_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/animated_border_container.dart';
import 'package:restaurant/constant_widgets/custom_dialog_box.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/dependency/dotted_border/dotted_border.dart';
import 'package:restaurant/extension/string_extensions.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../../../../../themes/screen_size.dart';

class ItemDetailWidget extends GetView<AddMenuItemsScreenController> {
  const ItemDetailWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<AddMenuItemsScreenController>(
      init: AddMenuItemsScreenController(),
      builder: (controller) {
        bool areImagesUploaded = controller.areAllDetailsFilledOfAddMenuItem();
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: Form(
              key: controller.itemDetailsFormKey,
              child: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "Add Menu Item".tr,
                      fontSize: 28,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey1000,
                      fontFamily: FontFamily.bold,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 2),
                    TextCustom(
                      title:
                          "Provide the details of the new menu item you want to add."
                              .tr,
                      fontSize: 16,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 8),
                    Constant.vendorModel!.vendorType == "Both"
                        ? const SizedBox()
                        : Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(12)),
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.pending600
                                  : AppThemeData.pending50,
                            ),
                            child: Center(
                              child: TextCustom(
                                title: Constant.vendorModel!.vendorType == "Veg"
                                    ? "Your Restaurant is Veg, so only Veg items can be added."
                                        .tr
                                    : "Your Restaurant is Non-Veg, so only Non-Veg items can be added."
                                        .tr,
                                fontSize: 16,
                                maxLine: 2,
                                color: AppThemeData.pending300,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                    spaceH(height: 8),
                    TextCustom(
                      title: "Item Image".tr,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey900,
                      fontFamily: FontFamily.medium,
                    ),
                    spaceH(height: 8),
                    Row(
                      children: [
                        DottedBorder(
                          options: RectDottedBorderOptions(
                            dashPattern: const [6, 6, 6, 6],
                            strokeWidth: 2,
                            padding: EdgeInsets.all(16),
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey600
                                : AppThemeData.grey400,
                          ),
                          child: controller.itemImage.value.isEmpty
                              ? Container(
                                  height: 120,
                                  width: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(12)),
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.surface1000
                                        : AppThemeData.surface50,
                                  ),
                                  child: Padding(
                                    padding: paddingEdgeInsets(),
                                    child: Center(
                                      child: SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: SvgPicture.asset(
                                          "assets/icons/ic_gallary.svg",
                                          color: AppThemeData.primary300,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Constant.hasValidUrl(
                                          controller.itemImage.value.toString())
                                      ? Image.network(
                                          controller.itemImage.value.toString(),
                                          height: 120,
                                          width: 120,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(controller.itemImage.value
                                              .toString()),
                                          height: 120,
                                          width: 120,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextCustom(
                                title: "Upload the item images".tr,
                                maxLine: 2,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey100
                                    : AppThemeData.grey900,
                                fontFamily: FontFamily.regular,
                              ),
                              TextCustom(
                                title: "image must be a .jpg, .jpeg".tr,
                                maxLine: 1,
                                fontSize: 12,
                                color: AppThemeData.secondary300,
                                fontFamily: FontFamily.light,
                              ),
                              TextCustom(
                                title: "Image size will be 120*120px".tr,
                                maxLine: 1,
                                fontSize: 12,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey400
                                    : AppThemeData.grey600,
                                fontFamily: FontFamily.light,
                              ),
                              spaceH(),
                              RoundShapeButton(
                                titleWidget: TextCustom(
                                  title: "Browse Image".tr,
                                  fontSize: 14,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey1000
                                      : AppThemeData.grey50,
                                ),
                                title: "",
                                buttonColor: AppThemeData.primary300,
                                buttonTextColor: AppThemeData.primaryWhite,
                                onTap: () async {
                                  final value = await controller.pickFile();
                                  if (value != null) {
                                    controller.itemImage.value = value;
                                  }
                                },
                                size: Size(140, 42),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    spaceH(height: 20),
                    Constant.vendorModel!.vendorType == "Both"
                        ? Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Radio(
                                      value: FoodType.veg.obs,
                                      groupValue: controller.foodType.value,
                                      onChanged: (value) {
                                        controller.foodType.value =
                                            FoodType.veg;
                                      },
                                      activeColor: AppThemeData.primary300,
                                    ),
                                    TextCustom(
                                      title: "Veg".tr,
                                      fontSize: 16,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                    )
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Radio(
                                      value: FoodType.nonVeg.obs,
                                      groupValue: controller.foodType.value,
                                      onChanged: (value) {
                                        controller.foodType.value =
                                            FoodType.nonVeg;
                                      },
                                      activeColor: AppThemeData.primary300,
                                    ),
                                    TextCustom(
                                      title: "Non Veg".tr,
                                      fontSize: 16,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                    )
                                  ],
                                ),
                              ),
                            ],
                          )
                        : SizedBox(),
                    spaceH(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextCustom(
                            title: "In Stock".tr,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey300
                                : AppThemeData.grey700,
                            fontSize: 16,
                            textAlign: TextAlign.start,
                          ),
                        ),
                        SizedBox(
                          height: 26,
                          child: FittedBox(
                            child: CupertinoSwitch(
                              activeTrackColor: AppThemeData.primary300,
                              value: controller.itemInStock.value,
                              onChanged: (value) {
                                if (Constant.isSubscriptionEnable == true) {
                                  if (Constant.ownerModel!.subscriptionPlanId !=
                                          null &&
                                      Constant.ownerModel!.subscriptionPlanId!
                                          .isNotEmpty) {
                                    if (controller.productList.length >=
                                        Constant.ownerModel!.subscriptionPlan!
                                            .totalProducts
                                            .toInt()) {
                                      showDialog(
                                          context: context,
                                          builder: (context) {
                                            return SubscriptionAlertDialog(
                                              title:
                                                  "You have reached your product limit. Upgrade your plan to enable more products."
                                                      .tr,
                                              themeChange: themeChange,
                                            );
                                          });
                                      return;
                                    } else if (Constant.ownerModel!
                                                .subscriptionExpiryDate !=
                                            null &&
                                        Constant
                                            .ownerModel!.subscriptionExpiryDate!
                                            .toDate()
                                            .isBefore(DateTime.now())) {
                                      showDialog(
                                          context: context,
                                          builder: (context) {
                                            return SubscriptionAlertDialog(
                                              title:
                                                  "Your subscription has expired. Renew your plan to enable products."
                                                      .tr,
                                              themeChange: themeChange,
                                            );
                                          });
                                      return;
                                    }
                                  } else {
                                    Get.to(() => SubscriptionPlansView(
                                        isFromProfile: true));
                                  }
                                }

                                controller.itemInStock.value = value;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    spaceH(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextCustom(
                          title: "Item Details".tr,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                          fontFamily: FontFamily.medium,
                        ),
                        if (Constant.aiSetting!.active == true)
                          InkWell(
                            onTap:
                                controller.generateVariationDataGenerated.value
                                    ? null
                                    : () {
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                        controller.generateNameDescription();
                                      },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppThemeData.primary300,
                                      AppThemeData.accent300,
                                      AppThemeData.info300,
                                    ],
                                  ).createShader(bounds),
                                  child: const Icon(Icons.auto_awesome,
                                      color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 6),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppThemeData.primary300,
                                      AppThemeData.accent300,
                                      AppThemeData.info300,
                                    ],
                                  ).createShader(bounds),
                                  child: controller
                                          .generateVariationDataGenerated.value
                                      ? TextCustom(title: "Please Wait..".tr)
                                      : TextCustom(
                                          title: "Generate".tr,
                                          fontFamily: FontFamily.medium,
                                          color: Colors.white,
                                        ),
                                ),
                              ],
                            ),
                          )
                      ],
                    ),
                    AnimatedBorderContainer(
                      isLoading:
                          controller.generateVariationDataGenerated.value,
                      padding: controller.generateVariationDataGenerated.value
                          ? EdgeInsets.fromLTRB(10, 0, 10, 20)
                          : EdgeInsets.zero,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey1000
                          : AppThemeData.grey50,
                      child: Column(
                        children: [
                          TextFieldWidget(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            title: "Item Name".tr,
                            hintText: "Enter Item Name".tr,
                            controller: controller.itemNameController.value,
                            onPress: () {},
                          ),
                          TextFieldWidget(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            title: "Description".tr,
                            line: 3,
                            hintText: "Enter Description".tr,
                            controller:
                                controller.itemDescriptionController.value,
                            onPress: () {},
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: DropdownButtonFormField<CategoryModel>(
                              isExpanded: true,
                              onChanged: (value) {
                                controller.selectedCategory.value = value!;
                                controller.getSubCategory(controller
                                    .selectedCategory.value.id
                                    .toString());
                              },
                              value:
                                  controller.selectedCategory.value.id == null
                                      ? null
                                      : controller.selectedCategory.value,
                              items: controller.categoryList.map((item) {
                                return DropdownMenuItem<CategoryModel>(
                                  value: item,
                                  child: TextCustom(
                                      title: item.categoryName.toString()),
                                );
                              }).toList(),
                              validator: (value) => value != null
                                  ? null
                                  : "This field required".tr,
                              icon: Icon(Icons.keyboard_arrow_down_outlined,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey600
                                      : AppThemeData.grey400),
                              borderRadius: BorderRadius.circular(6),
                              dropdownColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey800
                                  : AppThemeData.grey200,
                              focusColor: Colors.transparent,
                              elevation: 0,
                              hint: TextCustom(
                                  title: "Select Category".tr,
                                  fontSize: 14,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey400
                                      : AppThemeData.grey600,
                                  fontFamily: FontFamily.regular),
                              style: TextStyle(
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey200
                                      : AppThemeData.grey800,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                errorStyle: const TextStyle(
                                    fontFamily: FontFamily.regular),
                                isDense: true,
                                filled: true,
                                fillColor: themeChange.isDarkTheme()
                                    ? AppThemeData.grey900
                                    : AppThemeData.grey50,
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: AppThemeData.danger300, width: 1),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: AppThemeData.primary300, width: 1),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: DropdownButtonFormField<SubCategoryModel>(
                              isExpanded: true,
                              onChanged: (value) {
                                controller.selectedSubCategory.value = value!;
                              },
                              value: controller.selectedSubCategory.value.id ==
                                      null
                                  ? null
                                  : controller.selectedSubCategory.value,
                              items: controller.subCategoryList.map((item) {
                                return DropdownMenuItem<SubCategoryModel>(
                                  value: item,
                                  child: TextCustom(
                                      title: item.subCategoryName.toString()),
                                );
                              }).toList(),
                              validator: (value) => value != null
                                  ? null
                                  : "This field required".tr,
                              icon: Icon(Icons.keyboard_arrow_down_outlined,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey600
                                      : AppThemeData.grey400),
                              borderRadius: BorderRadius.circular(6),
                              dropdownColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey800
                                  : AppThemeData.grey200,
                              focusColor: Colors.transparent,
                              elevation: 0,
                              hint: TextCustom(
                                  title: "Select Sub Category".tr,
                                  fontSize: 14,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey400
                                      : AppThemeData.grey600,
                                  fontFamily: FontFamily.regular),
                              style: TextStyle(
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey200
                                      : AppThemeData.grey800,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                errorStyle: const TextStyle(
                                    fontFamily: FontFamily.regular),
                                isDense: true,
                                filled: true,
                                fillColor: themeChange.isDarkTheme()
                                    ? AppThemeData.grey900
                                    : AppThemeData.grey50,
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 16, horizontal: 16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(
                                      color: AppThemeData.danger300, width: 1),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey600
                                          : AppThemeData.grey400,
                                      width: 1),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: AppThemeData.primary300, width: 1),
                                ),
                              ),
                            ),
                          ),
                          TextFieldWidget(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            title: "Food Preparation Time".tr,
                            hintText:
                                "Enter Food Preparation Time (In Minutes)".tr,
                            controller:
                                controller.preparationTimeController.value,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            onPress: () {},
                          ),
                        ],
                      ),
                    ).marginOnly(
                        top: controller.generateVariationDataGenerated.value
                            ? 10
                            : 0)
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: paddingEdgeInsets(vertical: 8),
            child: RoundShapeButton(
              title: "Next".tr,
              buttonColor: areImagesUploaded
                  ? AppThemeData.primary300
                  : themeChange.isDarkTheme()
                      ? AppThemeData.grey800
                      : AppThemeData.grey200,
              buttonTextColor: areImagesUploaded
                  ? AppThemeData.grey50
                  : AppThemeData.grey500,
              onTap: () {
                if (controller.itemDetailsFormKey.currentState!.validate()) {
                  areImagesUploaded
                      ? controller.nextStep()
                      : ShowToastDialog.toast("Please upload item images.".tr);
                }
              },
              size: Size(358, ScreenSize.height(6, context)),
            ),
          ),
        );
      },
    );
  }
}
