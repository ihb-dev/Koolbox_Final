// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/documents_model.dart';
import 'package:admin_panel/app/modules/verify_delivery_boy/controllers/verify_delivery_boy_controller.dart';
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

class VerifyDeliveryBoyView extends GetView<VerifyDeliveryBoyController> {
  const VerifyDeliveryBoyView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<VerifyDeliveryBoyController>(
      init: VerifyDeliveryBoyController(),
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
                          icon: Icons.verified_user_rounded,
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
                          title: "Pending Verifications".tr,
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
                                      : controller.currentPageVerifyDriver.isEmpty
                                          ? Center(
                                              child: TextCustom(
                                                title: "No Data available".tr,
                                                textAlign: TextAlign.center,
                                              ).paddingSymmetric(vertical: 100),
                                            )
                                          : DataTable(
                                              horizontalMargin: 20,
                                              columnSpacing: 30,
                                              dataRowMaxHeight: 65,
                                              headingRowHeight: 65,
                                              border: TableBorder.all(
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              headingRowColor:
                                                  MaterialStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Driver Name".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.20),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Driver Email".tr, width: ResponsiveWidget.isMobile(context) ? 250 : MediaQuery.of(context).size.width * 0.25),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Document Verify".tr, width: ResponsiveWidget.isMobile(context) ? 140 : MediaQuery.of(context).size.width * 0.14),
                                              ],
                                              rows: controller.currentPageVerifyDriver
                                                  .map((user) => DataRow(cells: [
                                                        DataCell(TextCustom(title: user.firstName!.isEmpty ? "N/A" : user.firstName.toString())),
                                                        DataCell(TextCustom(
                                                            title: user.email == null || user.email!.isEmpty ? "N/A" : Constant.maskEmail(email: user.email.toString()))),
                                                        DataCell(
                                                          CustomButtonWidget(
                                                            title: "Unverified".tr,
                                                            buttonColor: AppThemeData.danger300,
                                                            textColor: Colors.white,
                                                            height: 42,
                                                            width: 130,
                                                            onPress: () {
                                                              if (Constant.checkPermission("Verify Delivery Boy", "isUpdate") == false) {
                                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                return;
                                                              }
                                                              controller.getArgument(user);
                                                              if (user.verifyDocument != null && user.verifyDocument!.isNotEmpty) {
                                                                showDialog(context: context, builder: (context) => const VerifyDriverDialog());
                                                              } else {
                                                                ShowToastDialog.errorToast("Driver has not upload document".tr);
                                                              }
                                                            },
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
                                                displayItemCount: controller.pageValue("5"),
                                                onPageChanged: (page) {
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

class VerifyDriverDialog extends StatelessWidget {
  const VerifyDriverDialog({super.key, data});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: VerifyDeliveryBoyController(),
      builder: (controller) {
        return SingleChildScrollView(
          child: CustomDialog(
            title: controller.title.value,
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
                                TextCustom(title: controller.driverUserDetails.value.fullNameString(), fontSize: 14, fontFamily: FontFamily.bold),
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
                            return Padding(
                              padding: paddingEdgeInsets(),
                              child: Constant.loader(),
                            );
                          } else {
                            if (controller.driverUserDetails.value.driverVehicleDetails == null) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: TextCustom(
                                    title: "Drive has not add other data ".tr,
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            } else {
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
                                              activeColor: AppThemeData.primary500,
                                              value: controller.driverUserDetails.value.driverVehicleDetails!.isVerified ?? false,
                                              onChanged: (value) async {
                                                controller.driverUserDetails.value.driverVehicleDetails!.isVerified = value;
                                                controller.driverUserDetails.refresh();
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
                                          title: "Brand Name".tr,
                                        ),
                                        TextCustom(
                                          title: controller.driverUserDetails.value.driverVehicleDetails!.modelName ?? "Driver has not added brand name".tr,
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
                                          title: "Model Name".tr,
                                        ),
                                        TextCustom(
                                          title: controller.driverUserDetails.value.driverVehicleDetails!.modelName.toString(),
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
                                          title: "Vehicle Number".tr,
                                        ),
                                        TextCustom(
                                          title: controller.driverUserDetails.value.driverVehicleDetails!.vehicleNumber.toString(),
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
                                          title: "Vehicle Type Name".tr,
                                        ),
                                        TextCustom(
                                          title: controller.driverUserDetails.value.driverVehicleDetails!.vehicleTypeName.toString(),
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
                                    Obx(
                                      () => SizedBox(
                                        height: 10,
                                        child: Transform.scale(
                                          scale: 0.8,
                                          child: CupertinoSwitch(
                                            activeColor: AppThemeData.primary500,
                                            value: controller.verifyDocumentList[index].isVerify ?? false,
                                            onChanged: (value) async {
                                              Constant.waitingLoader();
                                              if (Constant.checkPermission("Verify Delivery Boy", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              controller.verifyDocumentList[index] = controller.verifyDocumentList[index].copyWith(
                                                isVerify: value,
                                              );
                                              controller.verifyDocumentList.refresh();
                                              Get.back();
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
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
                                            height: 100,
                                          ),
                                        ),
                                      ),
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.length > 1) const SizedBox(width: 12),
                                    if (verifyDocument.documentImage != null && verifyDocument.documentImage!.length > 1)
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            viewURLImage(
                                              verifyDocument.documentImage![1].toString(),
                                            );
                                          },
                                          child: NetworkImageWidget(
                                            imageUrl: verifyDocument.documentImage![1],
                                            borderRadius: 10,
                                            height: 100,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ]));
                        },
                      )
                    } else ...{
                      // Data is not available
                      ContainerCustom(
                          child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: TextCustom(
                            title: "Drive has not upload document".tr,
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
                    onPress: () async {
                      try {
                        Constant.waitingLoader();
                        await controller.saveData();
                        Get.back();
                      } catch (e) {
                        Get.back();
                        ShowToastDialog.errorToast("Something went wrong");
                      }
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
