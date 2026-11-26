// ignore_for_file: must_be_immutable, deprecated_member_use

import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/modules/admin_profile/widget/change_password_widget.dart';
import 'package:admin_panel/app/modules/admin_profile/widget/profile_widget.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/admin_profile_controller.dart';

class AdminProfileView extends GetView<AdminProfileController> {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: AdminProfileController(),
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
                  padding: const EdgeInsets.all(20),
                  child: !ResponsiveWidget.isMobile(context)
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── Note about email update ──
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: themeChange.isDarkTheme() ? AppThemeData.red950 : AppThemeData.red100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.info_outline_rounded, color: AppThemeData.red500, size: 20),
                                    spaceW(width: 10),
                                    Expanded(
                                      child: TextCustom(
                                        title:
                                            "1. If you want to Update email, we'll send a verification link to your new email address. Your email will only be updated after you verify through that link."
                                                .tr,
                                        fontFamily: FontFamily.medium,
                                        fontSize: 13,
                                        color: AppThemeData.red500,
                                        maxLine: 3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              spaceH(height: 24),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: ProfileWidget(adminProfileController: controller)),
                                  spaceW(width: 24),
                                  Expanded(child: ChangePasswordWidget(adminProfileController: controller)),
                                ],
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: themeChange.isDarkTheme() ? AppThemeData.red950 : AppThemeData.red100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.info_outline_rounded, color: AppThemeData.red500, size: 20),
                                    spaceW(width: 10),
                                    Expanded(
                                      child: TextCustom(
                                        title:
                                            "1. If you want to Update email, we'll send a verification link to your new email address. Your email will only be updated after you verify through that link."
                                                .tr,
                                        fontFamily: FontFamily.medium,
                                        fontSize: 13,
                                        color: AppThemeData.red500,
                                        maxLine: 3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              spaceH(height: 16),
                              ProfileWidget(adminProfileController: controller),
                              spaceH(height: 24),
                              ChangePasswordWidget(adminProfileController: controller),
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
}
