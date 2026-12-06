// ignore_for_file: deprecated_member_use, must_be_immutable, depend_on_referenced_packages, use_build_context_synchronously, use_super_parameters

import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/models/document_model.dart';
import 'package:restaurant/app/modules/add_restaurant_screen/controllers/document_verify_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/dependency/dotted_border/dotted_border.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../../../../../constant_widgets/round_shape_button.dart';
import '../../../../../themes/screen_size.dart';

class UploadDocumentView extends GetView<DocumentVerifyController> {
  const UploadDocumentView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: DocumentVerifyController(),
      builder: (controller) {
        return Scaffold(
          appBar: UiInterface.customAppBar(context, themeChange, ""),
          body: SingleChildScrollView(
            child: Padding(
              padding: paddingEdgeInsets(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "Upload Documents".tr,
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
                        "Upload legal documents required for operating your restaurant."
                            .tr,
                    fontSize: 16,
                    maxLine: 2,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey400
                        : AppThemeData.grey600,
                    fontFamily: FontFamily.regular,
                    textAlign: TextAlign.start,
                  ),
                  controller.isLoading.value
                      ? Constant.loader()
                      : ListView.builder(
                          itemCount: controller.documentsList.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            OwnerVerifyDocumentModel verifyDocumentModel =
                                controller.verifyDocumentList[index];
                            DocumentModel documentModel =
                                controller.documentsList[index];
                            return Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  spaceH(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextCustom(
                                        title: "${documentModel.title}".tr,
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey100
                                            : AppThemeData.grey900,
                                        fontFamily: FontFamily.medium,
                                      ),
                                      spaceW(width: 12),
                                      TextCustom(
                                        title: verifyDocumentModel.status ==
                                                "pending"
                                            ? ""
                                            : verifyDocumentModel.status ==
                                                    "uploaded"
                                                ? "Uploaded".tr
                                                : verifyDocumentModel.status ==
                                                        "approved"
                                                    ? "Approved".tr
                                                    : "Rejected".tr,
                                        color: verifyDocumentModel.status ==
                                                "pending"
                                            ? AppThemeData.info300
                                            : verifyDocumentModel.status ==
                                                    "uploaded"
                                                ? AppThemeData.pending300
                                                : verifyDocumentModel.status ==
                                                        "approved"
                                                    ? AppThemeData.success300
                                                    : AppThemeData.danger300,
                                        fontSize: 16,
                                        fontFamily: FontFamily.medium,
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 8),
                                  buildDocumentContainer(
                                    controller: controller,
                                    documentModel: verifyDocumentModel,
                                    index: index,
                                    imageIndex: 0,
                                    themeChange: themeChange,
                                    documentName: documentModel.title ?? "",
                                  ),
                                  if (documentModel.isTwoSide == true)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: buildDocumentContainer(
                                        controller: controller,
                                        documentModel: verifyDocumentModel,
                                        index: index,
                                        imageIndex: 1,
                                        themeChange: themeChange,
                                        documentName: documentModel.title ?? "",
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
              padding: paddingEdgeInsets(vertical: 8),
              child: Row(
                children: [
                  controller.verifyDocumentList.any((doc) =>
                          doc.status == "pending" || doc.status == "rejected")
                      ? Expanded(
                          child: RoundShapeButton(
                            title: "Save".tr,
                            buttonColor: AppThemeData.primary300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () {
                              if (controller.verifyDocumentList
                                  .every((doc) => doc.documentImage!.isEmpty)) {
                                ShowToastDialog.toast(
                                    "Please upload the required legal document images."
                                        .tr);
                              } else {
                                controller.uploadDocument();
                              }
                            },
                            size: Size(0, ScreenSize.height(6, context)),
                          ),
                        )
                      : SizedBox(),
                  controller.verifyDocumentList
                          .every((doc) => doc.status == "approved")
                      ? Expanded(
                          child: RoundShapeButton(
                            title: "Your Document is Approved".tr,
                            buttonColor: AppThemeData.success300,
                            buttonTextColor: AppThemeData.grey50,
                            onTap: () async {},
                            size: Size(0, ScreenSize.height(6, context)),
                          ),
                        )
                      : SizedBox(),
                  controller.verifyDocumentList
                          .any((doc) => doc.status == "uploaded")
                      ? Expanded(
                          child: RoundShapeButton(
                              size: Size(0, ScreenSize.height(6, context)),
                              title: "Check Status".tr,
                              buttonColor: AppThemeData.primary300,
                              buttonTextColor: AppThemeData.primaryWhite,
                              onTap: () async {
                                ShowToastDialog.showLoader(
                                    "Checking verification status...".tr);

                                await controller.getData();

                                bool isUserVerified =
                                    controller.ownerModel.value.isVerified ??
                                        false;

                                bool allDocsApproved = controller
                                        .ownerModel.value.verifyDocument
                                        ?.every(
                                      (doc) => doc.status == "approved",
                                    ) ??
                                    false;

                                ShowToastDialog.closeLoader();

                                if (isUserVerified && allDocsApproved) {
                                  ShowToastDialog.toast(
                                      "Your account has been successfully verified."
                                          .tr);

                                  Get.back(result: true);
                                } else if (!allDocsApproved) {
                                  ShowToastDialog.toast(
                                    "Your documents are under review. Please wait for admin approval."
                                        .tr,
                                  );
                                } else if (!isUserVerified) {
                                  ShowToastDialog.toast(
                                    "Your documents are approved but account verification is pending. Please contact the administrator."
                                        .tr,
                                  );
                                } else {
                                  ShowToastDialog.toast(
                                    "Verification is still in progress. Please check again later."
                                        .tr,
                                  );
                                }
                              }).paddingOnly(left: 12),
                        )
                      : SizedBox(),
                ],
              )),
        );
      },
    );
  }

  Widget buildDocumentContainer({
    required DocumentVerifyController controller,
    required OwnerVerifyDocumentModel documentModel,
    required int index,
    required int imageIndex,
    required DarkThemeProvider themeChange,
    required String documentName,
  }) {
    bool hasImage = documentModel.documentImage != null &&
        documentModel.documentImage!.length > imageIndex &&
        documentModel.documentImage![imageIndex].toString().isNotEmpty;
    return InkWell(
      onTap: () {
        if (documentModel.status == "pending" ||
            documentModel.status == "rejected") {
          controller.documentPickFile(
            source: ImageSource.gallery,
            verifyDocumentModel: documentModel,
            index: index,
            imageIndex: imageIndex,
          );
        }
      },
      child: DottedBorder(
        options: RectDottedBorderOptions(
          dashPattern: const [6, 6, 6, 6],
          strokeWidth: 2,
          padding: EdgeInsets.all(16),
          color: themeChange.isDarkTheme()
              ? AppThemeData.grey600
              : AppThemeData.grey400,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (documentModel.status == "rejected")
              Row(
                children: [
                  TextCustom(
                    title: "Reason : ".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.regular,
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.primaryWhite
                        : AppThemeData.primaryBlack,
                  ),
                  TextCustom(
                    title: documentModel.rejectedReason.toString(),
                    fontSize: 16,
                    fontFamily: FontFamily.medium,
                    color: AppThemeData.danger300,
                  ),
                ],
              ).paddingOnly(bottom: 6),
            hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Constant.hasValidUrl(
                            documentModel.documentImage![imageIndex])
                        ? Image.network(
                            documentModel.documentImage![imageIndex],
                            height: 174,
                            width: 358,
                            fit: BoxFit.fill,
                          )
                        : Image.file(
                            File(documentModel.documentImage![imageIndex]),
                            height: 174,
                            width: 358,
                            fit: BoxFit.fill,
                          ),
                  )
                : Container(
                    width: 358,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.surface1000
                          : AppThemeData.surface50,
                    ),
                    child: Padding(
                      padding: paddingEdgeInsets(),
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 18,
                                width: 18,
                                child: SvgPicture.asset(
                                  "assets/icons/ic_upload.svg",
                                  color: AppThemeData.primary300,
                                ),
                              ),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Upload".tr + " $documentName",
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
                                onTap: () {
                                  controller.documentPickFile(
                                    source: ImageSource.gallery,
                                    verifyDocumentModel: documentModel,
                                    index: index,
                                    imageIndex: imageIndex,
                                  );
                                },
                                size: Size(140, 42),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
