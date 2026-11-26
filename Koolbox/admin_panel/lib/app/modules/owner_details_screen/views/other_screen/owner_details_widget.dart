// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/owner_details_screen/controllers/owner_detail_controller.dart';
import 'package:admin_panel/app/modules/restaurant/controllers/restaurant_controller.dart';
import 'package:admin_panel/app/modules/restaurant/views/restaurant_view.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../components/dialog_box.dart';
import '../../../../constant/constants.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/fire_store_utils.dart';

/// Owner — Restaurants section.
///
/// Slim table designed to live inside the `OwnerDetailsView`'s IndexedStack.
/// Owns no profile / wallet state of its own; reads from the shared
/// `OwnerDetailController` instance.
class OwnerDetailsWidget extends GetView<OwnerDetailController> {
  const OwnerDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<OwnerDetailController>(
      init: OwnerDetailController(),
      builder: (controller) {
        return controller.restaurantList.isEmpty
            ? EmptyStateView(
                icon: Icons.storefront_rounded,
                title: "No Restaurants Yet".tr,
                subtitle:
                    "This owner hasn't onboarded any restaurants yet. Once they create one — or you assign one to them — it'll appear here with its status, cuisine and online state."
                        .tr,
                tone: const Color(0xff7338B3),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: Constant.tableWidth(context),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: DataTable(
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
                                CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: 180),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Created At".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Cuisine".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.10,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Status".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06,
                                ),
                                CommonUI.dataColumnWidget(
                                  context,
                                  columnTitle: "Online".tr,
                                  width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.06,
                                ),
                                if (Constant.checkPermission("Restaurant", "isView") ||
                                    Constant.checkPermission("Restaurant", "isUpdate") ||
                                    Constant.checkPermission("Restaurant", "isDelete"))
                                  CommonUI.dataColumnWidget(
                                    context,
                                    columnTitle: "Action".tr,
                                    width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.08,
                                  ),
                              ],
                              rows: controller.currentPageRestaurants.map((restaurantModel) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Row(
                                        children: [
                                          NetworkImageWidget(
                                            imageUrl: restaurantModel.coverImage.toString(),
                                            height: 35,
                                            width: 35,
                                            borderRadius: 6,
                                          ),
                                          spaceW(width: 8),
                                          Flexible(
                                            child: InkWell(
                                              onTap: () async {
                                                Get.toNamed("${Routes.RESTAURANT_DETAILS}/${restaurantModel.id}");
                                              },
                                              child: TextCustom(
                                                title: restaurantModel.vendorName.toString(),
                                                fontSize: 14,
                                                fontFamily: FontFamily.regular,
                                                maxLine: 1,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    DataCell(
                                      TextCustom(
                                        title: restaurantModel.createdAt == null ? "—" : Constant.timestampToDateTime(restaurantModel.createdAt!),
                                        fontSize: 14,
                                        fontFamily: FontFamily.regular,
                                      ),
                                    ),
                                    DataCell(
                                      TextCustom(
                                        title: restaurantModel.cuisineName.toString(),
                                        fontSize: 14,
                                        fontFamily: FontFamily.regular,
                                      ),
                                    ),
                                    DataCell(
                                      Transform.scale(
                                        scale: 0.8,
                                        child: CupertinoSwitch(
                                          activeTrackColor: AppThemeData.primary500,
                                          value: restaurantModel.active ?? false,
                                          onChanged: (value) async {
                                            if (Constant.isDemo) {
                                              DialogBox.demoDialogBox();
                                            } else {
                                              if (Constant.checkPermission("Restaurant", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              restaurantModel.active = value;
                                              await FireStoreUtils.updateNewRestaurant(restaurantModel);
                                              await controller.getRestaurantsForOwner();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Transform.scale(
                                        scale: 0.8,
                                        child: CupertinoSwitch(
                                          activeTrackColor: AppThemeData.primary500,
                                          value: restaurantModel.isOnline ?? false,
                                          onChanged: (value) async {
                                            if (Constant.isDemo) {
                                              DialogBox.demoDialogBox();
                                            } else {
                                              if (Constant.checkPermission("Restaurant", "isUpdate") == false) {
                                                ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                return;
                                              }
                                              restaurantModel.isOnline = value;
                                              await FireStoreUtils.updateNewRestaurant(restaurantModel);
                                              await controller.getRestaurantsForOwner();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                    if (Constant.checkPermission("Restaurant", "isView") ||
                                        Constant.checkPermission("Restaurant", "isUpdate") ||
                                        Constant.checkPermission("Restaurant", "isDelete"))
                                      DataCell(
                                        Container(
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            children: [
                                              InkWell(
                                                onTap: () async {
                                                  Get.toNamed("${Routes.RESTAURANT_DETAILS}/${restaurantModel.id}");
                                                },
                                                child: SvgPicture.asset(
                                                  "assets/icons/ic_eye.svg",
                                                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                                                  height: 16,
                                                  width: 16,
                                                ),
                                              ),
                                              spaceW(width: 20),
                                              InkWell(
                                                onTap: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) => const AddRestaurant(),
                                                  );
                                                },
                                                child: SvgPicture.asset(
                                                  "assets/icons/ic_edit.svg",
                                                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                                                  height: 16,
                                                  width: 16,
                                                ),
                                              ),
                                              spaceW(width: 20),
                                              InkWell(
                                                onTap: () async {
                                                  if (Constant.isDemo) {
                                                    DialogBox.demoDialogBox();
                                                  } else {
                                                    final RestaurantController restaurantController = Get.put(RestaurantController());
                                                    final bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                    if (confirmDelete) {
                                                      await restaurantController.removeRestaurant(restaurantModel);
                                                      await controller.getRestaurantsForOwner();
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
                                        ),
                                      ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Pagination footer
                  Visibility(
                    visible: controller.restaurantTotalPage.value > 1,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: WebPagination(
                            currentPage: controller.restaurantCurrentPage.value,
                            totalPage: controller.restaurantTotalPage.value,
                            displayItemCount: controller.pageRestaurantValue("5"),
                            onPageChanged: (page) {
                              controller.restaurantCurrentPage.value = page;
                              controller.setRestaurantPagination(controller.restaurantTotalItemPerPage.value);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
      },
    );
  }
}
