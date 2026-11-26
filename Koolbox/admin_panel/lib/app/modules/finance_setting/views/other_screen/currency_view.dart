// ignore_for_file: deprecated_member_use

import 'dart:developer';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/finance_setting/controllers/currency_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class CurrencyView extends GetView<CurrencyController> {
  const CurrencyView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<CurrencyController>(
      init: CurrencyController(),
      builder: (controller) {
        return Obx(
          () => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionCard(
                title: "All Currencies".tr,
                trailing: CustomButtonWidget(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  title: " + Add Currency".tr,
                  onPress: () {
                    showDialog(context: context, builder: (context) => const CurrencyDialog());
                  },
                ),
                child: Column(children: [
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
                            : controller.currentPageCurrency.isEmpty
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
                                          columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.12),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Symbol".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.12),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Symbol Side".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.10),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 50 : Constant.tableWidth(context) * 0.07),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : Constant.tableWidth(context) * 0.10),
                                    ],
                                    rows: controller.currentPageCurrency
                                        .map((currencyModel) => DataRow(cells: [
                                              DataCell(TextCustom(title: "${currencyModel.name}")),
                                              DataCell(TextCustom(title: "${currencyModel.symbol}")),
                                              DataCell(TextCustom(title: currencyModel.symbolAtRight == true ? 'Right' : 'Left')),
                                              DataCell(Transform.scale(
                                                scale: 0.8,
                                                child: CupertinoSwitch(
                                                  activeTrackColor: AppThemeData.primary500,
                                                  value: currencyModel.active!,
                                                  onChanged: (value) async {
                                                    if (Constant.isDemo) {
                                                      DialogBox.demoDialogBox();
                                                    } else {
                                                      Constant.waitingLoader();
                                                      currencyModel.active == false ? currencyModel.active = value : currencyModel.active = true;
                                                      bool isSaved = false;
                                                      await FireStoreUtils.updateCurrency(currencyModel).then((va) async {
                                                        int index = controller.currencyList.indexWhere((element) => element.id == currencyModel.id);
                                                        index++;
                                                        log(controller.currencyList.length.toString());

                                                        for (var i = 1; i <= controller.currencyList.length; i++) {
                                                          int j;
                                                          if (i != index) {
                                                            j = i;
                                                            j--;
                                                            controller.currencyList[j].active = false;
                                                            await FireStoreUtils.updateCurrency(controller.currencyList[j]);
                                                            isSaved = true;
                                                          }
                                                        }
                                                        return isSaved;
                                                      });
                                                      if (isSaved) {
                                                        Get.back();
                                                        controller.getData();
                                                        ShowToastDialog.successToast("Currency status updated".tr);
                                                      }
                                                    }
                                                  },
                                                ),
                                              )),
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
                                                          controller.currencyModel.value.id = currencyModel.id;
                                                          controller.currencyModel.value.createdAt = currencyModel.createdAt;
                                                          controller.isActive.value = currencyModel.active!;
                                                          controller.nameController.value.text = currencyModel.name!;
                                                          controller.codeController.value.text = currencyModel.code!;
                                                          controller.symbolController.value.text = currencyModel.symbol!;
                                                          controller.decimalDigitsController.value.text = currencyModel.decimalDigits!.toString();
                                                          controller.symbolAt.value = currencyModel.symbolAtRight == true ? SymbolAt.symbolAtRight : SymbolAt.symbolAtLeft;
                                                          showDialog(context: context, builder: (context) => const CurrencyDialog());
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
                                                            // controller.removeCurrency(currencyModel);
                                                            // controller.getData();
                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                            if (confirmDelete) {
                                                              await controller.removeCurrency(currencyModel);
                                                              controller.getData();
                                                            }
                                                          }
                                                        },
                                                        child: SvgPicture.asset(
                                                          "assets/icons/ic_delete.svg",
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
                                      displayItemCount: controller.pageCurrencyValue("5"),
                                      onPageChanged: (page) {
                                        controller.currentPage.value = page;
                                        controller.setCurrencyPagination(controller.totalItemPerPage.value);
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
                                    displayItemCount: controller.pageCurrencyValue("5"),
                                    onPageChanged: (page) {
                                      controller.currentPage.value = page;
                                      controller.setCurrencyPagination(controller.totalItemPerPage.value);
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

class CurrencyDialog extends StatelessWidget {
  const CurrencyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<CurrencyController>(
      init: CurrencyController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value,
          widgetList: [
            Row(
              children: [
                Expanded(child: CustomTextFormField(hintText: "Enter Currency Name".tr, controller: controller.nameController.value, title: "Currency Name *".tr)),
                spaceW(width: 24),
                Expanded(child: CustomTextFormField(hintText: "Enter decimal point".tr, controller: controller.decimalDigitsController.value, title: "Decimal Point *".tr)),
              ],
            ),
            spaceH(),
            Row(
              children: [
                Expanded(child: CustomTextFormField(hintText: "Enter Currency symbol".tr, controller: controller.symbolController.value, title: "Currency Symbol *".tr)),
                spaceW(width: 24),
                Expanded(child: CustomTextFormField(hintText: "Enter Code".tr, controller: controller.codeController.value, title: "Code *".tr)),
              ],
            ),
            spaceH(),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Status".tr,
                        fontSize: 12,
                      ),
                      spaceH(),
                      Obx(
                        () => Transform.scale(
                          scale: 0.8,
                          child: CupertinoSwitch(
                            activeTrackColor: AppThemeData.primary500,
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
                spaceW(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Symbol At".tr,
                        fontSize: 12,
                      ),
                      spaceH(),
                      FittedBox(
                        child: Row(
                          children: [
                            Row(
                              children: [
                                Radio(
                                  value: SymbolAt.symbolAtLeft.obs,
                                  groupValue: controller.symbolAt.value,
                                  onChanged: (value) {
                                    controller.symbolAt.value = SymbolAt.symbolAtLeft;
                                  },
                                  activeColor: AppThemeData.primary500,
                                ),
                                TextCustom(
                                  title: "Left".tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 14,
                                  color: AppThemeData.textGrey,
                                )
                              ],
                            ),
                            Row(
                              children: [
                                Radio(
                                  value: SymbolAt.symbolAtRight.obs,
                                  groupValue: controller.symbolAt.value,
                                  onChanged: (value) {
                                    controller.symbolAt.value = SymbolAt.symbolAtRight;
                                  },
                                  activeColor: AppThemeData.primary500,
                                ),
                                TextCustom(
                                  title: "Right".tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 14,
                                  color: AppThemeData.textGrey,
                                )
                              ],
                            ),
                          ],
                        ),
                      )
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
                  onPress: () {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.nameController.value.text != "" &&
                          controller.decimalDigitsController.value.text != "" &&
                          controller.symbolController.value.text != "" &&
                          controller.codeController.value.text != "") {
                        controller.isEditing.value ? controller.updateCurrency() : controller.addCurrency();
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
      },
    );
  }
}

enum SymbolAt { symbolAtRight, symbolAtLeft }
