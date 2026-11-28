import 'package:customer/app/modules/signup_screen/views/enter_location_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/screen_size.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

class AccountCreatedView extends StatelessWidget {
  const AccountCreatedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenSize.height(100, context),
      width: ScreenSize.width(100, context),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          spaceH(height: 240),
          SizedBox(
            height: 140,
            width: 140,
            child: Image.asset(
              "assets/images/account_successfully_created.png",
            ),
          ),
          spaceH(height: 42),
          Padding(
            padding: paddingEdgeInsets(horizontal: 39, vertical: 0),
            child: TextCustom(
              title: "Account Created Successfully".tr,
              maxLine: 2,
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 28,
              fontFamily: FontFamily.bold,
            ),
          ),
          Padding(
            padding: paddingEdgeInsets(horizontal: 50, vertical: 0),
            child: TextCustom(
              title:
                  "Congratulations! Your account has been successfully created. Start exploring now!"
                      .tr,
              maxLine: 3,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 16,
              fontFamily: FontFamily.regular,
            ),
          ),
          spaceH(height: 52),
          RoundShapeButton(
              size: Size(259, ScreenSize.height(6, context)),
              title: "Explore Now".tr,
              buttonColor: AppThemeData.orange300,
              buttonTextColor: AppThemeData.primaryWhite,
              onTap: () {
                Get.to(EnterLocationView(isRedirectDashboard: true));
              }),
        ],
      ),
    );
  }
}
