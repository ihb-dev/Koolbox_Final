// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../components/network_image_widget.dart';
import '../controllers/cuisine_controller.dart';

class CuisineView extends GetView<CuisineController> {
  const CuisineView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CuisineController>(
      init: CuisineController(),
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
                          icon: Icons.restaurant_menu_rounded,
                          title: controller.title.value.tr,
                          trailing: Constant.checkPermission("Cuisines", "isCreate")
                              ? CustomButtonWidget(
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  title: "+ Add Cuisine".tr,
                                  onPress: () {
                                    controller.setDefaultData();
                                    showDialog(context: context, builder: (context) => const AddCuisineDialog());
                                  },
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          title: "All Cuisines".tr,
                          subtitle: "${controller.cuisineList.length} ${'cuisines'.tr}",
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                                        : controller.currentPageCuisine.isEmpty
                                            ? TextCustom(
                                                title: "No Data Available".tr,
                                                textAlign: TextAlign.center,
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
                                                    WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                columns: [
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Image".tr, width: 100),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Cuisine Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.18),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.1),
                                                  if (Constant.checkPermission("Cuisines", "isUpdate") || Constant.checkPermission("Cuisines", "isDelete"))
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.08)
                                                ],
                                                rows: controller.currentPageCuisine
                                                    .map((cuisineModel) => DataRow(cells: [
                                                          DataCell(
                                                            Center(
                                                              child: Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                child: NetworkImageWidget(
                                                                  imageUrl: '${cuisineModel.image}',
                                                                  height: 40,
                                                                  width: 40,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          DataCell(TextCustom(title: cuisineModel.cuisineName.toString())),
                                                          DataCell(
                                                            Transform.scale(
                                                              scale: 0.8,
                                                              child: CupertinoSwitch(
                                                                activeTrackColor: AppThemeData.primary500,
                                                                value: cuisineModel.active ?? false,
                                                                onChanged: (value) async {
                                                                  if (Constant.isDemo) {
                                                                    DialogBox.demoDialogBox();
                                                                  } else {
                                                                    if (Constant.checkPermission("Cuisines", "isUpdate") == false) {
                                                                      ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                      return;
                                                                    }
                                                                    cuisineModel.active = value;
                                                                    await FireStoreUtils.updateCuisine(cuisineModel);
                                                                    controller.getData();
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                          if (Constant.checkPermission("Cuisines", "isUpdate") || Constant.checkPermission("Cuisines", "isDelete"))
                                                            DataCell(Container(
                                                              alignment: Alignment.center,
                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                              child: Row(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                children: [
                                                                  spaceW(width: 20),
                                                                  if (Constant.checkPermission("Cuisines", "isUpdate"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        controller.setEditData(cuisineModel);
                                                                        showDialog(context: context, builder: (context) => const AddCuisineDialog());
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_edit.svg",
                                                                        color: AppThemeData.lynch400,
                                                                        height: 16,
                                                                        width: 16,
                                                                      ),
                                                                    ),
                                                                  spaceW(width: 20),
                                                                  if (Constant.checkPermission("Cuisines", "isDelete"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        if (Constant.isDemo) {
                                                                          DialogBox.demoDialogBox();
                                                                        } else {
                                                                          bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                          if (confirmDelete) {
                                                                            await controller.removeCuisine(cuisineModel);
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
                                                            ))
                                                        ]))
                                                    .toList())),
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
                                                displayItemCount: controller.pageCuisineValue("5"),
                                                onPageChanged: (page) {
                                                  controller.currentPage.value = page;
                                                  controller.setCuisinePagination(controller.totalItemPerPage.value);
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
                                              displayItemCount: controller.pageCuisineValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setCuisinePagination(controller.totalItemPerPage.value);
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

class AddCuisineDialog extends StatelessWidget {
  const AddCuisineDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CuisineController>(
      init: CuisineController(),
      builder: (controller) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                            ),
                            child: TextCustom(title: controller.isEditing.value ? "Edit Cuisine".tr : "Add Cuisine".tr, fontSize: 18))
                        .expand(),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      controller.isEditing.value == true
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Container(
                                height: 0.18.sh,
                                width: 0.30.sw,
                                decoration: BoxDecoration(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: CachedNetworkImage(
                                        fit: BoxFit.contain,
                                        height: 0.18.sh,
                                        width: 0.30.sw,
                                        imageUrl: controller.cuisineFile.value.path.isEmpty ? controller.cuisineURL.value : controller.cuisineFile.value.path,
                                      ),
                                    ),
                                    Center(
                                      child: InkWell(
                                        onTap: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            ImagePicker picker = ImagePicker();
                                            final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                                            if (img != null) {
                                              final allowedExtensions = ['jpg', 'jpeg', 'png'];
                                              String fileExtension = img.name.split('.').last.toLowerCase();

                                              if (!allowedExtensions.contains(fileExtension)) {
                                                ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                                                return;
                                              }
                                              File imageFile = File(img.path);
                                              controller.cuisineImageName.value.text = img.name;
                                              controller.cuisineFile.value = imageFile;
                                              controller.mimeType.value = "${img.mimeType}";
                                              controller.isImageUpdated.value = true;
                                            }
                                          }
                                        },
                                        child: controller.cuisineFile.value.path.isEmpty
                                            ? const Icon(
                                                Icons.add,
                                                color: AppThemeData.lynch500,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(20),
                              child: Container(
                                height: 0.18.sh,
                                width: 0.30.sw,
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Stack(
                                  children: [
                                    if (controller.cuisineFile.value.path.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: CachedNetworkImage(
                                          fit: BoxFit.contain,
                                          height: 0.18.sh,
                                          width: 0.30.sw,
                                          imageUrl: controller.cuisineFile.value.path,
                                        ),
                                      ),
                                    Center(
                                      child: InkWell(
                                        onTap: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            ImagePicker picker = ImagePicker();
                                            final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                                            if (img != null) {
                                              final allowedExtensions = ['jpg', 'jpeg', 'png'];
                                              String fileExtension = img.name.split('.').last.toLowerCase();

                                              if (!allowedExtensions.contains(fileExtension)) {
                                                ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                                                return;
                                              }
                                              File imageFile = File(img.path);
                                              controller.cuisineImageName.value.text = img.name;
                                              controller.cuisineFile.value = imageFile;
                                              controller.mimeType.value = "${img.mimeType}";
                                              controller.isImageUpdated.value = true;
                                            }
                                          }
                                        },
                                        child: controller.cuisineFile.value.path.isEmpty
                                            ? Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  TextCustom(title: "upload image".tr, fontSize: 16, color: AppThemeData.lynch500, fontFamily: FontFamily.medium),
                                                  const SizedBox(
                                                    width: 12,
                                                  ),
                                                  const Icon(
                                                    Icons.file_upload_outlined,
                                                    color: AppThemeData.lynch500,
                                                  ),
                                                ],
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      CustomTextFormField(hintText: "Enter Cuisine Name".tr, title: "Cuisine Name".tr, controller: controller.cuisineNameController.value),
                      spaceH(height: 20),
                      TextCustom(
                        title: "Status".tr,
                        fontSize: 14,
                      ),
                      spaceH(height: 10),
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
                      spaceH(),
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
                                return;
                              }
                              if (controller.cuisineNameController.value.text.trim().isEmpty) {
                                ShowToastDialog.errorToast("Please enter cuisine name".tr);
                                return;
                              }
                              if (!controller.isEditing.value && controller.cuisineFile.value.path.isEmpty) {
                                ShowToastDialog.errorToast("Please upload cuisine image".tr);
                                return;
                              }
                              if (controller.isEditing.value) {
                                controller.updateCuisine();
                              } else {
                                controller.addCuisine();
                              }
                              controller.setDefaultData();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
