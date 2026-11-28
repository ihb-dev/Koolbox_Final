// ignore_for_file: depend_on_referenced_packages

import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ButtonThem {
  static Container buildButton(
    BuildContext context, {
    required String title,
    required Color txtColor,
    required Color bgColor,
    double btnHeight = 60,
    double txtSize = 14,
    double btnWidthRatio = 0.9,
    String? imageAsset,
    double borderRadius = AppThemeData.radiusLarge,
    required Function() onPress,
    String iconAssetImage = '',
  }) {
    final foregroundColor = AppThemeData.readableForeground(bgColor, txtColor);

    return Container(
      height: btnHeight,
      width: MediaQuery.of(context).size.width * btnWidthRatio,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: MaterialButton(
        color: bgColor,
        textColor: foregroundColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius)),
        onPressed: onPress,
        elevation: 0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageAsset != null)
              Padding(
                padding: const EdgeInsets.only(right: AppThemeData.spacing3),
                child: SvgPicture.asset(imageAsset),
              ),
            TextCustom(
                title: title,
                textAlign: TextAlign.center,
                fontSize: txtSize,
                color: foregroundColor),
          ],
        ),
      ),
    );
  }
}
