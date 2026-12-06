import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/my_bank/controllers/my_bank_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_field_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../../../../themes/screen_size.dart';

class AddBankView extends GetView<MyBankController> {
  const AddBankView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: MyBankController(),
      builder: (controller) {
        return Container(
          width: responsive_ui.Responsive.width(100, context),
          height: responsive_ui.Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff1C1C22), const Color(0xff1C1C22)]
                      : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: UiInterface.customAppBar(context, themeChange, "",
                  backgroundColor: Colors.transparent),
              bottomNavigationBar: Padding(
                padding: paddingEdgeInsets(horizontal: 16, vertical: 8),
                child: RoundShapeButton(
                  title: "Add Bank".tr,
                  buttonColor: AppThemeData.primary300,
                  buttonTextColor: AppThemeData.primaryWhite,
                  onTap: () async {
                    if (controller.myBankFormKey.value.currentState!
                        .validate()) {
                      if (controller.editingId.value != "") {
                        controller.updateBankDetail();
                      } else {
                        controller.setBankDetails();
                      }
                      controller.getData();
                      Get.back();
                    }
                  },
                  size: Size(358, ScreenSize.height(6, context)),
                ),
              ),
              body: Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: SingleChildScrollView(
                  child: Form(
                    key: controller.myBankFormKey.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextCustom(
                          title: "Add Bank Account".tr,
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
                              "Provide your bank details to enable withdrawals and payments."
                                  .tr,
                          fontSize: 16,
                          maxLine: 2,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                          fontFamily: FontFamily.regular,
                          textAlign: TextAlign.start,
                        ),
                        spaceH(height: 16),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.bankHolderNameController,
                          hintText: "Enter Bank Holder Name".tr,
                          title: "Bank Holder Name".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.bankAccountNumberController,
                          hintText: "Enter bank account number".tr,
                          title: "Bank Account Number".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.swiftCodeController,
                          hintText: "Enter Swift Code".tr,
                          title: "Swift Code".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.ifscCodeController,
                          hintText: "Enter IFSC Code".tr,
                          title: "IFSC Code".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.bankNameController,
                          hintText: "Enter Bank Name".tr,
                          title: "Bank Name".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.bankBranchCityController,
                          hintText: "Enter Bank Branch City".tr,
                          title: "Bank Branch City".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                        TextFieldWidget(
                          onPress: () {},
                          controller: controller.bankBranchCountryController,
                          hintText: "Enter Bank Branch Country".tr,
                          title: "Bank Branch Country".tr,
                          enable: true,
                          textInputType: TextInputType.text,
                          validator: (value) =>
                              value != null && value.isNotEmpty
                                  ? null
                                  : "This field required".tr,
                        ),
                      ],
                    ),
                  ),
                ),
              )),
        );
      },
    );
  }
}
