// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/finance_setting/controllers/tax_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/country_list.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class TaxView extends GetView {
  const TaxView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<TaxController>(
      init: TaxController(),
      builder: (controller) {
        return Obx(
          () => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ─── Tax Calculation Mode setting (dedicated top card) ───
              _TaxModeSettingCard(controller: controller, themeChange: themeChange),
              spaceH(height: 16),
              SectionCard(
                title: "All Taxes".tr,
                trailing: CustomButtonWidget(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  title: "+ Add Tax".tr,
                  onPress: () {
                    controller.setDefaultData();
                    showDialog(context: context, builder: (context) => const TaxDialog());
                  },
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: Constant.tableWidth(context),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: controller.isLoading.value
                            ? Padding(
                                padding: paddingEdgeInsets(),
                                child: Constant.loader(),
                              )
                            : controller.currentPageTax.isEmpty
                                ? TextCustom(
                                    title: "No Data available".tr,
                                    textAlign: TextAlign.center,
                                  )
                                : DataTable(
                                    horizontalMargin: 20,
                                    columnSpacing: 30,
                                    dataRowMaxHeight: 65,
                                    headingRowHeight: 65,
                                    border: TableBorder.all(
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                    columns: [
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.13),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Tax Amount".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.13),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Country".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.10),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 60 : Constant.tableWidth(context) * 0.10),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Multiple Type".tr, width: ResponsiveWidget.isMobile(context) ? 60 : Constant.tableWidth(context) * 0.10),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 50 : Constant.tableWidth(context) * 0.08),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : Constant.tableWidth(context) * 0.08),
                                    ],
                                    rows: controller.currentPageTax
                                        .map((taxModel) => DataRow(cells: [
                                              DataCell(TextCustom(title: "${taxModel.name}")),
                                              DataCell(
                                                TextCustom(
                                                  title: Constant.amountShow(amount: taxModel.value.toString()),
                                                ),
                                              ),
                                              DataCell(TextCustom(title: "${taxModel.country}")),
                                              DataCell(TextCustom(title: taxModel.isFix! ? "Fix" : "Percentage")),
                                              DataCell(TextCustom(
                                                title: controller.displayTaxType(taxModel.type.toString()),
                                              )),
                                              DataCell(
                                                Transform.scale(
                                                  scale: 0.8,
                                                  child: CupertinoSwitch(
                                                      activeColor: AppThemeData.primary500,
                                                      value: taxModel.active!,
                                                      onChanged: (value) async {
                                                        if (Constant.isDemo) {
                                                          DialogBox.demoDialogBox();
                                                        } else {
                                                          taxModel.active = value;
                                                          await FireStoreUtils.updateTax(taxModel);
                                                          int index = controller.taxList.indexWhere((e) => e.id == taxModel.id);
                                                          if (index != -1) {
                                                            controller.taxList[index] = taxModel;
                                                            controller.taxList.refresh();
                                                          }
                                                        }
                                                      }),
                                                ),
                                              ),
                                              DataCell(
                                                Container(
                                                  alignment: Alignment.center,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          controller.isEditing.value = true;
                                                          controller.taxModel.value.id = taxModel.id;
                                                          controller.isActive.value = taxModel.active!;
                                                          controller.selectedCountry.value = taxModel.country!;
                                                          controller.selectedTaxType.value = taxModel.isFix == true ? "Fix" : "Percentage";
                                                          controller.taxNameController.value.text = taxModel.name!;
                                                          controller.taxAmountController.value.text = taxModel.value!;
                                                          showDialog(context: context, builder: (context) => const TaxDialog());
                                                        },
                                                        child: SvgPicture.asset(
                                                          "assets/icons/ic_edit.svg",
                                                          color: AppThemeData.lynch400,
                                                          height: 16,
                                                          width: 16,
                                                        ),
                                                      ),
                                                      spaceW(width: 20),
                                                      InkWell(
                                                        onTap: () async {
                                                          if (Constant.isDemo) {
                                                            DialogBox.demoDialogBox();
                                                          } else {
                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                            if (confirmDelete) {
                                                              await controller.removeTax(taxModel);
                                                              controller.getData();
                                                            }
                                                          }
                                                        },
                                                        child: SvgPicture.asset(
                                                          "assets/icons/ic_delete.svg",
                                                          // color: AppThemeData.lynch400,
                                                          height: 16,
                                                          width: 16,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ]))
                                        .toList()),
                      ),
                    ),
                  ),
                  spaceH(),
                  ResponsiveWidget.isMobile(context)
                      ? SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Visibility(
                            visible: controller.totalPage.value > 1,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: WebPagination(
                                      currentPage: controller.currentPage.value,
                                      totalPage: controller.totalPage.value,
                                      displayItemCount: controller.pageTaxValue("5"),
                                      onPageChanged: (page) {
                                        controller.currentPage.value = page;
                                        controller.setTaxPagination(controller.totalItemPerPage.value);
                                      }),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Visibility(
                          visible: controller.totalPage.value > 1,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: WebPagination(
                                    currentPage: controller.currentPage.value,
                                    totalPage: controller.totalPage.value,
                                    displayItemCount: controller.pageTaxValue("5"),
                                    onPageChanged: (page) {
                                      controller.currentPage.value = page;
                                      controller.setTaxPagination(controller.totalItemPerPage.value);
                                    }),
                              ),
                            ],
                          ),
                        ),
                ]),
              )
            ]),
          ),
        );
      },
    );
  }
}

class TaxDialog extends StatelessWidget {
  const TaxDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<TaxController>(
        init: TaxController(),
        builder: (controller) {
          return CustomDialog(
            title: controller.title.value,
            widgetList: [
              Row(
                children: [
                  Expanded(child: CustomTextFormField(hintText: "Enter Tax Name".tr, controller: controller.taxNameController.value, title: "Tax Name *".tr)),
                  spaceW(width: 24),
                  Expanded(
                      child: CustomTextFormField(
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          textInputType: TextInputType.number,
                          hintText: "Enter Tax Amount".tr,
                          controller: controller.taxAmountController.value,
                          title: "Tax Amount *".tr)),
                ],
              ),
              spaceH(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Tax Type *".tr,
                          fontSize: 12,
                        ),
                        spaceH(height: 10),
                        Obx(
                          () => DropdownButtonFormField(
                            isExpanded: true,
                            style: TextStyle(
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                            ),
                            dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                            hint: TextCustom(title: "Select Tax Type".tr),
                            onChanged: (String? taxType) {
                              controller.selectedTaxType.value = taxType ?? "Fix";
                            },
                            value: controller.selectedTaxType.value,
                            items: controller.taxType.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem(
                                value: value,
                                child: TextCustom(
                                  title: value.tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 16,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                ),
                              );
                            }).toList(),
                            decoration: Constant.DefaultInputDecoration(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  spaceW(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Country *".tr,
                          fontSize: 12,
                        ),
                        spaceH(height: 10),
                        Obx(
                          () => DropdownButtonFormField(
                            isExpanded: true,
                            style: TextStyle(
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                            ),
                            dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                            hint: TextCustom(title: "Select Tax Country".tr),
                            onChanged: (String? taxType) {
                              controller.selectedCountry.value = taxType ?? "India";
                            },
                            value: controller.selectedCountry.value,
                            items: countryList.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem(
                                value: value,
                                child: TextCustom(
                                  title: value.tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 16,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                ),
                              );
                            }).toList(),
                            decoration: Constant.DefaultInputDecoration(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              spaceH(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Multiple Tax Type *".tr,
                          fontSize: 12,
                        ),
                        SizedBox(height: 10),
                        Obx(
                          () => DropdownButtonFormField<String>(
                            isExpanded: true,
                            style: TextStyle(
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                            ),
                            dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                            decoration: Constant.DefaultInputDecoration(context),
                            hint: TextCustom(title: "Select Multiple Tax Type".tr),
                            value: controller.selectedMultipleTaxType.value,
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                controller.selectedMultipleTaxType.value = newValue;
                              }
                            },
                            items: controller.multipleTaxType.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: TextCustom(
                                  title: value.tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 16,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  spaceW(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Status".tr,
                          fontSize: 12,
                        ),
                        spaceH(height: 6),
                        Obx(
                          () => Transform.scale(
                            scale: 0.8,
                            child: CupertinoSwitch(
                              activeColor: AppThemeData.primary500,
                              value: controller.isActive.value,
                              onChanged: (value) {
                                controller.isActive.value = value;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            bottomWidgetList: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtonWidget(
                    title: "Close".tr,
                    buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                    onPress: () {
                      controller.setDefaultData();
                      Navigator.pop(context);
                    },
                  ),
                  spaceW(),
                  CustomButtonWidget(
                    title: "Save".tr,
                    onPress: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        if (controller.taxNameController.value.text.isNotEmpty && controller.taxAmountController.value.text.isNotEmpty) {
                          if (controller.isEditing.value) {
                            await controller.updateTax();
                          } else {
                            await controller.addTax();
                          }
                          controller.setDefaultData();
                          Get.back();
                        } else {
                          ShowToastDialog.errorToast("All fields are required.".tr);
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
            controller: controller,
          );
        });
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Tax Calculation Mode card — sits at the top of the Tax screen and lets
// admins toggle between order-wise (apply restaurant taxes to the order
// subtotal) and product-wise (each product carries its own tax).
// ─────────────────────────────────────────────────────────────────────────
class _TaxModeSettingCard extends StatelessWidget {
  final TaxController controller;
  final DarkThemeProvider themeChange;

  const _TaxModeSettingCard({required this.controller, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final bool isDark = themeChange.isDarkTheme();

    return ContainerCustom(
      padding: const EdgeInsets.all(20),
      // Obx wraps the reactive region so Rx reads inside (taxMode,
      // isSavingTaxMode) are tracked by GetX. Without this, the outer Obx
      // in TaxView does not see reads happening inside a child widget's
      // own build() call and the UI won't update on selection.
      child: Obx(() {
        final bool isProduct = controller.taxMode.value == 'product_wise';
        final bool isSaving = controller.isSavingTaxMode.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: icon + title + subtitle.
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppThemeData.primary900.withOpacity(0.35) : AppThemeData.primary50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_outlined, color: AppThemeData.primary500, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: "Tax Calculation Mode".tr,
                        fontSize: 16,
                        fontFamily: FontFamily.bold,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: "Choose how taxes are applied across the platform.".tr,
                        fontSize: 12,
                        color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch400,
                      ),
                    ],
                  ),
                ),
                if (isSaving)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppThemeData.primary500),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            // Two segmented option cards. MediaQuery (not LayoutBuilder) to avoid
            // re-layout cascades inside the parent SingleChildScrollView.
            Builder(builder: (context) {
              final bool compact = MediaQuery.of(context).size.width < 720;
              final order = _ModeOption(
                isDark: isDark,
                selected: !isProduct,
                icon: Icons.receipt_outlined,
                title: "Order-wise".tr,
                subtitle: "All active Restaurant-type taxes apply to each order's subtotal.".tr,
                onTap: isSaving ? null : () => controller.saveTaxMode('order_wise'),
              );
              final product = _ModeOption(
                isDark: isDark,
                selected: isProduct,
                icon: Icons.sell_outlined,
                title: "Product-wise".tr,
                subtitle: "Restaurants pick one tax per product. Delivery & packaging taxes are unaffected.".tr,
                onTap: isSaving ? null : () => controller.saveTaxMode('product_wise'),
              );
              if (compact) {
                return Column(children: [order, const SizedBox(height: 12), product]);
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: order),
                    const SizedBox(width: 12),
                    Expanded(child: product),
                  ],
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final bool isDark;
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ModeOption({
    required this.isDark,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = selected
        ? AppThemeData.primary500
        : (isDark ? AppThemeData.lynch800 : AppThemeData.lynch100);
    final Color bgColor = selected
        ? (isDark ? AppThemeData.primary900.withOpacity(0.25) : AppThemeData.primary50)
        : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected
                  ? AppThemeData.primary500
                  : (isDark ? AppThemeData.lynch200 : AppThemeData.lynch500),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: TextCustom(
                          title: title,
                          fontSize: 15,
                          fontFamily: FontFamily.semiBold,
                          color: selected
                              ? AppThemeData.primary500
                              : (isDark ? AppThemeData.lynch100 : AppThemeData.lynch900),
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.check_circle, size: 16, color: AppThemeData.primary500),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  TextCustom(
                    title: subtitle,
                    fontSize: 12,
                    maxLine: 3,
                    color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch400,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
