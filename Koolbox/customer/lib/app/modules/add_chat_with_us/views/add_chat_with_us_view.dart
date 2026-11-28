import 'dart:io';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_field_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/dependency/dotted_border/dotted_border.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/add_chat_with_us_controller.dart';
import 'package:customer/themes/responsive.dart';

class AddChatWithUsView extends GetView<AddChatWithUsController> {
  const AddChatWithUsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        autoRemove: false,
        init: AddChatWithUsController(),
        builder: (controller) {
          return Container(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      stops: const [0.1, 0.3],
                      colors: themeChange.isDarkTheme()
                          ? [
                              AppThemeData.darkBackground,
                              AppThemeData.darkSurface
                            ]
                          : [
                              AppThemeData.lightBackground,
                              AppThemeData.lightSurface
                            ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter)),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: UiInterface.customAppBar(context, themeChange, "",
                    backgroundColor: Colors.transparent),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Chat with Us".tr,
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
                              "Tell us about your issue and upload a related image. Our support team will get back to you soon."
                                  .tr,
                          fontSize: 16,
                          maxLine: 3,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                          fontFamily: FontFamily.regular,
                          textAlign: TextAlign.start,
                        ),
                        spaceH(height: 22),
                        TextCustom(
                          title: "Share Product Images".tr,
                          fontSize: 14,
                          maxLine: 1,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                          textAlign: TextAlign.start,
                        ),
                        spaceH(height: 8),
                        (controller.chatImages.isNotEmpty)
                            ? InkWell(
                                onTap: () {
                                  controller.pickMultipleImages();
                                },
                                child: DottedBorder(
                                  options: RoundedRectDottedBorderOptions(
                                    dashPattern: const [6, 6],
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.primaryWhite
                                        : AppThemeData.primaryBlack,
                                    radius: Radius.circular(12),
                                  ),
                                  child: Container(
                                    height: Responsive.height(30, context),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.primaryBlack
                                          : AppThemeData.primaryWhite,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Obx(
                                      () => GridView.builder(
                                        padding: const EdgeInsets.all(8),
                                        itemCount: controller.chatImages.length,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          mainAxisSpacing: 5,
                                          crossAxisSpacing: 5,
                                        ),
                                        itemBuilder: (context, index) {
                                          return Stack(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Image.file(
                                                  File(controller
                                                      .chatImages[index]),
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                ),
                                              ),
                                              Positioned(
                                                right: 4,
                                                top: 4,
                                                child: InkWell(
                                                  onTap: () {
                                                    controller.chatImages
                                                        .removeAt(index);
                                                  },
                                                  child: CircleAvatar(
                                                    radius: 10,
                                                    backgroundColor: Colors
                                                        .black
                                                        .withValues(alpha: 0.6),
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 14,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : InkWell(
                                onTap: () {
                                  controller.pickMultipleImages();
                                },
                                child: DottedBorder(
                                  options: RoundedRectDottedBorderOptions(
                                    dashPattern: const [6, 6, 6, 6],
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.primaryWhite
                                        : AppThemeData.primaryBlack,
                                    radius: Radius.circular(12),
                                  ),
                                  child: Container(
                                    height: Responsive.height(25, context),
                                    width: MediaQuery.of(context).size.width,
                                    decoration: BoxDecoration(
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.primaryBlack
                                            : AppThemeData.primaryWhite,
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(12))),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          "assets/icons/ic_gallary.svg",
                                          colorFilter: ColorFilter.mode(
                                              AppThemeData.grey500,
                                              BlendMode.srcIn),
                                        ),
                                        spaceH(height: 6),
                                        TextCustom(
                                          title: "choose Image".tr,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey300
                                              : AppThemeData.grey600,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                        spaceH(height: 22),
                        TextFieldWidget(
                          title: "Product Issue".tr,
                          hintText: "Enter Your Product Issue".tr,
                          //validator: (value) => value != null && value.isNotEmpty ? null : "This field required".tr,
                          controller: controller.issueController.value,
                          onPress: () {},
                          readOnly: true,
                        ),
                        spaceH(height: 8),
                      ],
                    ),
                  ),
                ),
                bottomNavigationBar: Padding(
                  padding: paddingEdgeInsets(vertical: 8, horizontal: 16),
                  child: RoundShapeButton(
                    title: "Submit".tr,
                    buttonColor: AppThemeData.orange300,
                    buttonTextColor: AppThemeData.primaryWhite,
                    onTap: () {
                      controller.saveHelpSupportChat();
                    },
                    size: Size(Responsive.width(45, context), 52),
                  ),
                ),
              ));
        });
  }
}
