// ignore_for_file: deprecated_member_use, void_checks

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../../../routes/app_pages.dart';
import '../controllers/sub_categories_controller.dart';

/// Sub-categories admin screen.
///
/// Same standardised pattern as Categories. The big perf win here is
/// the table no longer fires a Firestore read per row to look up the
/// parent category name — the controller pre-builds an `id → name` map
/// during the initial load and the table reads from it directly.
class SubCategoryView extends GetView<SubCategoryController> {
  const SubCategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SubCategoryController>(
      init: SubCategoryController(),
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
                        _subCategoriesCard(context, themeChange, controller),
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
  //  HEADER  CARD
  // ────────────────────────────────────────────────────────────────────
  Widget _headerCard(BuildContext context, DarkThemeProvider themeChange, SubCategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    final addButton = Constant.checkPermission("Category / Sub-Category", "isCreate")
        ? CustomButtonWidget(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            title: "+ Add Sub Category".tr,
            onPress: () {
              controller.setDefaultData();
              showDialog(context: context, builder: (context) => const AddSubCategoryDialog());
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
          if (!isDark)
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: LayoutBuilder(builder: (context, c) {
        final tight = c.maxWidth < 540;
        final identity = Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.account_tree_rounded, color: AppThemeData.primary500, size: 24),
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
  //  SUB-CATEGORIES  TABLE  CARD
  // ────────────────────────────────────────────────────────────────────
  Widget _subCategoriesCard(BuildContext context, DarkThemeProvider themeChange, SubCategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark)
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 4)),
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
                  title: "All Sub Categories".tr,
                  fontSize: 16,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                ),
                const SizedBox(height: 2),
                Obx(() => TextCustom(
                      title: "${controller.subCategoryList.length} ${'sub categories'.tr}",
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
          else if (controller.subCategoryList.isEmpty)
            EmptyStateView(
              icon: Icons.account_tree_rounded,
              title: "No Sub Categories Yet".tr,
              subtitle:
                  "Sub categories live under a parent category and let customers drill down to a more specific selection. Add your first sub category to start.".tr,
              tone: AppThemeData.primary500,
              actionLabel: Constant.checkPermission("Category / Sub-Category", "isCreate") ? "Add Sub Category".tr : null,
              onAction: Constant.checkPermission("Category / Sub-Category", "isCreate")
                  ? () {
                      controller.setDefaultData();
                      showDialog(context: context, builder: (context) => const AddSubCategoryDialog());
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
                      child: _subCategoriesTable(context, themeChange, controller),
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
                        displayItemCount: controller.pageSubCategoryValue("5"),
                        onPageChanged: (page) {
                          controller.currentPage.value = page;
                          controller.setSubCategoriesPagination(controller.totalItemPerPage.value);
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

  Widget _subCategoriesTable(BuildContext context, DarkThemeProvider themeChange, SubCategoryController controller) {
    final isDark = themeChange.isDarkTheme();
    if (controller.currentPageSubCategory.isEmpty) {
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
        CommonUI.dataColumnWidget(context, columnTitle: "Sub Category".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.22),
        CommonUI.dataColumnWidget(context, columnTitle: "Category".tr, width: ResponsiveWidget.isMobile(context) ? 200 : MediaQuery.of(context).size.width * 0.22),
        if (Constant.checkPermission("Category / Sub-Category", "isUpdate") || Constant.checkPermission("Category / Sub-Category", "isDelete"))
          CommonUI.dataColumnWidget(context, columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.10),
      ],
      rows: controller.currentPageSubCategory.map((sub) => _subCategoryRow(context, themeChange, controller, sub)).toList(),
    );
  }

  DataRow _subCategoryRow(BuildContext context, DarkThemeProvider themeChange, SubCategoryController controller, SubCategoryModel sub) {
    final isDark = themeChange.isDarkTheme();
    // Cached lookup — no FutureBuilder, no per-row Firestore read.
    final categoryName = controller.categoryNameFor(sub.categoryId);
    final hasParent = sub.categoryId != null && (controller.categoryNameFor(sub.categoryId) != "Category not assigned".tr);

    return DataRow(cells: [
      DataCell(TextCustom(title: sub.subCategoryName ?? "—")),
      DataCell(_categoryChip(categoryName, hasParent, isDark)),
      if (Constant.checkPermission("Category / Sub-Category", "isUpdate") || Constant.checkPermission("Category / Sub-Category", "isDelete"))
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (Constant.checkPermission("Category / Sub-Category", "isUpdate"))
                InkWell(
                  onTap: () async {
                    controller.getArguments(sub);
                    controller.isEditing.value = true;
                    showDialog(context: context, builder: (context) => const AddSubCategoryDialog());
                  },
                  child: SvgPicture.asset(
                    "assets/icons/ic_edit.svg",
                    color: AppThemeData.lynch400,
                    height: 16,
                    width: 16,
                  ),
                ).paddingOnly(right: 16),
              if (Constant.checkPermission("Category / Sub-Category", "isDelete"))
                InkWell(
                  onTap: () async {
                    if (Constant.isDemo) {
                      DialogBox.demoDialogBox();
                    } else {
                      bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                      if (confirmDelete) {
                        await controller.removeCategory(sub);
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

  /// Coloured chip for the parent category. Greyed out when the parent
  /// is missing or pointing at a deleted record so it's easy to spot
  /// orphaned sub-categories.
  Widget _categoryChip(String name, bool hasParent, bool isDark) {
    final tone = hasParent ? const Color(0xff0CB9C1) : AppThemeData.lynch400;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tone.withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(hasParent ? Icons.category_rounded : Icons.help_outline_rounded, size: 14, color: tone),
          const SizedBox(width: 6),
          TextCustom(
            title: name,
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: tone,
            maxLine: 1,
            textOverflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ======================================================================
//  ADD / EDIT  SUB-CATEGORY  DIALOG
// ======================================================================
class AddSubCategoryDialog extends StatelessWidget {
  const AddSubCategoryDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SubCategoryController>(
      init: SubCategoryController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.isEditing.value ? "Edit Sub Category".tr : "Add SubCategory".tr,
          controller: controller,
          widgetList: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(title: "Category *".tr, fontSize: 14),
                spaceH(height: 10),
                DropdownButtonFormField<CategoryModel>(
                  isExpanded: true,
                  dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                  onChanged: (value) {
                    controller.selectedCategory.value = value!;
                  },
                  value: controller.selectedCategory.value.id == null ? null : controller.selectedCategory.value,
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
                  icon: const Icon(Icons.keyboard_arrow_down_outlined),
                  borderRadius: BorderRadius.circular(6),
                  focusColor: Colors.transparent,
                  elevation: 0,
                  hint: TextCustom(
                    title: "Select Category".tr,
                    fontSize: 14,
                    fontFamily: FontFamily.regular,
                    color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400,
                  ),
                  style: TextStyle(
                    fontFamily: FontFamily.medium,
                    color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.textBlack,
                    fontSize: 14,
                  ),
                  decoration: Constant.DefaultInputDecoration(context),
                ),
                spaceH(height: 16),
                CustomTextFormField(hintText: "Enter Sub Category Name".tr, title: "Sub Category Name".tr, controller: controller.categoryNameController.value),
                spaceH(height: 16),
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
                    } else {
                      if (controller.selectedCategory.value.categoryName == null || controller.selectedCategory.value.categoryName!.isEmpty) {
                        return ShowToastDialog.errorToast("Please select a category.".tr);
                      } else if (controller.categoryNameController.value.text.isEmpty) {
                        return ShowToastDialog.errorToast("Enter a subcategory name.".tr);
                      } else {
                        Navigator.pop(context);
                        controller.saveSubCategory();
                      }
                    }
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
