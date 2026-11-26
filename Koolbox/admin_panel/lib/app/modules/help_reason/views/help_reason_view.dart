import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/help_support_model.dart';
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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/help_reason_controller.dart';

class HelpReasonView extends GetView<HelpReasonController> {
  const HelpReasonView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<HelpReasonController>(
        init: HelpReasonController(),
        builder: (controller) {
          return Obx(() => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ScreenHeaderCard(
                      icon: Icons.help_outline_rounded,
                      title: controller.title.value.tr,
                      trailing: CustomButtonWidget(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        title: "+ Add Reason".tr,
                        onPress: () {
                          controller.setDefaultData();
                          showDialog(context: context, builder: (context) => const ReasonDialog());
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: "All Reasons".tr,
                      child: Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth:
                                    MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 570 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: controller.isLoading.value
                                    ? Padding(
                                        padding: paddingEdgeInsets(),
                                        child: Constant.loader(),
                                      )
                                    : controller.currentPageHelp.isEmpty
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
                                                  columnTitle: "Id".tr, width: ResponsiveWidget.isMobile(context) ? 15 : MediaQuery.of(context).size.width * 0.04),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Title".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.10),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Description".tr, width: ResponsiveWidget.isMobile(context) ? 220 : MediaQuery.of(context).size.width * 0.14),
                                              CommonUI.dataColumnWidget(context, columnTitle: "Type".tr, width: 50),
                                              CommonUI.dataColumnWidget(context, columnTitle: "Allow Image Upload".tr, width: 70),
                                              CommonUI.dataColumnWidget(context,
                                                  columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 70 : MediaQuery.of(context).size.width * 0.05),
                                            ],
                                            rows: controller.currentPageHelp.asMap().entries.map((entry) {
                                              int index = entry.key;
                                              HelpReasonModel reason = entry.value;
                                              return DataRow(cells: [
                                                DataCell(Center(child: TextCustom(title: "${index + 1}"))),
                                                DataCell(Container(
                                                  width: 240,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                  child: TextCustom(
                                                    title: reason.title.toString(),
                                                    maxLine: 2,
                                                  ),
                                                )),
                                                DataCell(
                                                  Container(
                                                      width: 350,
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                      child: TextCustom(
                                                          title: reason.description.toString(), maxLine: 2, textOverflow: TextOverflow.ellipsis, textAlign: TextAlign.start)),
                                                ),
                                                DataCell(TextCustom(
                                                  title: reason.type == "customer"
                                                      ? "Customer".tr
                                                      : reason.type == "driver"
                                                          ? "Driver".tr
                                                          : "Vendor".tr,
                                                )),
                                                DataCell(
                                                  Transform.scale(
                                                    scale: 0.8,
                                                    child: CupertinoSwitch(
                                                      activeTrackColor: AppThemeData.primary500,
                                                      value: reason.allowImageUpload ?? false,
                                                      onChanged: (value) async {
                                                        if (Constant.isDemo) {
                                                          DialogBox.demoDialogBox();
                                                        } else {
                                                          Constant.waitingLoader();
                                                          reason.allowImageUpload = value;
                                                          await FireStoreUtils.updateHelpSupport(reason);
                                                          controller.getData();
                                                          Get.back();
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  Row(
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          controller.setEditData(reason, index);
                                                          showDialog(context: context, builder: (_) => const ReasonDialog());
                                                        },
                                                        child: SvgPicture.asset(
                                                          "assets/icons/ic_edit.svg",
                                                          colorFilter: ColorFilter.mode(AppThemeData.lynch400, BlendMode.srcIn),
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
                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                            if (confirmDelete) {
                                                              controller.removeReason(index);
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
                                              ]);
                                            }).toList(),
                                          ),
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
                                              displayItemCount: controller.pageHelpValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setHelpPagination(controller.totalItemPerPage.value);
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
                                            displayItemCount: controller.pageHelpValue("5"),
                                            onPageChanged: (page) {
                                              controller.currentPage.value = page;
                                              controller.setHelpPagination(controller.totalItemPerPage.value);
                                            }),
                                      ),
                                    ],
                                  ),
                                ),
                        ],
                      ),
                    )
                  ],
                ),
              ));
        });
  }
}

class ReasonDialog extends StatelessWidget {
  const ReasonDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<HelpReasonController>(
      builder: (controller) {
        return CustomDialog(
          title: controller.title.value,
          widgetList: [
            CustomTextFormField(
              title: "Title *".tr,
              controller: controller.titleController.value,
              hintText: 'Enter Title',
            ),
            spaceH(),
            CustomTextFormField(
              title: "Description *".tr,
              controller: controller.descriptionController.value,
              hintText: 'Enter Description',
            ),
            spaceH(),
            Row(
              children: [
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "User Type".tr,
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
                            title: "Select User Type".tr,
                            fontSize: 14,
                            fontFamily: FontFamily.regular,
                            color: themeChange.isDarkTheme() ? AppThemeData.lynch300 : AppThemeData.lynch400),
                        onChanged: (String? userType) {
                          controller.selectedUserType.value = userType ?? "Customer";
                        },
                        initialValue: controller.selectedUserType.value,
                        icon: const Icon(Icons.keyboard_arrow_down_outlined),
                        items: controller.userType.map<DropdownMenuItem<String>>((String value) {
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
                spaceW(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextCustom(
                        title: "Allow Image Upload".tr,
                        fontSize: 14,
                      ),
                      Obx(
                        () => Transform.scale(
                          scale: 0.8,
                          child: CupertinoSwitch(
                            activeTrackColor: AppThemeData.primary500,
                            value: controller.isImageUpload.value,
                            onChanged: (value) {
                              controller.isImageUpload.value = value;
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Expanded(child: SizedBox())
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
                    if (controller.titleController.value.text.trim().isEmpty || controller.descriptionController.value.text.trim().isEmpty) {
                      ShowToastDialog.errorToast("All fields are required".tr);
                      return;
                    }
                    controller.isEditing.value ? controller.updateReason() : controller.addReason();

                    Navigator.pop(context);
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
