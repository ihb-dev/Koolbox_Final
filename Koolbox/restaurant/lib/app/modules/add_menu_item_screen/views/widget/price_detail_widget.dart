// ignore_for_file: must_be_immutable, use_super_parameters

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/add_menu_item_screen/controllers/add_menu_item_screen_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_field_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/animated_border_container.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../../../../../themes/screen_size.dart';

class PriceDetailWidget extends GetView<AddMenuItemsScreenController> {
  const PriceDetailWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: AddMenuItemsScreenController(),
      builder: (controller) {
        bool isPriceDetailsButtonEnabled =
            controller.areAllDetailsFilledOfPriceDetails();
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            child: Form(
              key: controller.priceDetailsFormKey,
              child: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "Add Price Details".tr,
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
                    spaceH(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextCustom(
                          title: "Price Details ".tr,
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
                                        controller.generatePriceDiscount();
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
                            title: "Price".tr,
                            hintText: "Enter Price".tr,
                            controller: controller.priceController.value,
                            textInputType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*')),
                            ],
                            onPress: () {},
                          ),
                          TextFieldWidget(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey900
                                : AppThemeData.grey100,
                            title: "Max purchase quantity".tr,
                            hintText: "Enter Max purchase quantity".tr,
                            controller: controller.maxQuantityController.value,
                            textInputType: TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(
                                  RegExp("[0-9]")),
                            ],
                            onPress: () {},
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: TextFieldWidget(
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey900
                                      : AppThemeData.grey100,
                                  title: "Discount".tr,
                                  hintText: "Enter Discount".tr,
                                  textInputType:
                                      TextInputType.numberWithOptions(
                                          decimal: true, signed: true),
                                  inputFormatters: <TextInputFormatter>[
                                    FilteringTextInputFormatter.allow(
                                        RegExp("[0-9]")),
                                  ],
                                  controller:
                                      controller.discountController.value,
                                  onPress: () {},
                                ),
                              ),
                              spaceW(width: 20),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: DropdownButtonFormField(
                                    isExpanded: true,
                                    onChanged: (value) {
                                      controller.selectedDiscountType.value =
                                          value!;
                                    },
                                    initialValue: controller
                                            .selectedDiscountType.value.isEmpty
                                        ? null
                                        : controller.selectedDiscountType.value,
                                    items: controller.discountType.map((item) {
                                      return DropdownMenuItem<String>(
                                          value: item,
                                          child: TextCustom(title: item));
                                    }).toList(),
                                    validator: (value) => value != null
                                        ? null
                                        : "This field required".tr,
                                    icon: Icon(
                                        Icons.keyboard_arrow_down_outlined,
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
                                        title: "Discount Type".tr,
                                        fontSize: 14,
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey200
                                            : AppThemeData.grey800,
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
                                      contentPadding:
                                          const EdgeInsets.symmetric(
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
                                            color: AppThemeData.danger300,
                                            width: 1),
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
                                            color: AppThemeData.primary300,
                                            width: 1),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).marginOnly(
                        top: controller.generateVariationDataGenerated.value
                            ? 10
                            : 0),
                    // Product-wise tax multi-select — only rendered when admin
                    // has enabled product-wise tax mode. We gate on the plain
                    // String `Constant.taxMode` OUTSIDE of Obx so GetX does
                    // not complain about an Obx with no observable reads when
                    // mode is "order_wise" (the early-return branch).
                    if (Constant.taxMode == 'product_wise')
                      Obx(() {
                        final options = controller.productWiseTaxOptions;
                        final selected = controller.selectedTaxes;
                        final isDark = themeChange.isDarkTheme();
                        return Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  TextCustom(
                                    title: "Taxes".tr,
                                    color: isDark
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                    fontFamily: FontFamily.medium,
                                  ),
                                  const SizedBox(width: 8),
                                  TextCustom(
                                    title: "(Select one or more)".tr,
                                    fontSize: 12,
                                    color: isDark
                                        ? AppThemeData.grey400
                                        : AppThemeData.grey600,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (options.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppThemeData.grey900
                                        : AppThemeData.grey50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? AppThemeData.grey800
                                          : AppThemeData.grey200,
                                    ),
                                  ),
                                  child: TextCustom(
                                    title:
                                        "No product-wise taxes available. Ask admin to add them."
                                            .tr,
                                    fontSize: 13,
                                    color: isDark
                                        ? AppThemeData.grey400
                                        : AppThemeData.grey600,
                                  ),
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: options.map((tax) {
                                    final isSelected =
                                        selected.any((t) => t.id == tax.id);
                                    final label = tax.isFix == true
                                        ? "${tax.name ?? ''} (${tax.value ?? '0'})"
                                        : "${tax.name ?? ''} (${tax.value ?? '0'}%)";
                                    return FilterChip(
                                      label: Text(label),
                                      selected: isSelected,
                                      showCheckmark: true,
                                      selectedColor: AppThemeData.primary100,
                                      checkmarkColor: AppThemeData.primary500,
                                      backgroundColor: isDark
                                          ? AppThemeData.grey900
                                          : AppThemeData.grey50,
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? AppThemeData.primary500
                                            : (isDark
                                                ? AppThemeData.grey200
                                                : AppThemeData.grey800),
                                        fontFamily: FontFamily.medium,
                                      ),
                                      side: BorderSide(
                                        color: isSelected
                                            ? AppThemeData.primary300
                                            : (isDark
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey300),
                                      ),
                                      onSelected: (on) {
                                        if (on) {
                                          // Add if not present (dedupe by id).
                                          if (!selected
                                              .any((t) => t.id == tax.id)) {
                                            selected.add(tax);
                                          }
                                        } else {
                                          selected.removeWhere(
                                              (t) => t.id == tax.id);
                                        }
                                      },
                                    );
                                  }).toList(),
                                ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: paddingEdgeInsets(vertical: 8),
            child: RoundShapeButton(
              title: "Next".tr,
              buttonColor: isPriceDetailsButtonEnabled
                  ? AppThemeData.primary300
                  : themeChange.isDarkTheme()
                      ? AppThemeData.grey800
                      : AppThemeData.grey200,
              buttonTextColor: isPriceDetailsButtonEnabled
                  ? AppThemeData.grey50
                  : AppThemeData.grey500,
              onTap: () {
                if (controller.priceDetailsFormKey.currentState!.validate()) {
                  final priceText =
                      controller.priceController.value.text.trim();
                  final discountText =
                      controller.discountController.value.text.trim();
                  final double price = double.tryParse(priceText) ?? 0;
                  final double discount = double.tryParse(discountText) ?? 0;

                  if (price <= 0) {
                    ShowToastDialog.toast(
                        "Price cannot be zero or negative.".tr);
                    return;
                  }

                  if (discount > 0) {
                    double finalPrice = price;
                    if (controller.selectedDiscountType.value == "Fixed") {
                      if (discount >= price) {
                        ShowToastDialog.toast(
                            "Enter a valid discount less than the price.".tr);
                        return;
                      }
                      finalPrice = price - discount;
                    } else if (controller.selectedDiscountType.value ==
                        "Percentage") {
                      if (discount >= 100) {
                        ShowToastDialog.toast(
                            "Maximum allowed discount is 99%.".tr);
                        return;
                      }
                      finalPrice = price - ((price * discount) / 100);
                    }
                    if (finalPrice <= 0) {
                      ShowToastDialog.toast(
                          "Final price after discount must be greater than zero."
                              .tr);
                      return;
                    }
                  }
                  if (isPriceDetailsButtonEnabled) {
                    controller.nextStep();
                  }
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
