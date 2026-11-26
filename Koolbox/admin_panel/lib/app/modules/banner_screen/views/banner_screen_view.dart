// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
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
import 'package:provider/provider.dart';
import '../controllers/banner_screen_controller.dart';

class BannerScreenView extends GetView<BannerScreenController> {
  const BannerScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<BannerScreenController>(
      init: BannerScreenController(),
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
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: paddingEdgeInsets(),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ScreenHeaderCard(
                        icon: Icons.image_rounded,
                        title: controller.title.value.tr,
                        trailing: Constant.checkPermission("Banner", "isCreate")
                            ? CustomButtonWidget(
                                padding: const EdgeInsets.symmetric(horizontal: 22),
                                title: " + Add Banner".tr,
                                onPress: () {
                                  controller.setDefaultData();
                                  showDialog(context: context, builder: (context) => const BannerDialog());
                                },
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: "All Banners".tr,
                        subtitle: "${controller.bannerList.length} ${'banners'.tr}",
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                                    : controller.currentPageBanners.isEmpty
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
                                            headingRowColor: WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                            columns: [
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Banner Image".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.10),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.05),
                                              if (Constant.checkPermission("Banner", "isUpdate") || Constant.checkPermission("Banner", "isDelete"))
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : Constant.tableWidth(context) * 0.08),
                                            ],
                                            rows: controller.currentPageBanners
                                                .map((bannerModel) => DataRow(cells: [
                                                      DataCell(
                                                        Container(
                                                          alignment: Alignment.center,
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                          child: NetworkImageWidget(
                                                            fit: BoxFit.fill,
                                                            imageUrl: '${bannerModel.image}',
                                                            borderRadius: 10,
                                                            height: 40,
                                                            width: 80,
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        Transform.scale(
                                                          scale: 0.8,
                                                          child: CupertinoSwitch(
                                                            activeTrackColor: AppThemeData.primary500,
                                                            value: bannerModel.isEnable!,
                                                            onChanged: (value) async {
                                                              if (Constant.isDemo) {
                                                                DialogBox.demoDialogBox();
                                                              } else {
                                                                if (Constant.checkPermission("Banner", "isUpdate") == false) {
                                                                  ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                  return;
                                                                }
                                                                bannerModel.isEnable = value;
                                                                await FireStoreUtils.updateBanner(bannerModel);
                                                                controller.getData();
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                      if (Constant.checkPermission("Banner", "isUpdate") || Constant.checkPermission("Banner", "isDelete"))
                                                        DataCell(
                                                          Container(
                                                            alignment: Alignment.center,
                                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: Row(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              children: [
                                                                if (Constant.checkPermission("Banner", "isUpdate"))
                                                                  InkWell(
                                                                    onTap: () {
                                                                      controller.isEditing.value = true;
                                                                      controller.imageFile.value = File("");
                                                                      controller.bannerImageName.value.text = bannerModel.image!;
                                                                      controller.bannerModel.value.id = bannerModel.id!;
                                                                      controller.imageURL.value = bannerModel.image!;
                                                                      showDialog(context: context, builder: (context) => const BannerDialog());
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_edit.svg",
                                                                      color: AppThemeData.lynch400,
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ),
                                                                spaceW(width: 20),
                                                                if (Constant.checkPermission("Banner", "isDelete"))
                                                                  InkWell(
                                                                    onTap: () async {
                                                                      if (Constant.isDemo) {
                                                                        DialogBox.demoDialogBox();
                                                                      } else {
                                                                        // controller.removeBanner(bannerModel);
                                                                        // controller.getData();
                                                                        bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                        if (confirmDelete) {
                                                                          await controller.removeBanner(bannerModel);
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
                                              displayItemCount: controller.pageBannerValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setBannerPagination(controller.totalItemPerPage.value);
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
                                            displayItemCount: controller.pageBannerValue("5"),
                                            onPageChanged: (page) {
                                              controller.currentPage.value = page;
                                              controller.setBannerPagination(controller.totalItemPerPage.value);
                                            }),
                                      ),
                                    ],
                                  ),
                                ),
                        ]),
                      ),
                    ]),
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

class BannerDialog extends StatelessWidget {
  const BannerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<BannerScreenController>(
      init: BannerScreenController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value,
          widgetList: [
            Visibility(
              visible: controller.isEditing.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "✍ Edit your Banner here".tr,
                    fontFamily: FontFamily.bold,
                    fontSize: 16,
                    color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.primaryBlack,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
            controller.isEditing.value == true
                ? Container(
                    height: 0.18.sh,
                    width: 0.30.sw,
                    decoration: BoxDecoration(
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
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
                            imageUrl: controller.imageFile.value.path.isEmpty ? controller.imageURL.value : controller.imageFile.value.path,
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
                                  controller.bannerImageName.value.text = img.name;
                                  controller.imageFile.value = imageFile;
                                  controller.mimeType.value = "${img.mimeType}";
                                  controller.isImageUpdated.value = true;
                                }
                              }
                            },
                            child: controller.imageFile.value.path.isEmpty
                                ? const Icon(
                                    Icons.add,
                                    color: AppThemeData.lynch500,
                                  )
                                : const SizedBox(),
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    height: 0.18.sh,
                    width: 0.30.sw,
                    decoration: BoxDecoration(
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        if (controller.imageFile.value.path.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              fit: BoxFit.contain,
                              height: 0.18.sh,
                              width: 0.30.sw,
                              imageUrl: controller.imageFile.value.path,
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
                                  controller.bannerImageName.value.text = img.name;
                                  controller.imageFile.value = imageFile;
                                  controller.mimeType.value = "${img.mimeType}";
                                  controller.isImageUpdated.value = true;
                                }
                              }
                            },
                            child: controller.imageFile.value.path.isEmpty
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      TextCustom(title: "Upload image".tr, fontSize: 16, color: AppThemeData.lynch500, fontFamily: FontFamily.medium),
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
            spaceH()
          ],
          bottomWidgetList: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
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
                  onPress: () {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      if (controller.bannerImageName.value.text.isNotEmpty) {
                        controller.isEditing.value ? controller.updateBanner(context) : controller.addBanner(context);
                      } else {
                        ShowToastDialog.errorToast("All fields are required.".tr);
                      }
                    }
                  },
                ),
              ],
            ),
          ],
          controller: controller,
        );
      },
    );
  }
}

enum SideAt { isOneSide, isTwoSide }
