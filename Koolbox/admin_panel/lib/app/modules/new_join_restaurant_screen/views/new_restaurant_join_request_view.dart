// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/documents_model.dart';
import 'package:admin_panel/app/modules/new_join_restaurant_screen/controllers/new_restaurant_join_request_controller.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/utils/screen_size.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class NewRestaurantJoinRequestScreenView extends GetView<NewRestaurantJoinRequestController> {
  const NewRestaurantJoinRequestScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<NewRestaurantJoinRequestController>(
      init: NewRestaurantJoinRequestController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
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
                      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ScreenHeaderCard(
                          icon: Icons.how_to_reg_rounded,
                          title: controller.title.value.tr,
                          trailing: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              NumberOfRowsDropDown(controller: controller),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          title: "Pending Join Requests".tr,
                          child: Column(children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth:
                                      MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 320 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: controller.isLoading.value
                                      ? Padding(
                                          padding: paddingEdgeInsets(),
                                          child: Constant.loader(),
                                        )
                                      : controller.currentPageVerifyOwner.isEmpty
                                          ? Center(
                                              child: TextCustom(
                                              title: "No Data available".tr,
                                              textAlign: TextAlign.center,
                                            ).paddingSymmetric(vertical: 100))
                                          : DataTable(
                                              horizontalMargin: 20,
                                              columnSpacing: 30,
                                              dataRowMaxHeight: 65,
                                              headingRowHeight: 65,
                                              border: TableBorder.all(
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Owner  Name".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.20),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Owner Email".tr, width: ResponsiveWidget.isMobile(context) ? 250 : MediaQuery.of(context).size.width * 0.25),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Document Verify".tr, width: ResponsiveWidget.isMobile(context) ? 140 : MediaQuery.of(context).size.width * 0.1),
                                              ],
                                              rows: controller.currentPageVerifyOwner
                                                  .map((user) => DataRow(cells: [
                                                        DataCell(TextCustom(title: user.fullNameString().isEmpty ? "N/A" : user.fullNameString())),
                                                        DataCell(TextCustom(
                                                            title: user.email == null || user.email!.isEmpty ? "N/A" : Constant.maskEmail(email: user.email.toString()))),
                                                        DataCell(CustomButtonWidget(
                                                          title: "Unverified".tr,
                                                          buttonColor: AppThemeData.danger300,
                                                          height: 42,
                                                          width: 130,
                                                          radius: 50,
                                                          onPress: () {
                                                            if (Constant.checkPermission("New Restaurant Join Request", "isUpdate") == false) {
                                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                              return;
                                                            }
                                                            controller.getArgument(user);
                                                            if (user.verifyDocument != null && user.verifyDocument!.isNotEmpty) {
                                                              showDialog(context: context, builder: (context) => const VerifyRestaurantDialog());
                                                            } else {
                                                              ShowToastDialog.errorToast("Owner Not Uploaded Document".tr);
                                                            }
                                                          },
                                                        )),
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
                                                displayItemCount: controller.pageValue("5"),
                                                onPageChanged: (page) {
                                                  // if (controller.currentPage.value < 1 || controller.currentPage.value > controller.totalPage.value) {
                                                  //   controller.currentPage.value = 1; // Reset to the first page if out of bounds
                                                  // }
                                                  controller.currentPage.value = page;
                                                  controller.setPagination(controller.totalItemPerPage.value);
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
                                              displayItemCount: controller.pageValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setPagination(controller.totalItemPerPage.value);
                                              }),
                                        ),
                                      ],
                                    ),
                                  ),
                          ]),
                        )
                      ]),
                    )),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VerifyRestaurantDialog extends StatelessWidget {
  const VerifyRestaurantDialog({super.key, data});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: NewRestaurantJoinRequestController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: CustomDialog(
            title: controller.title.value,
            width: ScreenSize.width(40, context),
            widgetList: [
              SizedBox(
                height: ScreenSize.height(70, context),
                child: ListView(
                  children: [
                    ContainerCustom(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                TextCustom(title: controller.ownerModel.value.fullNameString(), fontSize: 14, fontFamily: FontFamily.bold),
                                // TextCustom(title: Constant.maskEmail(email: controller.verifyDriverModel.value.driverEmail.toString()), fontSize: 14, fontFamily: FontFamily.bold),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    spaceH(),
                    ContainerCustom(
                      padding: const EdgeInsets.all(0),
                      borderColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                      child: Obx(
                        () {
                          if (controller.isLoadingVehicleDetails.value) {
                            // Show loader while loading
                            return Padding(
                              padding: paddingEdgeInsets(),
                              child: Constant.loader(),
                            );
                          } else {
                            // Loading is complete
                            if (controller.ownerModel.value.vendorId == null) {
                              // Data is not available
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: TextCustom(
                                    title: "Restaurant has not add other data ".tr,
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            } else {
                              // Data is available, show details
                              return Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Verify".tr,
                                        ),
                                        SizedBox(
                                          height: 10,
                                          child: Transform.scale(
                                            scale: 0.8,
                                            child: CupertinoSwitch(
                                              activeTrackColor: AppThemeData.primary500,
                                              value: controller.ownerModel.value.isVerified ?? false,
                                              onChanged: (value) async {
                                                if (controller.verifyDocumentList.every((doc) => doc.status == "approved")) {
                                                  controller.ownerModel.value.isVerified = value;
                                                  controller.ownerModel.refresh();
                                                } else {
                                                  ShowToastDialog.errorToast("Please First Approve All Document.".tr);
                                                }

                                                // Save this change to Firestore or your backend.
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1,
                                    child: ContainerCustom(
                                      padding: const EdgeInsets.all(0),
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Restaurant OwnerName".tr,
                                        ),
                                        TextCustom(
                                          title: controller.ownerModel.value.fullNameString(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1,
                                    child: ContainerCustom(
                                      padding: const EdgeInsets.all(0),
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Restaurant Owner Email".tr,
                                        ),
                                        TextCustom(
                                          title: controller.ownerModel.value.email.toString(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1,
                                    child: ContainerCustom(
                                      padding: const EdgeInsets.all(0),
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Restaurant Owner Number".tr,
                                        ),
                                        TextCustom(
                                          title: controller.ownerModel.value.phoneNumber.toString(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1,
                                    child: ContainerCustom(
                                      padding: const EdgeInsets.all(0),
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                                    ),
                                  ),
                                  SizedBox(
                                    height: 1,
                                    child: ContainerCustom(
                                      padding: const EdgeInsets.all(0),
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch25,
                                    ),
                                  ),
                                ],
                              );
                            }
                          }
                        },
                      ),
                    ),
                    spaceH(),
                    if (controller.verifyDocumentList.isNotEmpty) ...{
                      ListView.builder(
                        shrinkWrap: true,
                        itemCount: controller.verifyDocumentList.length,
                        itemBuilder: (context, index) {
                          final verifyDocument = controller.verifyDocumentList[index];
                          return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        FutureBuilder<DocumentsModel?>(
                                          future: FireStoreUtils.getDocumentByDocumentId(
                                            verifyDocument.documentId.toString(),
                                          ),
                                          builder: (
                                            BuildContext context,
                                            AsyncSnapshot<DocumentsModel?> snapshot,
                                          ) {
                                            switch (snapshot.connectionState) {
                                              case ConnectionState.waiting:
                                                return const SizedBox();
                                              default:
                                                if (snapshot.hasError) {
                                                  return TextCustom(
                                                    title: 'Error: ${snapshot.error}',
                                                  );
                                                } else {
                                                  DocumentsModel documentModel = snapshot.data!;
                                                  return TextCustom(
                                                    title: documentModel.title.isEmpty ? "N/A".tr : documentModel.title.toString(),
                                                    fontSize: 16,
                                                    fontFamily: FontFamily.medium,
                                                  );
                                                }
                                            }
                                          },
                                        ),
                                        spaceW(width: 12),
                                        TextCustom(
                                          title: "(${verifyDocument.status == 'approved' ? "Approved".tr : verifyDocument.status == "rejected" ? "Rejected".tr : "Uploaded".tr})",
                                          fontSize: 16,
                                          fontFamily: FontFamily.semiBold,
                                          color: verifyDocument.status == 'approved'
                                              ? AppThemeData.success300
                                              : verifyDocument.status == "rejected"
                                                  ? AppThemeData.danger300
                                                  : AppThemeData.tertiary500,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        if (verifyDocument.status != "approved")
                                          CustomButtonWidget(
                                            title: "Approved".tr,
                                            buttonColor: AppThemeData.success300,
                                            onPress: () async {
                                              Constant.waitingLoader();
                                              if (verifyDocument.status == "approved") {
                                                ShowToastDialog.errorToast("Document Already Approved.");
                                              } else {
                                                verifyDocument.status = "approved";
                                                verifyDocument.rejectedReason = "";
                                                await FireStoreUtils.updateOwner(controller.ownerModel.value);
                                                controller.verifyDocumentList.refresh();
                                                await SendNotification.sendOneNotification(
                                                  isSaveNotification: true,
                                                  token: controller.ownerModel.value.fcmToken ?? '',
                                                  title: "Document Approved",
                                                  body: "Your document has been approved by admin.",
                                                  payload: {
                                                    "documentId": verifyDocument.documentId,
                                                    "orderId": verifyDocument.documentId,
                                                    'ownerId': controller.ownerModel.value.id,
                                                    'senderId': FireStoreUtils.getCurrentUid(),
                                                    'type': 'document',
                                                    'userType': Constant.restaurant
                                                  },
                                                );
                                                ShowToastDialog.successToast("Document Approved.".tr);
                                              }
                                              Get.back();
                                            },
                                            height: 40,
                                          ),
                                        spaceW(),
                                        CustomButtonWidget(
                                          title: "Rejected".tr,
                                          buttonColor: AppThemeData.danger300,
                                          height: 40,
                                          onPress: () async {
                                            showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return CustomDialog(
                                                    controller: controller,
                                                    title: "Add Rejected Reason".tr,
                                                    widgetList: [
                                                      CustomTextFormField(
                                                          hintText: "Enter Reason For Reject the Document".tr,
                                                          title: "Rejected Reason".tr,
                                                          controller: controller.rejectedReasonController.value)
                                                    ],
                                                    bottomWidgetList: [
                                                      CustomButtonWidget(
                                                        title: "Save".tr,
                                                        onPress: () async {
                                                          Constant.waitingLoader();
                                                          if (verifyDocument.status == "rejected") {
                                                            ShowToastDialog.errorToast("Document Already Rejected.".tr);
                                                          } else {
                                                            if (controller.rejectedReasonController.value.text.isEmpty) {
                                                              ShowToastDialog.errorToast("Please Add Rejected Reason.".tr);
                                                            } else {
                                                              verifyDocument.status = "rejected";
                                                              verifyDocument.rejectedReason = controller.rejectedReasonController.value.text;
                                                              await FireStoreUtils.updateOwner(controller.ownerModel.value);
                                                              controller.verifyDocumentList.refresh();
                                                              await SendNotification.sendOneNotification(
                                                                isSaveNotification: true,
                                                                token: controller.ownerModel.value.fcmToken ?? '',
                                                                title: "Document Rejected",
                                                                body: "Your document has been rejected. Reason: ${controller.rejectedReasonController.value.text}",
                                                                payload: {
                                                                  "documentId": verifyDocument.documentId,
                                                                  "orderId": verifyDocument.documentId,
                                                                  'ownerId': controller.ownerModel.value.id,
                                                                  'senderId': FireStoreUtils.getCurrentUid(),
                                                                  'type': 'document',
                                                                  'userType': Constant.restaurant
                                                                },
                                                              );
                                                              ShowToastDialog.successToast("Document Rejected.".tr);
                                                              Get.back();
                                                              Get.back();
                                                            }
                                                          }
                                                        },
                                                      )
                                                    ],
                                                  );
                                                });
                                          },
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                                spaceH(height: 10),
                                Row(
                                  children: [
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.isNotEmpty)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            viewURLImage(
                                              verifyDocument.documentImage![0].toString(),
                                            );
                                          },
                                          child: NetworkImageWidget(
                                            imageUrl: verifyDocument.documentImage![0],
                                            borderRadius: 10,
                                            height: 120,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    spaceW(width: 12),
                                    verifyDocument.documentImage != null && verifyDocument.documentImage!.length > 1
                                        ? Expanded(
                                            child: InkWell(
                                              onTap: () {
                                                viewURLImage(
                                                  verifyDocument.documentImage![1].toString(),
                                                );
                                              },
                                              child: NetworkImageWidget(
                                                imageUrl: verifyDocument.documentImage![1],
                                                borderRadius: 10,
                                                height: 120,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          )
                                        : Expanded(child: SizedBox()),
                                  ],
                                ),
                              ]));
                        },
                      )
                    } else ...{
                      ContainerCustom(
                          child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: TextCustom(
                            title: "Restaurant has not upload document".tr,
                            color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                            fontSize: 16,
                          ),
                        ),
                      ))
                    },
                  ],
                ),
              )
            ],
            bottomWidgetList: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtonWidget(
                    // buttonTitle: "Close".tr,
                    buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch500,
                    onPress: () {
                      Navigator.pop(context);
                    },
                    title: "Close".tr,
                  ),
                  spaceW(),
                  CustomButtonWidget(
                    buttonColor: AppThemeData.primary500,
                    onPress: () {
                      controller.saveData();
                      Navigator.pop(context);
                      // editingVerifyDocumentId
                      // controller.updateVerifyStatus();
                    },
                    title: "Save".tr,
                  ),
                ],
              ),
            ],
            controller: controller,
          ),
        );
      },
    );
  }
}

Row rowDataWidget({required String name, required String value, required themeChange}) {
  return Row(
    children: [
      TextCustom(
        title: "${name.tr}  : ",
        fontSize: 14,
        fontFamily: FontFamily.bold,
      ),
      TextCustom(
        title: value,
        fontSize: 14,
        fontFamily: FontFamily.bold,
      ),
    ],
  );
}

void viewURLImage(String image) {
  showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          height: 300,
          width: 400,
          child: Stack(
            alignment: Alignment.center,
            children: [
              NetworkImageWidget(
                borderRadius: 12,
                height: 300,
                width: 400,
                imageUrl: image,
                fit: BoxFit.fill,
              ),
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    margin: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppThemeData.lynch500),
                    child: const Icon(Icons.close),
                  ),
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}
