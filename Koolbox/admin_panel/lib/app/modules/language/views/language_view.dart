// ignore_for_file: deprecated_member_use
import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../utils/fire_store_utils.dart';
import '../controllers/language_controller.dart';

class LanguageView extends GetView<LanguageController> {
  const LanguageView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<LanguageController>(
      init: LanguageController(),
      builder: (controller) {
        return Obx(
          () => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
              ScreenHeaderCard(
                icon: Icons.translate_rounded,
                title: controller.title.value.tr,
                trailing: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CustomButtonWidget(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      title: "+ Add Language".tr,
                      onPress: () {
                        controller.setDefaultData();
                        showDialog(context: context, builder: (context) => const CustomDialog());
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: "All Languages".tr,
                subtitle: "${controller.languageList.length} ${'languages'.tr}",
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: MediaQuery.of(context).size.width - (ResponsiveWidget.isDesktop(context) ? 570 : 0) - paddingEdgeInsets().left - paddingEdgeInsets().right,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: controller.isLoading.value
                            ? Padding(
                                padding: paddingEdgeInsets(),
                                child: Constant.loader(),
                              )
                            : controller.languageList.isEmpty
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
                                          columnTitle: "Id".tr, width: ResponsiveWidget.isMobile(context) ? 50 : MediaQuery.of(context).size.width * 0.01),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.11),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Code".tr, width: ResponsiveWidget.isMobile(context) ? 100 : MediaQuery.of(context).size.width * 0.09),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 90 : MediaQuery.of(context).size.width * 0.08),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Default".tr, width: ResponsiveWidget.isMobile(context) ? 90 : MediaQuery.of(context).size.width * 0.08),
                                      CommonUI.dataColumnWidget(context,
                                          columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 80 : MediaQuery.of(context).size.width * 0.08),
                                    ],
                                    rows: controller.languageList
                                        .map((languageModel) => DataRow(cells: [
                                              DataCell(TextCustom(title: "${controller.languageList.indexWhere((element) => element == languageModel) + 1}")),
                                              DataCell(TextCustom(title: "${languageModel.name}")),
                                              DataCell(TextCustom(title: "${languageModel.code}")),
                                              DataCell(
                                                SizedBox(
                                                  height: 10,
                                                  child: Transform.scale(
                                                    scale: 0.8,
                                                    child: CupertinoSwitch(
                                                      activeTrackColor: AppThemeData.primary500,
                                                      value: languageModel.active!,
                                                      onChanged: (value) async {
                                                        if (Constant.isDemo) {
                                                          DialogBox.demoDialogBox();
                                                        } else {
                                                          languageModel.active = value;
                                                          await FireStoreUtils.updateLanguage(languageModel);
                                                          ShowToastDialog.successToast("Language updated.".tr);
                                                          controller.getData();
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                SizedBox(
                                                  height: 10,
                                                  child: Transform.scale(
                                                    scale: 0.8,
                                                    child: CupertinoSwitch(
                                                      activeTrackColor: AppThemeData.primary500,
                                                      value: languageModel.defaultLanguage!,
                                                      onChanged: (value) async {
                                                        if (Constant.isDemo) {
                                                          DialogBox.demoDialogBox();
                                                        } else {
                                                          final updated = await controller.setDefaultLanguage(languageModel, value);
                                                          if (updated) {
                                                            ShowToastDialog.successToast(
                                                              "Language default status updated".tr,
                                                            );
                                                          }
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Container(
                                                  alignment: Alignment.center,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          controller.isEditing.value = true;
                                                          controller.languageModel.value.id = languageModel.id!;
                                                          controller.languageController.value.text = languageModel.name!;
                                                          controller.codeController.value.text = languageModel.code!;
                                                          controller.isActive.value = languageModel.active!;

                                                          showDialog(context: context, builder: (context) => const CustomDialog());
                                                        },
                                                        child: SvgPicture.asset(
                                                          "assets/icons/ic_edit.svg",
                                                          color: AppThemeData.lynch400,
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
                                                              await controller.removeLanguage(languageModel);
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
                ]),
              )
            ]),
          ),
        );
      },
    );
  }
}

class CustomDialog extends StatelessWidget {
  const CustomDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<LanguageController>(
        init: LanguageController(),
        builder: (controller) {
          return Dialog(
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
            alignment: Alignment.topCenter,
            // title: const TextCustom(title: 'Item Categories', fontSize: 18),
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
                              child: TextCustom(title: '${controller.title}', fontSize: 18))
                          .expand(),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(child: CustomTextFormField(hintText: "Enter Language Name".tr, controller: controller.languageController.value, title: "Name *".tr)),
                            spaceW(width: 24),
                            Expanded(child: CustomTextFormField(hintText: "Enter Language Code".tr, controller: controller.codeController.value, title: "Code *".tr)),
                          ],
                        ),
                        spaceH(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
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
                                spaceH(height: 16),
                              ],
                            ),
                          ],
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
                                } else {
                                  if (controller.languageController.value.text != "" && controller.codeController.value.text != "") {
                                    Get.back();
                                    controller.isEditing.value ? await controller.updateLanguage() : await controller.addLanguage();
                                  } else {
                                    ShowToastDialog.errorToast("All fields are required.".tr);
                                  }
                                }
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
        });
  }
}
