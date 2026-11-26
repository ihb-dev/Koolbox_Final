// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../../widget/common_ui.dart';
import '../../../../widget/global_widgets.dart';
import '../../../../widget/text_widget.dart';
import '../../../components/custom_button.dart';
import '../../../components/custom_text_form_field.dart';
import '../../../constant/constants.dart';
import '../../../constant/show_toast.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_them_data.dart';
import '../../../utils/dark_theme_provider.dart';
import '../../../utils/responsive.dart';
import '../controllers/coupon_screen_controller.dart';

class CouponScreenView extends GetView<CouponScreenController> {
  const CouponScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<CouponScreenController>(
      init: CouponScreenController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
            // key: scaffoldKey,
            width: 270,
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(isDrawer: true),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
              Expanded(
                child: Padding(
                  padding: paddingEdgeInsets(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ScreenHeaderCard(
                          icon: Icons.local_offer_rounded,
                          title: controller.title.value.tr,
                          trailing: Constant.checkPermission("Coupons", "isCreate")
                              ? CustomButtonWidget(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  title: "+ Add Coupon".tr,
                                  onPress: () {
                                    controller.setDefaultData();
                                    showDialog(context: context, builder: (context) => const CouponDialog());
                                  },
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          title: "All Coupons".tr,
                          subtitle: "${controller.couponList.length} ${'coupons'.tr}",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Obx(
                                () => SingleChildScrollView(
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
                                            : controller.currentPageCoupons.isEmpty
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
                                                    headingRowColor:
                                                        WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                    columns: [
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.15),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Code".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.08),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Expire".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.10),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Active".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.04),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Coupon Type".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.09),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Commission Type".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.07),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "MinAmount".tr, width: ResponsiveWidget.isMobile(context) ? 85 : Constant.tableWidth(context) * 0.07),
                                                      CommonUI.dataColumnWidget(context,
                                                          columnTitle: "Amount".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.05),
                                                      if (Constant.checkPermission("Coupons", "isUpdate") || Constant.checkPermission("Coupons", "isDelete"))
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.05),
                                                    ],
                                                    rows: controller.currentPageCoupons
                                                        .map((couponModel) => DataRow(cells: [
                                                              DataCell(TextCustom(title: couponModel.title.toString())),
                                                              DataCell(TextCustom(title: couponModel.code.toString())),
                                                              DataCell(TextCustom(title: Constant.timestampToDate(couponModel.expireAt!))),
                                                              DataCell(
                                                                Transform.scale(
                                                                  scale: 0.8,
                                                                  child: CupertinoSwitch(
                                                                    activeTrackColor: AppThemeData.primary500,
                                                                    value: couponModel.active!,
                                                                    onChanged: (value) async {
                                                                      if (Constant.isDemo) {
                                                                        DialogBox.demoDialogBox();
                                                                      } else {
                                                                        if (Constant.checkPermission("Coupons", "isUpdate") == false) {
                                                                          ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                          return;
                                                                        }
                                                                        couponModel.active = value;
                                                                        await FireStoreUtils.updateCoupon(couponModel);
                                                                        controller.getData();
                                                                      }
                                                                    },
                                                                  ),
                                                                ),
                                                              ),
                                                              DataCell(TextCustom(title: couponModel.isFix == true ? 'Fix'.tr : 'Percentage'.tr)),
                                                              DataCell(TextCustom(title: couponModel.isPrivate == true ? "Private".tr : "Public".tr)),
                                                              DataCell(TextCustom(title: Constant.amountShow(amount: couponModel.minAmount.toString()))),
                                                              DataCell(TextCustom(title: Constant.amountShow(amount: couponModel.amount.toString()))),
                                                              if (Constant.checkPermission("Coupons", "isUpdate") || Constant.checkPermission("Coupons", "isDelete"))
                                                                DataCell(
                                                                  Container(
                                                                    alignment: Alignment.center,
                                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                    child: Row(
                                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                                      children: [
                                                                        if (Constant.checkPermission("Coupons", "isUpdate"))
                                                                          InkWell(
                                                                            onTap: () {
                                                                              controller.isEditing.value = true;
                                                                              controller.couponTitleController.value.text = couponModel.title!;
                                                                              controller.couponCodeController.value.text = couponModel.code!;
                                                                              controller.couponMinAmountController.value.text = couponModel.minAmount!;
                                                                              controller.couponAmountController.value.text = couponModel.amount!;
                                                                              controller.isActive.value = couponModel.active!;
                                                                              controller.editingId.value = couponModel.id!;
                                                                              controller.selectedAdminCommissionType.value = couponModel.isFix == true ? 'Fix' : 'Percentage';
                                                                              controller.couponPrivateTyep.value = couponModel.isPrivate == true ? "Private".tr : "Public".tr;
                                                                              controller.expireDateController.value.text = Constant.timestampToDate(couponModel.expireAt!);

                                                                              showDialog(context: context, builder: (context) => const CouponDialog());
                                                                            },
                                                                            child: SvgPicture.asset(
                                                                              "assets/icons/ic_edit.svg",
                                                                              color: AppThemeData.lynch500,
                                                                              height: 16,
                                                                              width: 16,
                                                                            ),
                                                                          ),
                                                                        spaceW(width: 20),
                                                                        if (Constant.checkPermission("Coupons", "isDelete"))
                                                                          InkWell(
                                                                            onTap: () async {
                                                                              if (Constant.isDemo) {
                                                                                DialogBox.demoDialogBox();
                                                                              } else {
                                                                                // controller.removeCoupon(couponModel);
                                                                                bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                                if (confirmDelete) {
                                                                                  controller.removeCoupon(couponModel);
                                                                                }
                                                                              }
                                                                            },
                                                                            child: SvgPicture.asset(
                                                                              "assets/icons/ic_delete.svg",
                                                                              // color: AppThemeData.lynch500,
                                                                              height: 16,
                                                                              width: 16,
                                                                            ),
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                            ]))
                                                        .toList(),
                                                  )),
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
                                                  displayItemCount: controller.pageCouponValue("5"),
                                                  onPageChanged: (page) {
                                                    controller.currentPage.value = page;
                                                    controller.setCouponPagination(controller.totalItemPerPage.value);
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
                                                displayItemCount: controller.pageCouponValue("5"),
                                                onPageChanged: (page) {
                                                  controller.currentPage.value = page;
                                                  controller.setCouponPagination(controller.totalItemPerPage.value);
                                                }),
                                          ),
                                        ],
                                      ),
                                    ),
                            ],
                          ),
                        )
                        // Your widgets here
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CouponDialog extends StatelessWidget {
  const CouponDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CouponScreenController>(
      init: CouponScreenController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: CustomDialog(
            title: controller.title.value,
            widgetList: [
              Column(
                children: [
                  CustomTextFormField(hintText: "Enter Coupon Title".tr, controller: controller.couponTitleController.value, title: "Title".tr),
                  spaceH(),
                  CustomTextFormField(hintText: "Enter Coupon Code".tr, controller: controller.couponCodeController.value, title: "Code".tr),
                  spaceH(),
                  Row(
                    children: [
                      Expanded(
                          child: CustomTextFormField(
                              hintText: "Enter Minimum Amount".tr,
                              controller: controller.couponMinAmountController.value,
                              textInputType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              title: "Minimum Amount".tr)),
                      spaceW(),
                      Expanded(
                          child: CustomTextFormField(
                              hintText: "Enter Amount".tr,
                              textInputType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              controller: controller.couponAmountController.value,
                              title: "Discount".tr)),
                    ],
                  ),
                  spaceH(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextCustom(
                              maxLine: 1,
                              title: "Commission Type".tr,
                              fontFamily: FontFamily.medium,
                              fontSize: 14,
                            ),
                            spaceH(),
                            Obx(
                              () => DropdownButtonFormField(
                                isExpanded: true,
                                style: TextStyle(
                                  fontFamily: FontFamily.medium,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                ),
                                dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                hint: TextCustom(title: "Select Commission Type".tr),
                                onChanged: (String? taxType) {
                                  controller.selectedAdminCommissionType.value = taxType ?? "Fix";
                                },
                                value: controller.selectedAdminCommissionType.value,
                                items: controller.adminCommissionType.map<DropdownMenuItem<String>>((String value) {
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
                      spaceW(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextCustom(
                              maxLine: 1,
                              title: "Coupon Type".tr,
                              fontFamily: FontFamily.medium,
                              fontSize: 14,
                            ),
                            spaceH(),
                            Obx(
                              () => DropdownButtonFormField(
                                borderRadius: BorderRadius.circular(15),
                                isExpanded: true,
                                style: TextStyle(
                                  fontFamily: FontFamily.medium,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                ),
                                dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                hint: TextCustom(title: "Select Coupon Type".tr),
                                onChanged: (String? couponType) {
                                  controller.couponPrivateTyep.value = couponType ?? "Public".tr;
                                },
                                value: controller.couponPrivateTyep.value,
                                items: controller.couponType.map<DropdownMenuItem<String>>((String value) {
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
                                // decoration: Constant.DefaultInputDecorationForDrawerWidgets(context),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  spaceH(),
                  spaceH(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            spaceH(),
                            CustomTextFormField(
                                onPress: () {
                                  controller.selectDate(context);
                                },
                                hintText: "Select coupon expire date".tr,
                                controller: controller.expireDateController.value,
                                title: "Coupon Expire Date".tr),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              spaceH(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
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
                        Transform.scale(
                          scale: 0.8,
                          child: CupertinoSwitch(
                            activeTrackColor: AppThemeData.primary500,
                            value: controller.isActive.value,
                            onChanged: (value) {
                              controller.isActive.value = value;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            bottomWidgetList: [
              CustomButtonWidget(
                title: "Close".tr,
                buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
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
                    if (controller.couponTitleController.value.text.isNotEmpty &&
                        controller.couponCodeController.value.text.isNotEmpty &&
                        controller.couponMinAmountController.value.text.isNotEmpty &&
                        controller.couponAmountController.value.text.isNotEmpty &&
                        controller.expireDateController.value.text.isNotEmpty) {
                      Constant.waitingLoader();
                      if (controller.isEditing.value) {
                        await controller.updateCoupon();
                      } else {
                        await controller.addCoupon();
                      }
                      Get.back();
                      controller.setDefaultData();
                      Navigator.pop(context);
                    } else {
                      ShowToastDialog.errorToast("All fields are required.".tr);
                    }
                  }
                },
              ),
            ],
            controller: controller,
          ),
        );
      },
    );
  }
}
