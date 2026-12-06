// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:driver/app/models/document_model.dart';
import 'package:driver/app/modules/my_documents/controllers/my_documents_controller.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/network_image_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/container_custom.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';

class MyDocumentsView extends GetView<MyDocumentController> {
  const MyDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: MyDocumentController(),
      builder: (controller) {
        return Container(
          width: Responsive.width(100, context),
          height: Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff01190B), const Color(0xff1C1C22)]
                      : [const Color(0xffE6FEF1), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              leading: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Padding(
                  padding: paddingEdgeInsets(horizontal: 0, vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey900
                          : AppThemeData.grey100,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 3),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: themeChange.isDarkTheme()
                            ? AppThemeData.grey100
                            : AppThemeData.grey900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            body: SingleChildScrollView(
              child: Obx(
                () => Padding(
                    padding: paddingEdgeInsets(),
                    child: controller.isLoading.value
                        ? Constant.loader()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              spaceH(height: 24),
                              TextCustom(
                                title: "My Documents".tr,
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
                                    "View and manage your linked bank accounts for withdrawals and transactions."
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextCustom(
                                    title: "Documents".tr,
                                    fontSize: 16,
                                    fontFamily: FontFamily.regular,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                  ),
                                ],
                              ),
                              spaceH(height: 8),
                              ContainerCustomSub(
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount:
                                      controller.verifyDocumentList.length,
                                  itemBuilder: (context, index) {
                                    bool isVerified = controller
                                                .verifyDocumentList[index]
                                                .isVerify ==
                                            true &&
                                        (controller.verifyDocumentList[index]
                                                .documentImage?.isNotEmpty ??
                                            false);
                                    return Padding(
                                      padding: paddingEdgeInsets(
                                          vertical: 4, horizontal: 0),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            height: 44,
                                            width: 44,
                                            padding: paddingEdgeInsets(
                                                horizontal: 10, vertical: 10),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                    width: 1,
                                                    color:
                                                        AppThemeData.grey300)),
                                            child: SvgPicture.asset(
                                              "assets/icons/ic_idproof.svg",
                                              width: 24,
                                              height: 24,
                                            ),
                                          ),
                                          spaceW(),
                                          Expanded(
                                            child:
                                                FutureBuilder<DocumentModel?>(
                                              future: FireStoreUtils
                                                  .getDocument(controller
                                                      .verifyDocumentList[index]
                                                      .documentId
                                                      .toString()),
                                              builder: (context,
                                                  AsyncSnapshot<DocumentModel?>
                                                      snapshot) {
                                                if (!snapshot.hasData) {
                                                  return Container();
                                                }
                                                DocumentModel documentModel =
                                                    snapshot.data!;
                                                return TextCustom(
                                                  title: documentModel.title
                                                      .toString(),
                                                  fontSize: 14,
                                                  maxLine: 2,
                                                  textAlign: TextAlign.start,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                );
                                              },
                                            ),
                                          ),
                                          spaceW(width: 8),
                                          Container(
                                            height: 30,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              color: isVerified
                                                  ? (themeChange.isDarkTheme()
                                                      ? AppThemeData.success600
                                                      : AppThemeData.success50)
                                                  : (themeChange.isDarkTheme()
                                                      ? AppThemeData.pending600
                                                      : AppThemeData.pending50),
                                            ),
                                            alignment: Alignment.center,
                                            child: TextCustom(
                                              title: isVerified
                                                  ? "Verified"
                                                  : "Not Verified",
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: isVerified
                                                  ? AppThemeData.success300
                                                  : AppThemeData.pending500,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () {
                                              if (controller
                                                          .verifyDocumentList[
                                                              index]
                                                          .documentImage ==
                                                      null ||
                                                  controller
                                                      .verifyDocumentList[index]
                                                      .documentImage!
                                                      .isEmpty) {
                                                ShowToastDialog.showToast(
                                                    "No document image uploaded yet."
                                                        .tr);
                                                return;
                                              }
                                              showDialog(
                                                context: context,
                                                barrierDismissible: true,
                                                builder:
                                                    (BuildContext context) {
                                                  return Dialog(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12)),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SizedBox(
                                                            height: 180,
                                                            width:
                                                                double.infinity,
                                                            child:
                                                                NetworkImageWidget(
                                                              borderRadius: 12,
                                                              progressIndicator:
                                                                  Center(
                                                                child: Constant
                                                                    .loader(),
                                                              ),
                                                              imageUrl: controller
                                                                  .verifyDocumentList[
                                                                      index]
                                                                  .documentImage![
                                                                      0]
                                                                  .toString()
                                                                  .trim(),
                                                              isProfile: false,
                                                            )),
                                                        if (controller
                                                                    .verifyDocumentList[
                                                                        index]
                                                                    .isTwoSide ==
                                                                true &&
                                                            controller
                                                                    .verifyDocumentList[
                                                                        index]
                                                                    .documentImage!
                                                                    .length >
                                                                1)
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    top: 10),
                                                            child: SizedBox(
                                                                height: 180,
                                                                width: double
                                                                    .infinity,
                                                                child:
                                                                    NetworkImageWidget(
                                                                  borderRadius:
                                                                      12,
                                                                  progressIndicator:
                                                                      Center(
                                                                    child: Constant
                                                                        .loader(),
                                                                  ),
                                                                  imageUrl: controller
                                                                      .verifyDocumentList[
                                                                          index]
                                                                      .documentImage![
                                                                          1]
                                                                      .toString()
                                                                      .trim(),
                                                                  isProfile:
                                                                      false,
                                                                )),
                                                          ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: Container(
                                              height: 38,
                                              width: 38,
                                              padding: paddingEdgeInsets(
                                                  horizontal: 10, vertical: 10),
                                              decoration: BoxDecoration(
                                                  color:
                                                      themeChange.isDarkTheme()
                                                          ? AppThemeData
                                                              .secondary600
                                                          : AppThemeData
                                                              .secondary50,
                                                  shape: BoxShape.circle),
                                              child: SvgPicture.asset(
                                                "assets/icons/ic_eye.svg",
                                                color:
                                                    AppThemeData.secondary300,
                                              ),
                                            ),
                                          ),
                                          spaceW(),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          )),
              ),
            ),
          ),
        );
      },
    );
  }
}
