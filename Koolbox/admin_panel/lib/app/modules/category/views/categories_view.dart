// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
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
import '../../../routes/app_pages.dart';
import '../controllers/categories_controller.dart';

/// Categories admin screen.
///
/// Standardised to the admin-panel detail-screen pattern:
///   1. Breadcrumb header card (icon + title + path + Add CTA)
///   2. KPI stats row (4 info tiles)
///   3. Section card (title + rows-per-page + DataTable + pagination)
///
/// Sub-category counts shown per row come from a single aggregate read
/// computed in the controller — no per-row Firestore queries.
class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CategoryController>(
      init: CategoryController(),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _headerCard(context, themeChange, controller),
                        const SizedBox(height: 16),
                        _statsRow(context, themeChange, controller),
                        const SizedBox(height: 16),
                        _categoriesCard(context, themeChange, controller),
                      ],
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

  // ────────────────────────────────────────────────────────────────────
  //  HEADER  CARD  —  responsive: row on desktop, stacked on mobile
  // ────────────────────────────────────────────────────────────────────
  Widget _headerCard(BuildContext context, DarkThemeProvider themeChange, CategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    final addButton = Constant.checkPermission("Category / Sub-Category", "isCreate")
        ? CustomButtonWidget(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            title: "+ Add Category".tr,
            onPress: () {
              controller.setDefaultData();
              showDialog(context: context, builder: (context) => const AddCategoryDialog());
            },
          )
        : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: LayoutBuilder(builder: (context, c) {
        final tight = c.maxWidth < 540;
        final identity = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.category_rounded, color: AppThemeData.primary500, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(title: controller.title.value.tr, fontSize: 20, fontFamily: FontFamily.bold),
                  const SizedBox(height: 4),
                  Row(children: [
                    InkWell(
                      onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                      child: TextCustom(
                        title: "Dashboard".tr,
                        fontSize: 13,
                        fontFamily: FontFamily.medium,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                      ),
                    ),
                    const TextCustom(title: ' / ', fontSize: 13, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                    TextCustom(title: controller.title.value.tr, fontSize: 13, fontFamily: FontFamily.medium, color: AppThemeData.primary500),
                  ]),
                ],
              ),
            ),
          ],
        );

        if (tight) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              identity,
              if (addButton != null) ...[
                const SizedBox(height: 14),
                Align(alignment: Alignment.centerLeft, child: addButton),
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: identity),
            if (addButton != null) ...[
              const SizedBox(width: 12),
              addButton,
            ],
          ],
        );
      }),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  KPI  STATS  ROW
  // ────────────────────────────────────────────────────────────────────
  Widget _statsRow(BuildContext context, DarkThemeProvider themeChange, CategoryController controller) {
    final tiles = [
      _KpiTile(
        label: "Total Categories".tr,
        value: () => "${controller.categoryList.length}",
        icon: Icons.category_rounded,
        tone: const Color(0xff7338B3),
      ),
      _KpiTile(
        label: "Active".tr,
        value: () => "${controller.activeCategoryCount.value}",
        icon: Icons.check_circle_rounded,
        tone: const Color(0xff0CB9C1),
      ),
      _KpiTile(
        label: "Inactive".tr,
        value: () => "${controller.categoryList.length - controller.activeCategoryCount.value}",
        icon: Icons.do_not_disturb_on_rounded,
        tone: const Color(0xffF85A40),
      ),
      _KpiTile(
        label: "Sub Categories".tr,
        value: () => "${controller.totalSubCategories.value}",
        icon: Icons.account_tree_rounded,
        tone: const Color(0xff0479C7),
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final cols = ResponsiveWidget.isMobile(context)
          ? 1
          : ResponsiveWidget.isTablet(context)
              ? 2
              : 4;
      const gap = 16.0;
      final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: tiles.map((t) => SizedBox(width: w, child: _kpiTile(themeChange, t))).toList(),
      );
    });
  }

  Widget _kpiTile(DarkThemeProvider themeChange, _KpiTile tile) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: tile.tone.withOpacity(isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(tile.icon, color: tile.tone, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: tile.label,
                  fontSize: 12,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch600,
                ),
                const SizedBox(height: 4),
                Obx(() => TextCustom(
                      title: tile.value(),
                      fontSize: 22,
                      fontFamily: FontFamily.bold,
                      color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                      maxLine: 1,
                      textOverflow: TextOverflow.ellipsis,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  CATEGORIES  TABLE  CARD
  // ────────────────────────────────────────────────────────────────────
  Widget _categoriesCard(BuildContext context, DarkThemeProvider themeChange, CategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark) BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header — title + subtitle on the left, rows-per-page on the right.
          LayoutBuilder(builder: (context, c) {
            final tight = c.maxWidth < 540;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: "All Categories".tr,
                  fontSize: 16,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                ),
                const SizedBox(height: 2),
                Obx(() => TextCustom(
                      title: "${controller.categoryList.length} ${'categories'.tr}",
                      fontSize: 12,
                      color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                    )),
              ],
            );
            final rowsControl = NumberOfRowsDropDown(controller: controller);
            if (tight) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBlock,
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: rowsControl),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: titleBlock),
                const SizedBox(width: 12),
                rowsControl,
              ],
            );
          }),
          const SizedBox(height: 16),
          if (controller.isLoading.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Constant.loader()),
            )
          else if (controller.categoryList.isEmpty)
            EmptyStateView(
              icon: Icons.category_rounded,
              title: "No Categories Yet".tr,
              subtitle: "Categories help organise the products customers browse. Add your first category to start grouping menu items and unlock filtering on the customer app.".tr,
              tone: AppThemeData.primary500,
              actionLabel: Constant.checkPermission("Category / Sub-Category", "isCreate") ? "Add Category".tr : null,
              onAction: Constant.checkPermission("Category / Sub-Category", "isCreate")
                  ? () {
                      controller.setDefaultData();
                      showDialog(context: context, builder: (context) => const AddCategoryDialog());
                    }
                  : null,
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: Constant.tableWidth(context)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _categoriesTable(context, themeChange, controller),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Visibility(
                  visible: controller.totalPage.value > 1,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: WebPagination(
                        currentPage: controller.currentPage.value,
                        totalPage: controller.totalPage.value,
                        displayItemCount: controller.pageCategoryValue("5"),
                        onPageChanged: (page) {
                          controller.currentPage.value = page;
                          controller.setCategoriesPagination(controller.totalItemPerPage.value);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _categoriesTable(BuildContext context, DarkThemeProvider themeChange, CategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    if (controller.currentPageCategory.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: TextCustom(title: "No Data available".tr, textAlign: TextAlign.center),
      );
    }
    return DataTable(
      horizontalMargin: 20,
      columnSpacing: 30,
      dataRowMaxHeight: 65,
      headingRowHeight: 60,
      border: TableBorder.all(
        color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        borderRadius: BorderRadius.circular(12),
      ),
      headingRowColor: WidgetStateColor.resolveWith(
        (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
      ),
      columns: [
        CommonUI.dataColumnWidget(context, columnTitle: "Image".tr, width: ResponsiveWidget.isMobile(context) ? 70 : 80),
        CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 180 : MediaQuery.of(context).size.width * 0.20),
        CommonUI.dataColumnWidget(context, columnTitle: "Sub Categories".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10),
        CommonUI.dataColumnWidget(context, columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 100 : 200),
        if (Constant.checkPermission("Category / Sub-Category", "isUpdate") || Constant.checkPermission("Category / Sub-Category", "isDelete"))
          CommonUI.dataColumnWidget(context, columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 100 : 100),
      ],
      rows: controller.currentPageCategory.map((category) => _categoryRow(context, themeChange, controller, category)).toList(),
    );
  }

  DataRow _categoryRow(BuildContext context, DarkThemeProvider themeChange, CategoryController controller, CategoryModel category) {
    final isDark = themeChange.isDarkTheme();
    final subCount = controller.subCategoryCountFor(category.id);
    return DataRow(cells: [
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: NetworkImageWidget(imageUrl: '${category.image}', height: 40, width: 40),
          ),
        ),
      ),
      DataCell(TextCustom(title: category.categoryName ?? "—")),
      DataCell(_subCountChip(subCount, isDark)),
      DataCell(_statusPill(category.active ?? false, isDark)),
      if (Constant.checkPermission("Category / Sub-Category", "isUpdate") || Constant.checkPermission("Category / Sub-Category", "isDelete"))
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (Constant.checkPermission("Category / Sub-Category", "isUpdate"))
                Transform.scale(
                  scale: 0.8,
                  child: CupertinoSwitch(
                    activeTrackColor: AppThemeData.primary500,
                    value: category.active ?? false,
                    onChanged: (value) async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        if (Constant.checkPermission("Category / Sub-Category", "isUpdate") == false) {
                          ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                          return;
                        }
                        category.active = value;
                        await FireStoreUtils.updateCategory(category);
                        controller.getData();
                      }
                    },
                  ),
                ),
              if (Constant.checkPermission("Category / Sub-Category", "isUpdate"))
                InkWell(
                  onTap: () async {
                    controller.setEditData(category);
                    showDialog(context: context, builder: (context) => const AddCategoryDialog());
                  },
                  child: SvgPicture.asset(
                    "assets/icons/ic_edit.svg",
                    color: AppThemeData.lynch400,
                    height: 16,
                    width: 16,
                  ),
                ).paddingOnly(left: 8, right: 12),
              if (Constant.checkPermission("Category / Sub-Category", "isDelete"))
                InkWell(
                  onTap: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                      if (confirmDelete) {
                        await controller.removeCategory(category);
                      }
                    }
                  },
                  child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16, width: 16),
                ),
            ],
          ),
        ),
    ]);
  }

  Widget _subCountChip(int count, bool isDark) {
    final tone = count > 0 ? const Color(0xff0479C7) : AppThemeData.lynch400;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.account_tree_rounded, size: 14, color: tone),
          const SizedBox(width: 6),
          TextCustom(title: "$count", fontSize: 12, fontFamily: FontFamily.bold, color: tone),
        ],
      ),
    );
  }

  Widget _statusPill(bool active, bool isDark) {
    final tone = active ? AppThemeData.success300 : AppThemeData.danger300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextCustom(
        title: active ? "Active".tr : "Inactive".tr,
        fontSize: 12,
        fontFamily: FontFamily.medium,
        color: tone,
      ),
    );
  }
}

class _KpiTile {
  final String label;
  final String Function() value;
  final IconData icon;
  final Color tone;

  const _KpiTile({required this.label, required this.value, required this.icon, required this.tone});
}

// ======================================================================
//  ADD / EDIT  CATEGORY  DIALOG
// ======================================================================
class AddCategoryDialog extends StatelessWidget {
  const AddCategoryDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<CategoryController>(
      init: CategoryController(),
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
                Row(children: [
                  Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
                            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                          ),
                          child: TextCustom(title: controller.isEditing.value ? "Edit Category".tr : "Add Category".tr, fontSize: 18))
                      .expand(),
                ]),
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
                                        imageUrl: controller.imageFile.value.path.isNotEmpty ? controller.imageFile.value.path : controller.imageURL.value,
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
                                              controller.categoryImageName.value.text = img.name;
                                              controller.imageFile.value = imageFile;
                                              controller.mimeType.value = "${img.mimeType}";
                                              controller.isImageUpdated.value = true;
                                            }
                                          }
                                        },
                                        child: controller.imageFile.value.path.isEmpty ? const Icon(Icons.add, color: AppThemeData.lynch500) : const SizedBox(),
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
                                              controller.categoryImageName.value.text = img.name;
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
                                                  TextCustom(
                                                    title: "upload image".tr,
                                                    fontSize: 16,
                                                    color: AppThemeData.lynch500,
                                                    fontFamily: FontFamily.medium,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  const Icon(Icons.file_upload_outlined, color: AppThemeData.lynch500),
                                                ],
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      CustomTextFormField(hintText: "Enter Category Name".tr, title: "Category Name".tr, controller: controller.categoryNameController.value),
                      spaceH(height: 20),
                      TextCustom(title: "Status".tr, fontSize: 14),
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
                            onPress: () async {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                                return;
                              }
                              if (controller.categoryNameController.value.text.isEmpty) {
                                ShowToastDialog.errorToast("Please enter category name".tr);
                                return;
                              }
                              if (!controller.isEditing.value && controller.imageFile.value.path.isEmpty) {
                                ShowToastDialog.errorToast("Please upload category image".tr);
                                return;
                              }
                              Constant.waitingLoader();
                              try {
                                if (controller.isEditing.value) {
                                  String url = controller.isImageUpdated.value
                                      ? await FireStoreUtils.uploadPic(
                                          PickedFile(controller.imageFile.value.path),
                                          "categoryImage",
                                          controller.editingId.value,
                                          controller.mimeType.value,
                                        )
                                      : controller.imageURL.value;
                                  CategoryModel categoryModel = CategoryModel(
                                    id: controller.editingId.value,
                                    image: url,
                                    active: controller.isActive.value,
                                    categoryName: controller.categoryNameController.value.text.trim(),
                                  );
                                  bool isSaved = await FireStoreUtils.updateCategory(categoryModel);
                                  if (isSaved) {
                                    controller.setDefaultData();
                                    controller.getData();
                                    Get.back(closeOverlays: true);
                                  } else {
                                    ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
                                  }
                                } else {
                                  String docId = Constant.getRandomString(20);
                                  String url = await FireStoreUtils.uploadPic(
                                    PickedFile(controller.imageFile.value.path),
                                    "categoryImage",
                                    docId,
                                    controller.mimeType.value,
                                  );
                                  CategoryModel categoryModel = CategoryModel(
                                    id: docId,
                                    image: url,
                                    categoryName: controller.categoryNameController.value.text.trim(),
                                    active: controller.isActive.value,
                                  );
                                  bool isSaved = await FireStoreUtils.addCategory(categoryModel);
                                  if (isSaved) {
                                    controller.setDefaultData();
                                    controller.getData();
                                    Get.back(closeOverlays: true);
                                  } else {
                                    ShowToastDialog.errorToast("An error occurred. Please try again.".tr);
                                  }
                                }
                              } catch (e) {
                                Get.back();
                                ShowToastDialog.errorToast("Something went wrong. Please try again.".tr);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
