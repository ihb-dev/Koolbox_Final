// ignore_for_file: depend_on_referenced_packages, deprecated_member_use
import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/modules/finance_setting/controllers/payment_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<PaymentController>(
      init: PaymentController(),
      builder: (paymentController) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => controller.isLoading.value
                    ? Padding(
                        padding: paddingEdgeInsets(),
                        child: Constant.loader(),
                      )
                    : SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            spaceH(height: 20),
                            ResponsiveWidget.isDesktop(context)
                                ? Column(
                                    children: [
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "MIDTRANS".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Merchant Id".tr,
                                                      hintText: "Enter Midtrans Merchant Id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransIdController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Client Key".tr,
                                                      hintText: "Enter Midtrans Client  Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransClientKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Secret Key".tr,
                                                      hintText: "Enter Midtrans Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransSecretKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans CallBack URL".tr,
                                                      hintText: "Enter Midtrans CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransCallbackUrlController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: Row(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.active,
                                                                    groupValue: paymentController.isMidTransActive.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isMidTransActive.value = value ?? Status.active;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Active".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                              spaceW(),
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.inactive,
                                                                    groupValue: paymentController.isMidTransActive.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isMidTransActive.value = value ?? Status.inactive;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Inactive".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: Row(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.active,
                                                                    groupValue: paymentController.isMidTransSandBox.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isMidTransSandBox.value = value ?? Status.active;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Test".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                              spaceW(),
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.inactive,
                                                                    groupValue: paymentController.isMidTransSandBox.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isMidTransSandBox.value = value ?? Status.inactive;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Live".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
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
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox()),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox())
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "XENDIT".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Xendit Secret Key".tr,
                                                      hintText: "Enter Xendit Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditSecretKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Xendit CallBack URL".tr,
                                                      hintText: "Enter Xendit CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditCallbackUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: Row(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.active,
                                                                    groupValue: paymentController.isXenditActive.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isXenditActive.value = value ?? Status.active;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Active".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                              spaceW(),
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.inactive,
                                                                    groupValue: paymentController.isXenditActive.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isXenditActive.value = value ?? Status.inactive;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Inactive".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: Row(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.active,
                                                                    groupValue: paymentController.isXenditSandBox.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isXenditSandBox.value = value ?? Status.active;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Test".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
                                                                    color: AppThemeData.textGrey,
                                                                  )
                                                                ],
                                                              ),
                                                              spaceW(),
                                                              Row(
                                                                children: [
                                                                  Radio(
                                                                    value: Status.inactive,
                                                                    groupValue: paymentController.isXenditSandBox.value,
                                                                    onChanged: (value) {
                                                                      paymentController.isXenditSandBox.value = value ?? Status.inactive;
                                                                    },
                                                                    activeColor: AppThemeData.primary500,
                                                                  ),
                                                                  TextCustom(
                                                                    title: "Live".tr,
                                                                    fontFamily: FontFamily.regular,
                                                                    fontSize: 16,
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
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox())
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Paypal".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.paypalNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal Client Id".tr,
                                                      hintText: "Enter paypal client id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalClientKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal Secret Id".tr,
                                                      hintText: "Enter paypal secret id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal CallBack URL".tr,
                                                      hintText: "Enter Paypal CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalCallbackUrlController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      TextCustom(
                                                        title: "Status".tr,
                                                        fontSize: 14,
                                                      ),
                                                      const SizedBox(
                                                        width: 20,
                                                      ),
                                                      FittedBox(
                                                        child: RadioGroup<Status>(
                                                            groupValue: paymentController.isPaypalActive.value,
                                                            onChanged: (value) {
                                                              paymentController.isPaypalActive.value = value ?? Status.active;
                                                            },
                                                            child: Row(
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    Radio(
                                                                      value: Status.active,
                                                                      activeColor: AppThemeData.primary500,
                                                                    ),
                                                                    TextCustom(
                                                                      title: "Active".tr,
                                                                      fontFamily: FontFamily.regular,
                                                                      fontSize: 16,
                                                                      color: AppThemeData.textGrey,
                                                                    )
                                                                  ],
                                                                ),
                                                                spaceW(),
                                                                Row(
                                                                  children: [
                                                                    Radio(
                                                                      value: Status.inactive,
                                                                      activeColor: AppThemeData.primary500,
                                                                    ),
                                                                    TextCustom(
                                                                      title: "Inactive".tr,
                                                                      fontFamily: FontFamily.regular,
                                                                      fontSize: 16,
                                                                      color: AppThemeData.textGrey,
                                                                    )
                                                                  ],
                                                                ),
                                                              ],
                                                            )),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isPaypalSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isPaypalSandBox.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Test".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Live".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "PayStack".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payStackNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayStack Key".tr,
                                                      hintText: "Enter PayStack Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payStackSecretKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayStack Callback URL".tr,
                                                      hintText: "Enter PayStack Callback URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payStackCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isPayStackActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isPayStackActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox()),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox()),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Razorpay".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.razorpayNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay Client Key".tr,
                                                      hintText: "Enter Razorpay client Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpayKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay Secret Id".tr,
                                                      hintText: "Enter Razorpay secret id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpaySecretController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay CallBack URL".tr,
                                                      hintText: "Enter Razorpay CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpayCallbackURLController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isRazorpayActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isRazorpayActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isRazorPaySandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isRazorPaySandBox.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Test".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Live".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Stripe".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.stripeNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe Client Publishable Key".tr,
                                                      hintText: "Enter Stripe Client Publishable Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.clientPublishableKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe Secret Key".tr,
                                                      hintText: "Enter Stripe secret key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.stripeSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe CallBack URL".tr,
                                                      hintText: "Enter Stripe CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.stripeCallbackURLController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isStripeActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isStripeActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isStripeSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isStripeSandBox.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Test".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Live".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "MercadoPogo".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.mercadoPogoNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Mercado PagoAccess Token".tr,
                                                      hintText: "Enter Mercado PagoAccess Token".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.mercadoPogoAccessTokenController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "MercadoPago Callback URL".tr,
                                                      hintText: "Enter MercadoPago Callback URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.mercadoPogoCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isMercadoPogoActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isMercadoPogoActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox()),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox()),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "PayFast".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Key".tr,
                                                      hintText: "Enter PayFast Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastMerchantKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Id".tr,
                                                      hintText: "Enter PayFast ID".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastMerchantIDController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Return url".tr,
                                                      hintText: "Enter PayFast Return url".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastReturnUrlController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Cancel Url".tr,
                                                      hintText: "PayFast Cancel Url".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastCancelUrlController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Notify Url".tr,
                                                      hintText: "Enter Notify Url".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastNotifyUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast CallBack URL".tr,
                                                      hintText: "Enter PayFast CallBack URL".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastCallbackURLController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isPayFastActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isPayFastActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isPayFastSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isPayFastSandBox.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Test".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Live".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Flutter Wave".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.flutterWaveNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Public Key".tr,
                                                      hintText: "Enter FlutterWave Public  Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.flutterWavePublicKeyKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Secret Key".tr,
                                                      hintText: "Enter FlutterWave Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.flutterWaveSecretKeyKeyController.value),
                                                ),
                                                spaceW(width: 16),
                                              ],
                                            ),
                                            spaceH(),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Callback URL".tr,
                                                      hintText: "FlutterWave Callback URL".tr,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.flutterWaveCallbackURLController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isFlutterWaveActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isFlutterWaveActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "SandBox".tr,
                                                          fontSize: 14,
                                                        ),
                                                        const SizedBox(
                                                          width: 20,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isFlutterWaveSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isFlutterWaveSandBox.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Test".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Live".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Cash".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.cashNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isCashActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isCashActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox())
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Wallet".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.walletNameController.value),
                                                ),
                                                spaceW(width: 16),
                                                Obx(
                                                  () => Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        TextCustom(
                                                          title: "Status".tr,
                                                          fontSize: 14,
                                                        ),
                                                        FittedBox(
                                                          child: RadioGroup<Status>(
                                                              groupValue: paymentController.isWalletActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isWalletActive.value = value ?? Status.active;
                                                              },
                                                              child: Row(
                                                                children: [
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.active,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Active".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                  spaceW(),
                                                                  Row(
                                                                    children: [
                                                                      Radio(
                                                                        value: Status.inactive,
                                                                        activeColor: AppThemeData.primary500,
                                                                      ),
                                                                      TextCustom(
                                                                        title: "Inactive".tr,
                                                                        fontFamily: FontFamily.regular,
                                                                        fontSize: 16,
                                                                        color: AppThemeData.textGrey,
                                                                      )
                                                                    ],
                                                                  ),
                                                                ],
                                                              )),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                spaceW(width: 16),
                                                Expanded(child: SizedBox())
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "MIDTRANS".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Merchant Id".tr,
                                                      hintText: "Enter Midtrans Merchant Id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransIdController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Client Key".tr,
                                                      hintText: "Enter Midtrans Client Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransClientKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Secret Key".tr,
                                                      hintText: "Enter Midtrans Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Midtrans Callback URL".tr,
                                                      hintText: "Enter Midtrans Callback URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.midTransCallbackUrlController.value),
                                                )
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: Row(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.active,
                                                              groupValue: paymentController.isMidTransActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isMidTransActive.value = value ?? Status.active;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Active".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                        spaceW(),
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.inactive,
                                                              groupValue: paymentController.isMidTransActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isMidTransActive.value = value ?? Status.inactive;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Inactive".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: Row(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.active,
                                                              groupValue: paymentController.isMidTransSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isMidTransSandBox.value = value ?? Status.active;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Test".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                        spaceW(),
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.inactive,
                                                              groupValue: paymentController.isMidTransSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isMidTransSandBox.value = value ?? Status.inactive;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Live".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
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
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "XENDIT".tr,
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Xendit Secret Key".tr,
                                                      hintText: "Enter Xendit Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Xendit CallBack URL".tr,
                                                      hintText: "Enter Xendit CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.xenditCallbackUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: Row(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.active,
                                                              groupValue: paymentController.isXenditActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isXenditActive.value = value ?? Status.active;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Active".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                        spaceW(),
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.inactive,
                                                              groupValue: paymentController.isXenditActive.value,
                                                              onChanged: (value) {
                                                                paymentController.isXenditActive.value = value ?? Status.inactive;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Inactive".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(width: 20),
                                                  FittedBox(
                                                    child: Row(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.active,
                                                              groupValue: paymentController.isXenditSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isXenditSandBox.value = value ?? Status.active;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Test".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: AppThemeData.textGrey,
                                                            )
                                                          ],
                                                        ),
                                                        spaceW(),
                                                        Row(
                                                          children: [
                                                            Radio(
                                                              value: Status.inactive,
                                                              groupValue: paymentController.isXenditSandBox.value,
                                                              onChanged: (value) {
                                                                paymentController.isXenditSandBox.value = value ?? Status.inactive;
                                                              },
                                                              activeColor: AppThemeData.primary500,
                                                            ),
                                                            TextCustom(
                                                              title: "Live".tr,
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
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
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Paypal".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.paypalNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal Client Id".tr,
                                                      hintText: "Enter paypal client id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalClientKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal Secret Id".tr,
                                                      hintText: "Enter paypal secret id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Paypal CallBack URL".tr,
                                                      hintText: "Enter Paypal CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.paypalCallbackUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                TextCustom(
                                                  title: "Status".tr,
                                                  fontSize: 14,
                                                ),
                                                const SizedBox(
                                                  width: 20,
                                                ),
                                                FittedBox(
                                                  child: RadioGroup<Status>(
                                                      groupValue: paymentController.isPaypalActive.value,
                                                      onChanged: (value) {
                                                        paymentController.isPaypalActive.value = value ?? Status.active;
                                                      },
                                                      child: Row(
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.active,
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Active".tr,
                                                                fontFamily: FontFamily.regular,
                                                                fontSize: 16,
                                                                color: AppThemeData.textGrey,
                                                              )
                                                            ],
                                                          ),
                                                          spaceW(),
                                                          Row(
                                                            children: [
                                                              Radio(
                                                                value: Status.inactive,
                                                                activeColor: AppThemeData.primary500,
                                                              ),
                                                              TextCustom(
                                                                title: "Inactive".tr,
                                                                fontFamily: FontFamily.regular,
                                                                fontSize: 16,
                                                                color: AppThemeData.textGrey,
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )),
                                                )
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isPaypalSandBox.value,
                                                        onChanged: (value) {
                                                          paymentController.isPaypalSandBox.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Test".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Live".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "PayStack".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payStackNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayStack Key".tr,
                                                      hintText: "Enter PayStack Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payStackSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayStack Callback URL".tr,
                                                      hintText: "Enter PayStack Callback URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payStackCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isPayStackActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isPayStackActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Razorpay".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.razorpayNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay Client Key".tr,
                                                      hintText: "Enter Razorpay client Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpayKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay Secret Id".tr,
                                                      hintText: "Enter Razorpay secret id".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpaySecretController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Razorpay CallBack URL".tr,
                                                      hintText: "Enter Razorpay CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.razorpayCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isRazorpayActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isRazorpayActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isRazorPaySandBox.value,
                                                        onChanged: (value) {
                                                          paymentController.isRazorPaySandBox.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(
                                                                  title: "Test".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,
                                                                )
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Live".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Stripe".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.stripeNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe Client Publishable Key".tr,
                                                      hintText: "Enter Stripe Client Publishable Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.clientPublishableKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe Secret Key".tr,
                                                      hintText: "Enter Stripe secret key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.stripeSecretKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Stripe CallBack URL".tr,
                                                      hintText: "Enter Stripe CallBack URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.stripeCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isStripeActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isStripeActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isStripeSandBox.value,
                                                        onChanged: (value) {
                                                          paymentController.isStripeSandBox.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Test".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Live".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "MercadoPogo".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.mercadoPogoNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Mercado PagoAccess Token".tr,
                                                      hintText: "Enter Mercado PagoAccess Token".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.mercadoPogoAccessTokenController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "MercadoPago Callback URL".tr,
                                                      hintText: "Enter MercadoPago Callback URL".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.mercadoPogoCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isMercadoPogoActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isMercadoPogoActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "PayFast".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Key".tr,
                                                      hintText: "Enter PayFast Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastMerchantKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Id".tr,
                                                      hintText: "Enter PayFast ID".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastMerchantIDController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Return url".tr,
                                                      hintText: "Enter PayFast Return url".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastReturnUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Cancel Url".tr,
                                                      hintText: "PayFast Cancel Url".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastCancelUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast Notify Url".tr,
                                                      hintText: "Enter Notify Url".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.payFastNotifyUrlController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "PayFast CallBack URL".tr,
                                                      hintText: "Enter PayFast CallBack URL".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.payFastCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isPayFastActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isPayFastActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isPayFastSandBox.value,
                                                        onChanged: (value) {
                                                          paymentController.isPayFastSandBox.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Test".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Live".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Flutter Wave".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.flutterWaveNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Public Key".tr,
                                                      hintText: "Enter FlutterWave Public  Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.flutterWavePublicKeyKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Secret Key".tr,
                                                      hintText: "Enter FlutterWave Secret Key".tr,
                                                      obscureText: Constant.isDemo ? true : false,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500),
                                                      controller: paymentController.flutterWaveSecretKeyKeyController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "FlutterWave Callback URL".tr,
                                                      hintText: "FlutterWave Callback URL".tr,
                                                      prefix: const Icon(Icons.key, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.flutterWaveCallbackURLController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isFlutterWaveActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isFlutterWaveActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "SandBox".tr,
                                                    fontSize: 14,
                                                  ),
                                                  const SizedBox(
                                                    width: 20,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isFlutterWaveSandBox.value,
                                                        onChanged: (value) {
                                                          paymentController.isFlutterWaveSandBox.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Test".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Live".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Cash".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.cashNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isCashActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isCashActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1,
                                        child: ContainerCustom(
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                        ),
                                      ),
                                      Padding(
                                        padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Wallet".tr.toUpperCase(),
                                              fontFamily: FontFamily.bold,
                                              fontSize: 20,
                                            ),
                                            spaceH(height: 16),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: CustomTextFormField(
                                                      maxLine: 1,
                                                      title: "Name".tr,
                                                      hintText: "Enter name".tr,
                                                      prefix: const Icon(Icons.abc_outlined, color: AppThemeData.lynch500, size: 22),
                                                      controller: paymentController.walletNameController.value),
                                                ),
                                              ],
                                            ),
                                            spaceH(height: 16),
                                            Obx(
                                              () => Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: "Status".tr,
                                                    fontSize: 14,
                                                  ),
                                                  FittedBox(
                                                    child: RadioGroup<Status>(
                                                        groupValue: paymentController.isWalletActive.value,
                                                        onChanged: (value) {
                                                          paymentController.isWalletActive.value = value ?? Status.active;
                                                        },
                                                        child: Row(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.active,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Active".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                            spaceW(),
                                                            Row(
                                                              children: [
                                                                Radio(
                                                                  value: Status.inactive,
                                                                  activeColor: AppThemeData.primary500,
                                                                ),
                                                                TextCustom(title:"Inactive".tr,
                                                                  fontFamily: FontFamily.regular,
                                                                  fontSize: 16,
                                                                  color: AppThemeData.textGrey,)
                                                              ],
                                                            ),
                                                          ],
                                                        )),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                CustomButtonWidget(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  title: "Save".tr,
                                  onPress: () async {
                                    if (Constant.isDemo) {
                                      DialogBox.demoDialogBox();
                                    } else {
                                      controller.savePayment();
                                    }
                                  },
                                ),
                              ],
                            )
                          ],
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
