import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../controllers/role_controller.dart';

class RoleView extends GetView<RoleController> {
  const RoleView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<RoleController>(
      init: RoleController(),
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
                        icon: Icons.admin_panel_settings_rounded,
                        title: controller.title.value.tr,
                        trailing: Constant.checkPermission("Roles", "isCreate")
                            ? CustomButtonWidget(
                                padding: const EdgeInsets.symmetric(horizontal: 22),
                                title: "+ Add Role".tr,
                                onPress: () {
                                  controller.setDefaultData();
                                  showDialog(context: context, builder: (context) => const RoleDialog());
                                },
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: "All Roles".tr,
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
                                    : controller.currentPageRoles.isEmpty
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
                                                  columnTitle: "Id".tr, width: ResponsiveWidget.isMobile(context) ? 15 : MediaQuery.of(context).size.width * 0.07),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Role".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.40),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : MediaQuery.of(context).size.width * 0.10),
                                            ],
                                            rows: controller.currentPageRoles
                                                .map((role) => DataRow(cells: [
                                                      DataCell(TextCustom(title: "${controller.roleList.indexWhere((element) => element == role) + 1}")),
                                                      DataCell(TextCustom(title: role.roleTitle.toString())),
                                                      DataCell(
                                                        Container(
                                                          alignment: Alignment.center,
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            children: [
                                                              if (Constant.checkPermission("Roles", "isView"))
                                                                InkWell(
                                                                  onTap: () async {
                                                                    controller.loadExistingPermissions(role);
                                                                    showDialog(
                                                                      context: context,
                                                                      builder: (_) => const ViewRoleDialog(),
                                                                    );
                                                                  },
                                                                  child: TextCustom(
                                                                    title: "Permissions",
                                                                    fontSize: 16,
                                                                    color: AppThemeData.primary500,
                                                                    isUnderLine: true,
                                                                  ),
                                                                ).paddingOnly(right: 20),
                                                              if (role.isEdit == true && role.roleTitle!.toLowerCase() != "support") ...[
                                                                if (Constant.checkPermission("Roles", "isUpdate"))
                                                                  InkWell(
                                                                    onTap: () {
                                                                      controller.isEditing.value = true;
                                                                      controller.selectedRole.value = role;
                                                                      controller.roleNameController.value.text = role.roleTitle ?? "";

                                                                      showDialog(context: context, builder: (context) => const RoleDialog());
                                                                    },
                                                                    child: SvgPicture.asset("assets/icons/ic_edit.svg",
                                                                        colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn), height: 16, width: 16),
                                                                  ).paddingOnly(right: 20),
                                                                if (Constant.checkPermission("Roles", "isDelete"))
                                                                  InkWell(
                                                                    onTap: () {
                                                                      if (Constant.isDemo) {
                                                                        DialogBox.demoDialogBox();
                                                                      } else {
                                                                        controller.removeRole(role);
                                                                      }
                                                                    },
                                                                    child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16, width: 16),
                                                                  ),
                                                              ]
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
                                              displayItemCount: controller.pageRoleValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setRolePagination(controller.totalItemPerPage.value);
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
                                            displayItemCount: controller.pageRoleValue("5"),
                                            onPageChanged: (page) {
                                              controller.currentPage.value = page;
                                              controller.setRolePagination(controller.totalItemPerPage.value);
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
            ],
          ),
        );
      },
    );
  }
}

class RoleDialog extends StatelessWidget {
  const RoleDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<RoleController>(
      init: RoleController(),
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value,
          widgetList: [
            Row(
              children: [
                Expanded(child: CustomTextFormField(hintText: "Enter Role Name".tr, controller: controller.roleNameController.value, title: "Role *".tr)),
              ],
            ),
          ],
          bottomWidgetList: [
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
                    } else {
                      if (controller.roleNameController.value.text.trim().isNotEmpty) {
                        Constant.waitingLoader();
                        if (controller.isEditing.value) {
                          await controller.updateRole();
                        } else {
                          await controller.addRole();
                        }
                        Get.back();
                        controller.setDefaultData();
                        Navigator.pop(context);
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

class ViewRoleDialog extends StatelessWidget {
  const ViewRoleDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<RoleController>(
        init: RoleController(),
        builder: (controller) {
          return Dialog(
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * .6,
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
                              child: TextCustom(
                                  // "Role & Permissions ( ${controller.selectedRole.value!.roleTitle} )"
                                  title: "role_permissions_title".trParams({"role": controller.selectedRole.value!.roleTitle ?? ""}),
                                  textAlign: TextAlign.start,
                                  fontSize: 18))
                          .expand(),
                    ],
                  ),
                  spaceH(height: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: Constant.tableWidth(context),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  horizontalMargin: 20,
                                  columnSpacing: 30,
                                  dataRowMaxHeight: 65,
                                  headingRowHeight: 65,
                                  border: TableBorder.all(
                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  columns: [
                                    CommonUI.dataColumnWidget(context,
                                        columnTitle: "PAGE".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.14),
                                    CommonUI.dataColumnWidget(context,
                                        columnTitle: "Create".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                    CommonUI.dataColumnWidget(context,
                                        columnTitle: "Update".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                    CommonUI.dataColumnWidget(context,
                                        columnTitle: "Delete".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                    CommonUI.dataColumnWidget(context,
                                        columnTitle: "View".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                  ],
                                  // Inside DataTable rows:
                                  rows: controller.pages.map((page) {
                                    final perm = controller.permissionMap[page];
                                    // if (perm == null) {
                                    //   return const DataRow(cells: [
                                    //     DataCell(Text("Loading...")),
                                    //     DataCell(SizedBox()),
                                    //     DataCell(SizedBox()),
                                    //     DataCell(SizedBox()),
                                    //     DataCell(SizedBox()),
                                    //   ]);
                                    // }

                                    return DataRow(cells: [
                                      DataCell(TextCustom(title: page, fontSize: 14)),
                                      DataCell(Center(
                                        child: Checkbox(
                                          activeColor: AppThemeData.primary500,
                                          value: perm!.isCreate ?? false,
                                          onChanged: (val) {
                                            if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                              ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                              return;
                                            }
                                            controller.togglePermission(page, 'create', val!);
                                          },
                                        ),
                                      )),
                                      DataCell(Center(
                                        child: Checkbox(
                                          activeColor: AppThemeData.primary500,
                                          value: perm.isUpdate ?? false,
                                          onChanged: (val) => controller.togglePermission(page, 'update', val!),
                                        ),
                                      )),
                                      DataCell(Center(
                                        child: Checkbox(
                                            activeColor: AppThemeData.primary500,
                                            value: perm.isDelete ?? false,
                                            onChanged: (val) {
                                              if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              controller.togglePermission(page, 'delete', val!);
                                            }),
                                      )),
                                      DataCell(Center(
                                        child: Checkbox(
                                            activeColor: AppThemeData.primary500,
                                            value: perm.isView ?? false,
                                            onChanged: (val) {
                                              if (Constant.checkPermission("Roles", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              controller.togglePermission(page, 'view', val!);
                                            }),
                                      )),
                                    ]);
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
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
                      if (controller.selectedRole.value!.isEdit == true) ...[
                        spaceW(),
                        if (Constant.checkPermission("Roles", "isUpdate"))
                          CustomButtonWidget(
                            title: "Save".tr,
                            onPress: () async {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                              } else {
                                Constant.waitingLoader();
                                await controller.savePermissions();
                                Get.back();
                                Navigator.pop(context);
                              }
                            },
                          ),
                      ],
                    ],
                  ).paddingOnly(bottom: 24, right: 24),
                ],
              ),
            ),
          );
        });
  }
}
