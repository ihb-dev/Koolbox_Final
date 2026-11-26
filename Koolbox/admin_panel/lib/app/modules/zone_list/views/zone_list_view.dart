import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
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

import '../../../routes/app_pages.dart';
import '../controllers/zone_list_controller.dart';

class ZoneListView extends GetView<ZoneListController> {
  const ZoneListView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: ZoneListController(),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: paddingEdgeInsets(),
                        child: Column(
                          children: [
                            ScreenHeaderCard(
                              icon: Icons.map_rounded,
                              title: controller.title.value.tr,
                              trailing: Constant.checkPermission("Zones", "isCreate")
                                  ? CustomButtonWidget(
                                      padding: const EdgeInsets.symmetric(horizontal: 22),
                                      title: "+ Add Zone".tr,
                                      onPress: () {
                                        Get.toNamed(Routes.CREATE_ZONE)!.then((value) {
                                          if (value == true) {
                                            controller.getData();
                                          }
                                        });
                                      },
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            SectionCard(
                              title: "All Zones".tr,
                              child: Column(
                                children: [
                                  controller.isLoading.value
                                      ? Padding(
                                          padding: paddingEdgeInsets(),
                                          child: Constant.loader(),
                                        )
                                      : controller.currentPageZones.isEmpty
                                          ? TextCustom(title: "No Data available".tr)
                                          : SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  minWidth: Constant.tableWidth(context),
                                                ),
                                                child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(12),
                                                    child: Obx(
                                                      () => DataTable(
                                                          horizontalMargin: 20,
                                                          columnSpacing: 30,
                                                          dataRowMaxHeight: 65,
                                                          headingRowHeight: 65,
                                                          border: TableBorder.all(
                                                            color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          headingRowColor:
                                                              WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                          columns: [
                                                            CommonUI.dataColumnWidget(context,
                                                                columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.14),
                                                            CommonUI.dataColumnWidget(context,
                                                                columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.1),
                                                            CommonUI.dataColumnWidget(context,
                                                                columnTitle: "Default".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.1),
                                                            CommonUI.dataColumnWidget(context,
                                                                columnTitle: "Created At".tr,
                                                                width: ResponsiveWidget.isMobile(context) ? 100 : Constant.tableWidth(context) * 0.05),
                                                            if (Constant.checkPermission("Zones", "isUpdate") || Constant.checkPermission("Zones", "isDelete"))
                                                              CommonUI.dataColumnWidget(context,
                                                                  columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : Constant.tableWidth(context) * 0.08),
                                                          ],
                                                          rows: controller.currentPageZones
                                                              .map((zoneList) => DataRow(cells: [
                                                                    DataCell(
                                                                      Container(
                                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                          child: TextCustom(title: "${zoneList.name}")),
                                                                    ),
                                                                    DataCell(
                                                                      Transform.scale(
                                                                        scale: 0.8,
                                                                        child: CupertinoSwitch(
                                                                            activeTrackColor: AppThemeData.primary500,
                                                                            value: zoneList.status!,
                                                                            onChanged: (value) async {
                                                                              if (Constant.isDemo) {
                                                                                DialogBox.demoDialogBox();
                                                                                return;
                                                                              }

                                                                              if (Constant.checkPermission("Zones", "isUpdate") == false) {
                                                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                                return;
                                                                              }

                                                                              if (zoneList.defaultZone == true && value == false) {
                                                                                ShowToastDialog.errorToast("Default zone cannot be disabled".tr);
                                                                                return;
                                                                              }
                                                                              zoneList.status = value;
                                                                              await FireStoreUtils.updateZone(zoneList);
                                                                              await controller.notifyDriversIfZoneDisabled(zoneList, value);
                                                                              controller.getData();
                                                                            }),
                                                                      ),
                                                                    ),
                                                                    DataCell(
                                                                      SizedBox(
                                                                        height: 10,
                                                                        child: Transform.scale(
                                                                          scale: 0.8,
                                                                          child: CupertinoSwitch(
                                                                              activeTrackColor: AppThemeData.primary500,
                                                                              value: zoneList.defaultZone!,
                                                                              onChanged: (value) async {
                                                                                if (Constant.isDemo) {
                                                                                  DialogBox.demoDialogBox();
                                                                                  return;
                                                                                }

                                                                                if (Constant.checkPermission("Zones", "isUpdate") == false) {
                                                                                  ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                                  return;
                                                                                }

                                                                                if (value == true && zoneList.status == false) {
                                                                                  ShowToastDialog.errorToast("Zone must be active to set as default".tr);
                                                                                  return;
                                                                                }

                                                                                if (zoneList.defaultZone == true && value == false) {
                                                                                  ShowToastDialog.errorToast("At least one default zone must remain enabled".tr);
                                                                                  return;
                                                                                }

                                                                                if (value == true) {
                                                                                  for (var zone in controller.zoneList) {
                                                                                    zone.defaultZone = false;
                                                                                    await FireStoreUtils.updateZone(zone);
                                                                                  }
                                                                                  zoneList.defaultZone = true;
                                                                                  await FireStoreUtils.updateZone(zoneList);
                                                                                  controller.getData();
                                                                                }
                                                                              }),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    DataCell(
                                                                      Container(
                                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                          child: TextCustom(title: Constant.timestampToDateTime(zoneList.createdAt!))),
                                                                    ),
                                                                    if (Constant.checkPermission("Zones", "isUpdate") || Constant.checkPermission("Zones", "isDelete"))
                                                                      DataCell(Row(
                                                                        children: [
                                                                          if (Constant.checkPermission("Zones", "isUpdate"))
                                                                            InkWell(
                                                                                onTap: () async {
                                                                                  final result = await Get.toNamed('${Routes.CREATE_ZONE}/${zoneList.id}');
                                                                                  if (result == true) {
                                                                                    controller.getData();
                                                                                  }
                                                                                },
                                                                                child: SvgPicture.asset(
                                                                                  "assets/icons/ic_edit.svg",
                                                                                  colorFilter: ColorFilter.mode(
                                                                                    AppThemeData.lynch400,
                                                                                    BlendMode.srcIn,
                                                                                  ),
                                                                                  height: 16,
                                                                                  width: 16,
                                                                                )),
                                                                          spaceW(width: 16),
                                                                          if (Constant.checkPermission("Zones", "isDelete"))
                                                                            InkWell(
                                                                              onTap: () async {
                                                                                if (Constant.isDemo) {
                                                                                  DialogBox.demoDialogBox();
                                                                                } else {
                                                                                  bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                                  if (confirmDelete) {
                                                                                    await controller.removeZone(zoneList);
                                                                                    controller.getData();
                                                                                  }
                                                                                }
                                                                              },
                                                                              child: SvgPicture.asset(
                                                                                "assets/icons/ic_delete.svg",
                                                                                colorFilter: ColorFilter.mode(
                                                                                  AppThemeData.red500,
                                                                                  BlendMode.srcIn,
                                                                                ),
                                                                                height: 16,
                                                                                width: 16,
                                                                              ),
                                                                            ),
                                                                        ],
                                                                      )),
                                                                  ]))
                                                              .toList()),
                                                    )),
                                              )),
                                  spaceH(),
                                  ResponsiveWidget.isMobile(context)
                                      ? Visibility(
                                          visible: controller.zoneTotalPage.value > 1,
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                WebPagination(
                                                  currentPage: controller.zoneCurrentPage.value,
                                                  totalPage: controller.zoneTotalPage.value,
                                                  displayItemCount: controller.pageZoneValue("5"),
                                                  onPageChanged: (page) {
                                                    controller.zoneCurrentPage.value = page;
                                                    controller.setZonePagination(controller.zoneTotalItemPerPage.value);
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      : Visibility(
                                          visible: controller.zoneTotalPage.value > 1,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              Align(
                                                alignment: Alignment.centerRight,
                                                child: WebPagination(
                                                    currentPage: controller.zoneCurrentPage.value,
                                                    totalPage: controller.zoneTotalPage.value,
                                                    displayItemCount: controller.pageZoneValue("5"),
                                                    onPageChanged: (page) {
                                                      controller.zoneCurrentPage.value = page;
                                                      controller.setZonePagination(controller.zoneTotalItemPerPage.value);
                                                    }),
                                              )
                                            ],
                                          ),
                                        ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ))
              ],
            ));
      },
    );
  }
}
