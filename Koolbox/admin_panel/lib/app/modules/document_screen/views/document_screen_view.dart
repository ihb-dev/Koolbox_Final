// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../components/menu_widget.dart';
import '../../../utils/fire_store_utils.dart';
import '../controllers/document_screen_controller.dart';

class DocumentScreenView extends GetView<DocumentScreenController> {
  const DocumentScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<DocumentScreenController>(
      init: DocumentScreenController(),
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
                  child: Obx(
                    () => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ScreenHeaderCard(
                          icon: Icons.description_rounded,
                          title: controller.title.value.tr,
                          trailing: Constant.checkPermission("Documents", "isCreate")
                              ? CustomButtonWidget(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  title: "+ Add Document".tr,
                                  onPress: () {
                                    controller.setDefaultData();
                                    showDialog(context: context, builder: (context) => const DocumentDialog());
                                  },
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          title: "All Documents".tr,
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
                                      : controller.currentPageDocuments.isEmpty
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
                                                  MaterialStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.20),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Side".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.10),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Type".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.10),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.10),
                                                if (Constant.checkPermission("Documents", "isUpdate") || Constant.checkPermission("Documents", "isDelete"))
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.10),
                                              ],
                                              rows: controller.currentPageDocuments
                                                  .map((documentsModel) => DataRow(cells: [
                                                        DataCell(TextCustom(title: documentsModel.title)),
                                                        DataCell(TextCustom(title: documentsModel.isTwoSide == true ? "Two Side".tr : "One Side".tr)),
                                                        DataCell(
                                                          TextCustom(
                                                            title: documentsModel.type.toString(),
                                                            fontSize: 14,
                                                            fontFamily: FontFamily.medium,
                                                          ),
                                                        ),
                                                        DataCell(
                                                          Transform.scale(
                                                            scale: 0.8,
                                                            child: CupertinoSwitch(
                                                              activeColor: AppThemeData.primary500,
                                                              value: documentsModel.active!,
                                                              onChanged: (value) async {
                                                                if (Constant.isDemo) {
                                                                  DialogBox.demoDialogBox();
                                                                } else {
                                                                  if (Constant.checkPermission("Documents", "isUpdate") == false) {
                                                                    ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                    return;
                                                                  }
                                                                  documentsModel.active = value;
                                                                  await FireStoreUtils.updateDocument(documentsModel);
                                                                  controller.getData();
                                                                }
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        if (Constant.checkPermission("Documents", "isUpdate") || Constant.checkPermission("Documents", "isDelete"))
                                                          DataCell(
                                                            Container(
                                                              alignment: Alignment.center,
                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                              child: Row(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                children: [
                                                                  if (Constant.checkPermission("Documents", "isUpdate"))
                                                                    InkWell(
                                                                      onTap: () {
                                                                        controller.isEditing.value = true;
                                                                        controller.editingId.value = documentsModel.id;
                                                                        controller.isActive.value = documentsModel.active!;
                                                                        controller.documentSide.value = documentsModel.isTwoSide == true ? SideAt.isTwoSide : SideAt.isOneSide;
                                                                        controller.documentNameController.value.text = documentsModel.title;
                                                                        controller.selectedDocumentType.value = documentsModel.type.toString();
                                                                        showDialog(context: context, builder: (context) => const DocumentDialog());
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_edit.svg",
                                                                        color: AppThemeData.lynch400,
                                                                        height: 16,
                                                                        width: 16,
                                                                      ),
                                                                    ),
                                                                  spaceW(width: 20),
                                                                  if (Constant.checkPermission("Documents", "isDelete"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        if (Constant.isDemo) {
                                                                          DialogBox.demoDialogBox();
                                                                        } else {
                                                                          // controller.removeDocument(documentsModel);
                                                                          bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                          if (confirmDelete) {
                                                                            controller.removeDocument(documentsModel);
                                                                          }
                                                                        }
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_delete.svg",
                                                                        //color: AppThemeData.lynch400,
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
                                                displayItemCount: controller.pageDocumentValue("5"),
                                                onPageChanged: (page) {
                                                  controller.currentPage.value = page;
                                                  controller.setDocumentPagination(controller.totalItemPerPage.value);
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
                                              displayItemCount: controller.pageDocumentValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setDocumentPagination(controller.totalItemPerPage.value);
                                              }),
                                        ),
                                      ],
                                    ),
                                  ),
                          ]),
                        )
                      ]),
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

enum SideAt { isOneSide, isTwoSide }

class DocumentDialog extends StatelessWidget {
  const DocumentDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<DocumentScreenController>(
      init: DocumentScreenController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value.tr,
          widgetList: [
            Row(
              children: [
                Expanded(child: CustomTextFormField(hintText: "Enter Document".tr, controller: controller.documentNameController.value, title: "Title *".tr)),
                spaceW(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "User Type *".tr,
                        fontSize: 14,
                      ),
                      spaceH(height: 10),
                      Obx(
                        () => DropdownButtonFormField(
                          isExpanded: true,
                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                          style: TextStyle(
                            fontFamily: FontFamily.medium,
                            color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack,
                          ),
                          hint: TextCustom(
                              title: "Select Document Type".tr,
                              fontSize: 14,
                              fontFamily: FontFamily.regular,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400),
                          onChanged: (String? taxType) {
                            controller.selectedDocumentType.value = taxType ?? "Driver";
                          },
                          value: controller.selectedDocumentType.value,
                          icon: const Icon(Icons.keyboard_arrow_down_outlined),
                          items: controller.documentType.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem(
                              value: value,
                              child: TextCustom(
                                title: value,
                                fontFamily: FontFamily.regular,
                                fontSize: 14,
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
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
                          activeColor: AppThemeData.primary500,
                          value: controller.isActive.value,
                          onChanged: (value) {
                            controller.isActive.value = value;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextCustom(
                            title: "Document Side".tr,
                            fontSize: 12,
                          ),
                          spaceH(),
                          FittedBox(
                            child: Row(
                              children: [
                                Row(
                                  children: [
                                    Radio(
                                      value: SideAt.isTwoSide.obs,
                                      groupValue: controller.documentSide.value,
                                      onChanged: (value) {
                                        controller.documentSide.value = SideAt.isTwoSide;
                                      },
                                      activeColor: AppThemeData.primary500,
                                    ),
                                    TextCustom(
                                      title: "Two Side".tr,
                                      fontFamily: FontFamily.regular,
                                      fontSize: 14,
                                      color: AppThemeData.textGrey,
                                    )
                                  ],
                                ),
                                spaceW(width: 10),
                                Row(
                                  children: [
                                    Radio(
                                      value: SideAt.isOneSide.obs,
                                      groupValue: controller.documentSide.value,
                                      onChanged: (value) {
                                        controller.documentSide.value = SideAt.isOneSide;
                                      },
                                      activeColor: AppThemeData.primary500,
                                    ),
                                    TextCustom(
                                      title: "One Side".tr,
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
                    ],
                  ),
                ),
              ],
            ),
          ],
          bottomWidgetList: [
            CustomButtonWidget(
              title: "Close".tr,
              buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch500,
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
                  if (controller.documentNameController.value.text.isNotEmpty && controller.selectedDocumentType.value.isNotEmpty) {
                    if (controller.isEditing.value) {
                      await controller.updateDocument();
                    } else {
                      await controller.addDocument();
                    }
                    Navigator.pop(context);
                    controller.setDefaultData();
                  } else {
                    ShowToastDialog.errorToast("All fields are required.".tr);
                  }
                }
              },
            ),
          ],
          controller: controller,
        );
      },
    );
  }
}
