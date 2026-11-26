import 'dart:io';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/addons_model.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/models/variation_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/animated_border_container.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../routes/app_pages.dart';
import '../controllers/admin_products_controller.dart';
import '../utils/excel_import_utils.dart';

class AdminProductsView extends GetView<AdminProductsController> {
  const AdminProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: AdminProductsController(),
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
                            icon: Icons.inventory_2_rounded,
                            title: controller.title.value.tr,
                            trailing:  ResponsiveWidget.isDesktop(context)
                                ? Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * 0.15 : 200,
                                      child: CustomTextFormField(
                                        hintText: "Search here".tr,
                                        controller: controller.searchController.value,
                                        onFieldSubmitted: (value) async {
                                          if (controller.isSearchEnable.value) {
                                            await FireStoreUtils.countSearchAdminProduct(controller.searchController.value.text);
                                            controller.setPagination(controller.totalItemPerPage.value);
                                            controller.isSearchEnable.value = false;
                                          } else {
                                            controller.searchController.value.text = "";
                                            controller.getFood();
                                            controller.isSearchEnable.value = true;
                                          }
                                        },
                                        suffix: IconButton(
                                          onPressed: () async {
                                            if (controller.isSearchEnable.value) {
                                              await FireStoreUtils.countSearchAdminProduct(controller.searchController.value.text);
                                              controller.setPagination(controller.totalItemPerPage.value);
                                              controller.isSearchEnable.value = false;
                                            } else {
                                              controller.searchController.value.text = "";
                                              controller.getFood();
                                              controller.isSearchEnable.value = true;
                                            }
                                          },
                                          icon: Icon(
                                            controller.isSearchEnable.value ? Icons.search : Icons.clear,
                                            color: AppThemeData.lynch400,
                                          ),
                                        ),
                                        title: '',
                                      ),
                                    ),
                                    spaceW(),
                                    NumberOfRowsDropDown(
                                      controller: controller,
                                    ),
                                    if (Constant.checkPermission("Admin Products", "isCreate")) ...[
                                      _NotesButton(onPress: () {
                                        showDialog(context: context, builder: (_) => const TemplateNotesDialog());
                                      }),
                                      spaceW(),
                                      CustomButtonWidget(
                                        title: "Download Template".tr,
                                        buttonColor: AppThemeData.success100,
                                        borderColor: AppThemeData.success300,
                                        textColor: AppThemeData.success500,
                                        onPress: () {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                            return;
                                          }
                                          controller.downloadDemoExcel();
                                        },
                                      ),
                                      spaceW(),
                                      CustomButtonWidget(
                                        title: "Import Excel".tr,
                                        buttonColor: AppThemeData.secondary500,
                                        borderColor: AppThemeData.secondary500,
                                        textColor: AppThemeData.primaryWhite,
                                        onPress: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                            return;
                                          }
                                          final errors = await controller.pickAndImportExcel();
                                          if (errors.isNotEmpty && context.mounted) {
                                            showDialog(
                                              context: context,
                                              builder: (_) => ImportErrorsDialog(errors: errors),
                                            );
                                          }
                                        },
                                      ),
                                      spaceW(),
                                      CustomButtonWidget(
                                          title: "+ Add Item".tr,
                                          onPress: () {
                                            controller.setDefaultData();
                                            showDialog(context: context, builder: (context) => const AddAdminProductDialog());
                                          }),
                                    ],
                                  ],
                                )
                              ],
                            )
                                : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                CustomTextFormField(
                                  hintText: "Search here".tr,
                                  controller: controller.searchController.value,
                                  onFieldSubmitted: (value) async {
                                    if (controller.isSearchEnable.value) {
                                      await FireStoreUtils.countSearchAdminProduct(controller.searchController.value.text);
                                      controller.setPagination(controller.totalItemPerPage.value);
                                      controller.isSearchEnable.value = false;
                                    } else {
                                      controller.searchController.value.text = "";
                                      controller.getFood();
                                      controller.isSearchEnable.value = true;
                                    }
                                  },
                                  suffix: IconButton(
                                    onPressed: () async {
                                      if (controller.isSearchEnable.value) {
                                        await FireStoreUtils.countSearchAdminProduct(controller.searchController.value.text);
                                        controller.setPagination(controller.totalItemPerPage.value);
                                        controller.isSearchEnable.value = false;
                                      } else {
                                        controller.searchController.value.text = "";
                                        controller.getFood();
                                        controller.isSearchEnable.value = true;
                                      }
                                    },
                                    icon: Icon(
                                      controller.isSearchEnable.value ? Icons.search : Icons.clear,
                                      color: AppThemeData.lynch400,
                                    ),
                                  ),
                                  title: '',
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    NumberOfRowsDropDown(
                                      controller: controller,
                                    ),
                                  ],
                                ),
                                if (Constant.checkPermission("Admin Products", "isCreate")) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      CustomButtonWidget(
                                        title: "Notes".tr,
                                        buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch200,
                                        textColor: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.lynch700,
                                        onPress: () {
                                          showDialog(context: context, builder: (_) => const TemplateNotesDialog());
                                        },
                                      ),
                                      CustomButtonWidget(
                                        title: "Download Template".tr,
                                        buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                                        onPress: () {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                            return;
                                          }
                                          controller.downloadDemoExcel();
                                        },
                                      ),
                                      CustomButtonWidget(
                                        title: "Import Excel".tr,
                                        buttonColor: AppThemeData.secondary300,
                                        onPress: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                            return;
                                          }
                                          final errors = await controller.pickAndImportExcel();
                                          if (errors.isNotEmpty && context.mounted) {
                                            showDialog(
                                              context: context,
                                              builder: (_) => ImportErrorsDialog(errors: errors),
                                            );
                                          }
                                        },
                                      ),
                                      CustomButtonWidget(
                                          title: "+ Add Item".tr,
                                          onPress: () {
                                            controller.setDefaultData();
                                            showDialog(context: context, builder: (context) => const AddAdminProductDialog());
                                          }),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          SectionCard(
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
                                        : controller.currentPageUser.isEmpty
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
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                headingRowColor:
                                                    WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                columns: [
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Image".tr, width: 80),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.12),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Category".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.12),
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Created At".tr, width: 220),
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Price".tr, width: 100),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "In Stock".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.05),
                                                  if (Constant.checkPermission("Customer", "isView") ||
                                                      Constant.checkPermission("Customer", "isUpdate") ||
                                                      Constant.checkPermission("Customer", "isDelete"))
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.08)
                                                ],
                                                rows: controller.currentPageUser
                                                    .map((productModel) => DataRow(cells: [
                                                          DataCell(
                                                            Center(
                                                              child: Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                child: NetworkImageWidget(
                                                                  imageUrl: '${productModel.productImage}',
                                                                  fit: BoxFit.fill,
                                                                  height: 38,
                                                                  width: 38,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          DataCell(InkWell(
                                                              onTap: () async {
                                                                Get.toNamed("${Routes.FOOD_DETAIL}/${productModel.id}?source=admin");
                                                              },
                                                              child: TextCustom(title: productModel.productName.toString()))),
                                                          DataCell(TextCustom(title: productModel.categoryModel!.categoryName.toString())),
                                                          DataCell(TextCustom(title: productModel.createAt == null ? '' : Constant.timestampToDateTime(productModel.createAt!))),
                                                          DataCell(TextCustom(
                                                              title: Constant.amountShow(amount: productModel.price.toString()), fontSize: 14, fontFamily: FontFamily.regular)),
                                                          DataCell(
                                                            Transform.scale(
                                                              scale: 0.8,
                                                              child: CupertinoSwitch(
                                                                activeTrackColor: AppThemeData.primary500,
                                                                value: productModel.inStock ?? false,
                                                                onChanged: (value) async {
                                                                  if (Constant.isDemo) {
                                                                    DialogBox.demoDialogBox();
                                                                  } else {
                                                                    if (Constant.checkPermission("Admin Products", "isUpdate") == false) {
                                                                      ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                      return;
                                                                    }
                                                                    productModel.inStock = value;
                                                                    await FireStoreUtils.updateItems(productModel);
                                                                    controller.getFood();
                                                                  }
                                                                },
                                                              ),
                                                            ),
                                                          ),
                                                          if (Constant.checkPermission("Customer", "isView") ||
                                                              Constant.checkPermission("Customer", "isUpdate") ||
                                                              Constant.checkPermission("Customer", "isDelete"))
                                                            DataCell(Container(
                                                              alignment: Alignment.center,
                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                              child: Row(
                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                children: [
                                                                  if (Constant.checkPermission("Admin Products", "isView"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        Get.toNamed("${Routes.FOOD_DETAIL}/${productModel.id}?source=admin");
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_eye.svg",
                                                                        color: AppThemeData.lynch400,
                                                                        height: 16,
                                                                        width: 16,
                                                                      ),
                                                                    ),
                                                                  spaceW(width: 20),
                                                                  if (Constant.checkPermission("Admin Products", "isUpdate"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        showDialog(
                                                                            context: context,
                                                                            builder: (context) => AddAdminProductDialog(
                                                                                  productModel: productModel,
                                                                                  isEditing: true,
                                                                                ));
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_edit.svg",
                                                                        color: AppThemeData.lynch400,
                                                                        height: 16,
                                                                        width: 16,
                                                                      ),
                                                                    ),
                                                                  spaceW(width: 20),
                                                                  if (Constant.checkPermission("Admin Products", "isDelete"))
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        if (Constant.isDemo) {
                                                                          DialogBox.demoDialogBox();
                                                                        } else {
                                                                          bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                          if (confirmDelete) {
                                                                            await controller.removeProduct(productModel);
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
                                                            )),
                                                        ]))
                                                    .toList()),
                                  ),
                                ),
                              ),
                              spaceH(),
                              ResponsiveWidget.isMobile(context)
                                  ? Visibility(
                                      visible: controller.totalPage.value > 1,
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            WebPagination(
                                              currentPage: controller.currentPage.value,
                                              totalPage: controller.totalPage.value,
                                              displayItemCount: controller.pageValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setPagination(controller.totalItemPerPage.value);
                                              },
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
                                          )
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
        });
  }
}

class AddAdminProductDialog extends StatelessWidget {
  final ProductModel? productModel;
  final bool isEditing;

  const AddAdminProductDialog({super.key, this.productModel, this.isEditing = false});

  final double boxSize = 80;

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final controller = Get.put(AdminProductsController());
    if (isEditing == true && productModel != null) {
      controller.getArguments(productModel!);
    }
    return GetX<AdminProductsController>(
      builder: (_) {
        return CustomDialog(
          width: ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * .6 : MediaQuery.of(context).size.width * .8,
          title: controller.isEditing.value ? "Edit Item".tr : "Add Item".tr,
          controller: controller,
          widgetList: [
            Visibility(
              visible: controller.isEditing.value,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "✍ Edit your Item here".tr,
                    fontFamily: FontFamily.bold,
                    fontSize: 16,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: controller.isEditing.value == true
                      ? InkWell(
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
                                controller.imageController.value.text = img.name;
                                controller.imageFile.value = imageFile;
                                controller.mimeType.value = "${img.mimeType}";
                              }
                            }
                          },
                          child: DottedBorder(
                            options: RoundedRectDottedBorderOptions(
                              dashPattern: const [6, 6, 6, 6],
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                              radius: const Radius.circular(12),
                            ),
                            child: Container(
                                height: 150.h,
                                width: 250.h,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                                child: NetworkImageWidget(
                                  imageUrl: controller.imageFile.value.path.isEmpty ? controller.imageURL.value : controller.imageFile.value.path,
                                  height: 150.h,
                                  fit: BoxFit.contain,
                                )),
                          ),
                        )
                      : InkWell(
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
                                controller.imageController.value.text = img.name;
                                controller.imageFile.value = imageFile;
                                controller.mimeType.value = "${img.mimeType}";
                              }
                            }
                          },
                          child: DottedBorder(
                            options: RoundedRectDottedBorderOptions(
                              dashPattern: const [6, 6, 6, 6],
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                              radius: const Radius.circular(12),
                            ),
                            child: Container(
                                height: 150.h,
                                width: 250.h,
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(12)),
                                ),
                                child: controller.imageFile.value.path.isNotEmpty
                                    ? NetworkImageWidget(
                                        imageUrl: controller.imageFile.value.path,
                                        height: 150.h,
                                        fit: BoxFit.contain,
                                      )
                                    : Padding(
                                        padding: paddingEdgeInsets(),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              SvgPicture.asset(
                                                "assets/icons/ic_upload.svg",
                                                color: AppThemeData.lynch500,
                                              ),
                                              spaceH(height: 16),
                                              TextCustom(
                                                title: "Upload Image".tr,
                                                maxLine: 2,
                                                color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                                fontFamily: FontFamily.regular,
                                              ),
                                              TextCustom(
                                                title: "image must be a .jpg, .jpeg".tr,
                                                maxLine: 1,
                                                fontSize: 12,
                                                color: AppThemeData.secondary300,
                                                fontFamily: FontFamily.light,
                                              ),
                                            ],
                                          ),
                                        ),
                                      )),
                          ),
                        ),
                ),
                spaceH(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset("assets/icons/ic_scroll.svg"),
                        spaceW(width: 8),
                        TextCustom(
                          title: "Item Details".tr,
                          fontSize: 16,
                          fontFamily: FontFamily.medium,
                        ),
                        Spacer(),
                        if (Constant.aiSetting!.active == true)
                          InkWell(
                            onTap: controller.generateVariationDataGenerated.value
                                ? null
                                : () {
                                    FocusManager.instance.primaryFocus?.unfocus();
                                    controller.generateFullProduct();
                                  },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppThemeData.primary300,
                                      AppThemeData.accent300,
                                      AppThemeData.blue300, // replaced info300 with blue300
                                    ],
                                  ).createShader(bounds),
                                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 6),
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [
                                      AppThemeData.primary300,
                                      AppThemeData.accent300,
                                      AppThemeData.blue300, // replaced info300 with blue300
                                    ],
                                  ).createShader(bounds),
                                  child: controller.generateVariationDataGenerated.value
                                      ? TextCustom(title: "Please Wait..".tr)
                                      : TextCustom(
                                          title: "Generate".tr,
                                          fontFamily: FontFamily.medium,
                                          color: Colors.white,
                                        ),
                                ),
                              ],
                            ),
                          )
                      ],
                    ),
                    spaceH(height: 16),
                    AnimatedBorderContainer(
                      isLoading: controller.generateVariationDataGenerated.value,
                      padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                      child: Column(
                        children: [
                          CustomTextFormField(hintText: "Enter Item Name".tr, title: "Item Name *".tr, controller: controller.itemNameController.value),
                          spaceH(height: 16),
                          CustomTextFormField(
                            hintText: "Enter Item Description".tr,
                            title: "Item Description *".tr,
                            controller: controller.itemDescriptionController.value,
                            maxLine: 4,
                          )
                        ],
                      ),
                    ).marginOnly(top: controller.generateVariationDataGenerated.value ? 10 : 0),
                    spaceH(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              textInputType: TextInputType.number,
                              title: "Food Preparation Time".tr,
                              hintText: "Enter Food Preparation Time (In Minutes)".tr,
                              controller: controller.foodPreparationController.value),
                        ),
                        spaceW(width: 20),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Item Type *".tr,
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
                                          title: "Select Item Type".tr,
                                          fontSize: 14,
                                          fontFamily: FontFamily.regular,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400),
                                      onChanged: (String? taxType) {
                                        controller.selectedItemType.value = taxType ?? "Veg";
                                      },
                                      initialValue: controller.selectedItemType.value,
                                      icon: const Icon(Icons.keyboard_arrow_down_outlined),
                                      items: controller.itemType.map<DropdownMenuItem<String>>((String value) {
                                        return DropdownMenuItem(
                                          value: value,
                                          child: TextCustom(
                                            title: value.tr,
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
                              )),
                              spaceW(width: 30),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextCustom(
                                      title: "In Stock *".tr,
                                      fontSize: 14,
                                    ),
                                    Transform.scale(
                                      scale: 0.8,
                                      child: CupertinoSwitch(
                                        activeTrackColor: AppThemeData.primary300,
                                        value: controller.itemInStock.value,
                                        onChanged: (value) {
                                          controller.itemInStock.value = value;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    spaceH(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AnimatedBorderContainer(
                              isLoading: controller.generateVariationDataGenerated.value,
                              padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Category *".tr,
                                    fontSize: 14,
                                  ),
                                  spaceH(height: 10),
                                  DropdownButtonFormField<CategoryModel>(
                                    isExpanded: true,
                                    dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                    onChanged: (value) {
                                      controller.selectedCategory.value = value!;
                                      controller.selectedSubCategory.value = SubCategoryModel();
                                      controller.getSubCategory(controller.selectedCategory.value.id.toString());
                                    },
                                    initialValue: controller.selectedCategory.value.id == null ? null : controller.selectedCategory.value,
                                    items: controller.categoryList.map((item) {
                                      return DropdownMenuItem<CategoryModel>(
                                        value: item,
                                        child: TextCustom(
                                          title: item.categoryName.toString(),
                                          fontFamily: FontFamily.regular,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
                                        ),
                                      );
                                    }).toList(),
                                    validator: (value) => value != null ? null : "This field required".tr,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_outlined,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    // dropdownColor: themeChange.isDarkTheme() ? AppThemeData.grey800 : AppThemeData.grey200,
                                    focusColor: Colors.transparent,
                                    elevation: 0,
                                    hint: TextCustom(
                                      title: "Select Category".tr,
                                      fontSize: 14,
                                      fontFamily: FontFamily.regular,
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                    ),
                                    style: TextStyle(
                                        fontFamily: FontFamily.medium, color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack, fontSize: 14),
                                    decoration: Constant.DefaultInputDecoration(context),
                                  ),
                                ],
                              )),
                        ),
                        spaceW(width: 20),
                        Expanded(
                          child: AnimatedBorderContainer(
                              isLoading: controller.generateVariationDataGenerated.value,
                              padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Sub category *".tr,
                                    fontSize: 14,
                                  ),
                                  spaceH(height: 10),
                                  DropdownButtonFormField<SubCategoryModel>(
                                    isExpanded: true,
                                    onChanged: (value) {
                                      controller.selectedSubCategory.value = value!;
                                    },
                                    initialValue: controller.selectedSubCategory.value.id == null ? null : controller.selectedSubCategory.value,
                                    items: controller.subCategoryList.map((item) {
                                      return DropdownMenuItem<SubCategoryModel>(
                                        value: item,
                                        child: TextCustom(
                                          title: item.subCategoryName.toString(),
                                          fontFamily: FontFamily.regular,
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
                                        ),
                                      );
                                    }).toList(),
                                    validator: (value) => value != null ? null : "This field required".tr,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_outlined,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                    focusColor: Colors.transparent,
                                    elevation: 0,
                                    hint: TextCustom(
                                      title: "Select Sub Category".tr,
                                      fontSize: 14,
                                      fontFamily: FontFamily.regular,
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                                    ),
                                    style: TextStyle(
                                        color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack, fontFamily: FontFamily.medium, fontSize: 14),
                                    decoration: Constant.DefaultInputDecoration(context),
                                  )
                                ],
                              )),
                        )
                      ],
                    ),
                    spaceH(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedBorderContainer(
                                  isLoading: controller.generateVariationDataGenerated.value,
                                  padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                                  child: CustomTextFormField(
                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                      textInputType: TextInputType.number,
                                      hintText: "Enter Item Price".tr,
                                      title: "Price *".tr,
                                      controller: controller.itemPriceController.value))
                              .marginOnly(top: controller.generateVariationDataGenerated.value ? 10 : 0),
                        ),
                        spaceW(width: 20),
                        Expanded(
                          child: CustomTextFormField(
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              textInputType: TextInputType.number,
                              hintText: "Enter Max Purchase Quantity".tr,
                              title: "Max Purchase Quantity *".tr,
                              controller: controller.maxQtyController.value),
                        )
                      ],
                    ),
                    spaceH(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedBorderContainer(
                                  isLoading: controller.generateVariationDataGenerated.value,
                                  padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 10) : EdgeInsets.zero,
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                                  child: CustomTextFormField(
                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                      textInputType: TextInputType.number,
                                      hintText: "Enter Discount".tr,
                                      title: "Discount *".tr,
                                      controller: controller.discountController.value))
                              .marginOnly(top: controller.generateVariationDataGenerated.value ? 10 : 0),
                        ),
                        spaceW(width: 20),
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: DropdownButtonFormField(
                            isExpanded: true,
                            onChanged: (value) {
                              controller.selectedDiscountType.value = value!;
                            },
                            initialValue: controller.selectedDiscountType.value.isEmpty ? null : controller.selectedDiscountType.value,
                            items: controller.discountType.map((item) {
                              return DropdownMenuItem<String>(value: item, child: TextCustom(title: item));
                            }).toList(),
                            validator: (value) => value != null ? null : "This field required".tr,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_outlined,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                            focusColor: Colors.transparent,
                            elevation: 0,
                            hint: TextCustom(
                              title: "Discount Type".tr,
                              fontSize: 14,
                              fontFamily: FontFamily.regular,
                              color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                            ),
                            style: TextStyle(color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack, fontFamily: FontFamily.medium, fontSize: 14),
                            decoration: Constant.DefaultInputDecoration(context),
                          ),
                        ).expand(),
                      ],
                    ),
                    spaceH(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Item Tag *".tr,
                          fontSize: 14,
                        ),
                        spaceH(height: 10),
                        Wrap(
                          children: List.generate(
                            controller.tagsList.length,
                            (index) {
                              return InkWell(
                                onTap: () {
                                  controller.selectedTags.value = controller.tagsList[index];
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8, right: 8),
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: controller.selectedTags.value == controller.tagsList[index]
                                            ? AppThemeData.secondary300
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.lynch800
                                                : AppThemeData.lynch100,
                                        borderRadius: BorderRadius.circular(30)),
                                    padding: paddingEdgeInsets(horizontal: 24, vertical: 12),
                                    child: TextCustom(
                                      title: controller.tagsList[index],
                                      color: controller.selectedTags.value == controller.tagsList[index]
                                          ? AppThemeData.lynch50
                                          : themeChange.isDarkTheme()
                                              ? AppThemeData.lynch400
                                              : AppThemeData.lynch600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      ],
                    ),
                    spaceH(height: 16),
                    AnimatedBorderContainer(
                        isLoading: controller.generateVariationDataGenerated.value,
                        padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 0) : EdgeInsets.zero,
                        color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              padding: paddingEdgeInsets(),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Add ons *".tr,
                                    fontSize: 16,
                                    fontFamily: FontFamily.medium,
                                  ),
                                  spaceH(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: CustomTextFormField(hintText: "Enter Addons Name".tr, title: "Addons Name".tr, controller: controller.addonsNameController.value),
                                      ),
                                      spaceW(width: 20),
                                      Expanded(
                                        child: CustomTextFormField(
                                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                            textInputType: TextInputType.number,
                                            hintText: "Enter Addons Price".tr,
                                            title: "Addons Price".tr,
                                            controller: controller.addonsPriceController.value),
                                      ),
                                      spaceW(width: 20),
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          TextCustom(
                                            title: "In Stock".tr,
                                            fontSize: 14,
                                          ),
                                          Transform.scale(
                                            scale: 0.8,
                                            child: FittedBox(
                                              child: CupertinoSwitch(
                                                activeTrackColor: AppThemeData.primary300,
                                                value: controller.addonsInStock.value,
                                                onChanged: (value) {
                                                  controller.addonsInStock.value = value;
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 12),
                                  Row(
                                    children: [
                                      const Spacer(),
                                      CustomButtonWidget(
                                        height: 40,
                                        title: "Save Addons".tr,
                                        onPress: () {
                                          if (controller.addonsPriceController.value.text.isEmpty) {
                                            return ShowToastDialog.errorToast(" Addon price is required.".tr);
                                          } else if (controller.addonsNameController.value.text.isEmpty) {
                                            return ShowToastDialog.errorToast(" Addon name is required.".tr);
                                          } else {
                                            controller.addonsList.add(AddonsModel(
                                                inStock: controller.addonsInStock.value,
                                                name: controller.addonsNameController.value.text,
                                                price: controller.addonsPriceController.value.text));
                                            controller.update();

                                            controller.addonsNameController.value.clear();
                                            controller.addonsPriceController.value.clear();
                                            controller.addonsInStock.value = true;
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 10),
                                ],
                              ),
                            ),
                          ],
                        )).marginOnly(top: controller.generateVariationDataGenerated.value ? 10 : 0),
                    if (controller.addonsList.isNotEmpty) ...{
                      ListView.builder(
                        shrinkWrap: true,
                        itemCount: controller.addonsList.length,
                        itemBuilder: (context, index) {
                          return Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: controller.addonsList[index].name.toString(),
                                        fontSize: 16,
                                        fontFamily: FontFamily.medium,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch900,
                                      ),
                                      TextCustom(
                                        title: Constant.amountShow(amount: controller.addonsList[index].price.toString()),
                                        fontSize: 16,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch400 : AppThemeData.lynch600,
                                      ),
                                      Row(
                                        children: [
                                          TextCustom(
                                            title: "In Stock".tr,
                                            fontSize: 16,
                                          ),
                                          spaceW(),
                                          Obx(
                                            () => SizedBox(
                                              height: 26.h,
                                              child: FittedBox(
                                                child: CupertinoSwitch(
                                                  activeTrackColor: AppThemeData.primary300,
                                                  value: controller.addonsList[index].inStock!,
                                                  onChanged: (value) {},
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                spaceW(),
                                InkWell(
                                  onTap: () {
                                    controller.addonsList.remove(controller.addonsList[index]);
                                  },
                                  child: SvgPicture.asset(
                                    "assets/icons/ic_delete.svg",
                                    color: AppThemeData.danger300,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    },
                    spaceH(height: 16),
                    AnimatedBorderContainer(
                      isLoading: controller.generateVariationDataGenerated.value,
                      padding: controller.generateVariationDataGenerated.value ? EdgeInsets.fromLTRB(10, 10, 10, 0) : EdgeInsets.zero,
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                      child: Container(
                        padding: paddingEdgeInsets(),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextCustom(
                              title: "Add Variations *".tr,
                              fontSize: 16,
                              fontFamily: FontFamily.medium,
                            ),
                            spaceH(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextFormField(
                                    hintText: "Enter Variations Name".tr,
                                    title: "Variations Name".tr,
                                    controller: controller.variationNameController.value,
                                  ),
                                ),
                                spaceW(width: 20),
                                Obx(() {
                                  return Transform.scale(
                                    scale: 0.8,
                                    child: CupertinoSwitch(
                                      activeTrackColor: AppThemeData.primary300,
                                      value: controller.variationInStockDemo.value,
                                      onChanged: (value) {
                                        controller.variationInStockDemo.value = value;
                                      },
                                    ),
                                  );
                                }),
                              ],
                            ),
                            spaceH(),
                            Row(
                              children: [
                                const Spacer(),
                                CustomButtonWidget(
                                  height: 40,
                                  title: "Save Variation".tr,
                                  onPress: () {
                                    if (controller.variationNameController.value.text.isEmpty) {
                                      return ShowToastDialog.errorToast("Variation name is required.".tr);
                                    }
                                    controller.addVariation(
                                      controller.variationNameController.value.text,
                                      true, // Default to in-stock
                                    );
                                  },
                                ),
                              ],
                            ),
                            spaceH(),
                          ],
                        ),
                      ),
                    ),
                    Obx(
                      () => ListView.builder(
                        shrinkWrap: true,
                        itemCount: controller.variationList.length,
                        itemBuilder: (context, variationIndex) {
                          VariationModel variation = controller.variationList[variationIndex];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextCustom(
                                      title: variation.name ?? "Unnamed Variation".tr,
                                      fontSize: 16,
                                    ),
                                    Row(
                                      children: [
                                        SizedBox(
                                          height: 26.h,
                                          child: FittedBox(
                                            child: CupertinoSwitch(
                                              activeTrackColor: AppThemeData.primary300,
                                              value: variation.inStock ?? true,
                                              onChanged: (value) {
                                                variation.inStock = value;
                                                controller.variationList.refresh();
                                              },
                                            ),
                                          ),
                                        ),
                                        spaceW(),
                                        InkWell(
                                          onTap: () {
                                            controller.removeOptionToVariation(
                                              variationIndex,
                                            );
                                          },
                                          child: SvgPicture.asset(
                                            "assets/icons/ic_delete.svg",
                                            color: AppThemeData.danger300,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ).paddingOnly(bottom: 8),
                                if (variation.optionList != null)
                                  ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: variation.optionList!.length,
                                    itemBuilder: (context, optionIndex) {
                                      OptionModel option = variation.optionList![optionIndex];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    TextCustom(title: option.name.toString()),
                                                    TextCustom(
                                                      // title: option.price.toString()
                                                      title: Constant.amountShow(amount: option.price.toString()), fontSize: 14, fontFamily: FontFamily.regular,
                                                    ),
                                                  ],
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    controller.removeOptionFromVariation(
                                                      variationIndex,
                                                      optionIndex,
                                                    );
                                                  },
                                                  child: SvgPicture.asset(
                                                    "assets/icons/ic_delete.svg",
                                                    color: AppThemeData.danger300,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (optionIndex != variation.optionList!.length - 1)
                                              Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 10),
                                                child: Divider(
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch600 : AppThemeData.lynch200,
                                                ),
                                              )
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                spaceH(height: 24),
                                Container(
                                  padding: paddingEdgeInsets(),
                                  decoration: BoxDecoration(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: CustomTextFormField(
                                          hintText: "Enter Option Name".tr,
                                          controller: controller.optionNameController.value,
                                          title: "Option Name".tr,
                                        ),
                                      ),
                                      spaceW(width: 10),
                                      Expanded(
                                        child: CustomTextFormField(
                                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                          textInputType: TextInputType.number,
                                          hintText: "Enter Option Price".tr,
                                          controller: controller.optionPriceController.value,
                                          title: "Option Price".tr,
                                        ),
                                      ),
                                      spaceW(),
                                      CustomButtonWidget(
                                        height: 40,
                                        title: "Save".tr,
                                        onPress: () {
                                          if (controller.optionNameController.value.text.isEmpty) {
                                            ShowToastDialog.errorToast("Please enter an option name.".tr);
                                          } else if (controller.optionPriceController.value.text.isEmpty) {
                                            ShowToastDialog.errorToast("Please enter an option price.".tr);
                                          } else {
                                            controller.addOptionToVariation(
                                              variationIndex,
                                              controller.optionNameController.value.text,
                                              controller.optionPriceController.value.text,
                                            );
                                          }
                                        },
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                )
              ],
            )
          ],
          bottomWidgetList: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButtonWidget(
                  title: "Close".tr,
                  buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                  onPress: () {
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
                    if (!controller.isEditing.value && controller.imageFile.value.path.isEmpty) {
                      ShowToastDialog.errorToast("Please upload an item image.".tr);
                      return;
                    }
                    if (controller.itemNameController.value.text.trim().isEmpty) {
                      ShowToastDialog.errorToast("Please enter item name.".tr);
                      return;
                    }
                    if (controller.itemDescriptionController.value.text.trim().isEmpty) {
                      ShowToastDialog.errorToast("Please enter item description.".tr);
                      return;
                    }

                    final priceText = controller.itemPriceController.value.text.trim();
                    final discountText = controller.discountController.value.text.trim();
                    final double price = double.tryParse(priceText) ?? 0;
                    final double discount = double.tryParse(discountText) ?? 0;

                    if (priceText.isEmpty) {
                      ShowToastDialog.errorToast("Please enter item price.".tr);
                      return;
                    }
                    if (price <= 0) {
                      ShowToastDialog.errorToast("Price cannot be zero or negative.".tr);
                      return;
                    }

                    if (discount > 0) {
                      double finalPrice = price;
                      if (controller.selectedDiscountType.value == "Fixed") {
                        if (discount >= price) {
                          ShowToastDialog.errorToast("Enter a valid discount less than the price.".tr);
                          return;
                        }
                        finalPrice = price - discount;
                      } else if (controller.selectedDiscountType.value == "Percentage") {
                        if (discount >= 100) {
                          ShowToastDialog.errorToast("Maximum allowed discount is 99%.".tr);
                          return;
                        }
                        finalPrice = price - ((price * discount) / 100);
                      }
                      if (finalPrice <= 0) {
                        ShowToastDialog.errorToast("Final price after discount must be greater than zero.".tr);
                        return;
                      }
                    }
                    if (controller.selectedItemType.value.isEmpty) {
                      ShowToastDialog.errorToast("Please select item type.".tr);
                      return;
                    }
                    if (controller.selectedCategory.value.id!.isEmpty) {
                      ShowToastDialog.errorToast("Please select category.".tr);
                      return;
                    }
                    if (controller.selectedSubCategory.value.id!.isEmpty) {
                      ShowToastDialog.errorToast("Please select sub category.".tr);
                      return;
                    }
                    if (controller.maxQtyController.value.text.trim().isEmpty) {
                      ShowToastDialog.errorToast("Please enter max quantity.".tr);
                      return;
                    }
                    if (controller.foodPreparationController.value.text.trim().isEmpty) {
                      ShowToastDialog.errorToast("Please enter food preparation time.".tr);
                      return;
                    }
                    if (controller.selectedTags.isEmpty) {
                      ShowToastDialog.errorToast("Please select at least one tag.".tr);
                      return;
                    }
                    controller.isEditing.value ? controller.updateProduct() : controller.saveItem();
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class ImportErrorsDialog extends StatelessWidget {
  final List<String> errors;

  const ImportErrorsDialog({super.key, required this.errors});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final width = ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * .5 : MediaQuery.of(context).size.width * .9;
    return Dialog(
      backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.primaryWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: AppThemeData.danger300, size: 24),
                spaceW(width: 10),
                Expanded(
                  child: TextCustom(
                    title: "Please fix these issues in the Excel sheet".tr,
                    fontSize: 16,
                    fontFamily: FontFamily.bold,
                  ),
                ),
              ],
            ),
            spaceH(height: 8),
            TextCustom(
              title: "No products were imported. Correct the rows below, then upload again.".tr,
              fontSize: 13,
              color: AppThemeData.lynch500,
            ),
            spaceH(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(errors.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppThemeData.danger300.withOpacity(0.4)),
                        ),
                        child: TextCustom(
                          title: errors[i],
                          fontSize: 13,
                          maxLine: 10,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            spaceH(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CustomButtonWidget(
                  title: "Close".tr,
                  buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                  onPress: () => Navigator.pop(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bright, attention-grabbing "Notes" button for the Admin Products action
/// row. Uses a blue gradient + icon + soft shadow so it reads as an info
/// affordance distinct from the download/import/create buttons next to it.
class _NotesButton extends StatelessWidget {
  final VoidCallback onPress;

  const _NotesButton({required this.onPress});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPress,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [AppThemeData.blue600, AppThemeData.blue800],
          ),
          boxShadow: [
            BoxShadow(
              color: AppThemeData.blue600.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lightbulb_outline, color: AppThemeData.primaryWhite, size: 16),
            spaceW(width: 6),
            TextCustom(
              title: "Notes".tr,
              color: AppThemeData.primaryWhite,
              fontFamily: FontFamily.bold,
              fontSize: 14,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the same column + format rules embedded in the downloaded xlsx,
/// so admins can scan the rules without opening the file.
class TemplateNotesDialog extends StatelessWidget {
  const TemplateNotesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final width = ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * .5 : MediaQuery.of(context).size.width * .9;
    final maxHeight = MediaQuery.of(context).size.height * 0.8;

    final cardBg = themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.primaryWhite;
    final subtleBg = themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch50;
    final divider = themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100;

    return Dialog(
      backgroundColor: cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppThemeData.primary500.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.description_outlined, color: AppThemeData.primary500),
                  ),
                  spaceW(),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Excel Template Format".tr,
                          fontSize: 18,
                          fontFamily: FontFamily.bold,
                        ),
                        spaceH(height: 2),
                        TextCustom(
                          title: "Follow these rules when preparing your import file.".tr,
                          fontSize: 13,
                          color: AppThemeData.lynch500,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppThemeData.lynch500),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              spaceH(height: 16),
              Divider(height: 1, color: divider),
              spaceH(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.view_column_outlined, size: 18, color: AppThemeData.primary500),
                          spaceW(width: 8),
                          TextCustom(
                            title: "Columns".tr,
                            fontSize: 15,
                            fontFamily: FontFamily.bold,
                          ),
                        ],
                      ),
                      spaceH(height: 10),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: subtleBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: ExcelImportUtils.headers.map((h) {
                            final required = ExcelImportUtils.requiredHeaders.contains(h);
                            return _ColumnPill(name: h, required: required, themeChange: themeChange);
                          }).toList(),
                        ),
                      ),
                      spaceH(height: 20),
                      Row(
                        children: [
                          Icon(Icons.rule, size: 18, color: AppThemeData.primary500),
                          spaceW(width: 8),
                          TextCustom(
                            title: "Format Rules".tr,
                            fontSize: 15,
                            fontFamily: FontFamily.bold,
                          ),
                        ],
                      ),
                      spaceH(height: 10),
                      ...ExcelImportUtils.templateNotes.map(
                        (note) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: AppThemeData.primary500,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              spaceW(width: 10),
                              Expanded(
                                child: TextCustom(
                                  title: note,
                                  fontSize: 14,
                                  fontFamily: FontFamily.regular,
                                  maxLine: 5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              spaceH(height: 16),
              Divider(height: 1, color: divider),
              spaceH(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtonWidget(
                    title: "Got it".tr,
                    onPress: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColumnPill extends StatelessWidget {
  final String name;
  final bool required;
  final DarkThemeProvider themeChange;

  const _ColumnPill({required this.name, required this.required, required this.themeChange});

  @override
  Widget build(BuildContext context) {
    final bg = required ? AppThemeData.primary500.withOpacity(0.12) : (themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.primaryWhite);
    final textColor = required ? AppThemeData.primary500 : (themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.lynch700);
    final borderColor = required ? AppThemeData.primary500.withOpacity(0.4) : (themeChange.isDarkTheme() ? AppThemeData.lynch600 : AppThemeData.lynch200);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextCustom(
            title: name,
            fontSize: 12,
            fontFamily: required ? FontFamily.bold : FontFamily.medium,
            color: textColor,
          ),
          if (required) ...[
            const SizedBox(width: 4),
            TextCustom(
              title: "*",
              fontSize: 12,
              fontFamily: FontFamily.bold,
              color: AppThemeData.primary500,
            ),
          ],
        ],
      ),
    );
  }
}
