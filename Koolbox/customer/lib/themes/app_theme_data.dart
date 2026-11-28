import 'dart:math';

import 'package:flutter/material.dart';

class AppThemeData {
  static const Color brandPrimary = Color(0xFFFF790F);
  static const Color brandSecondary = Color(0xFFFE4A10);
  static const Color limeAccent = Color(0xFFB9F22B);

  static const Color lightBackground = Color(0xFFF9F8F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSecondarySurface = Color(0xFFF4F4F5);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightText = Color(0xFF18181B);
  static const Color lightSecondaryText = Color(0xFF71717A);

  static const Color darkBackground = Color(0xFF111111);
  static const Color darkSurface = Color(0xFF1C1C22);
  static const Color darkElevatedSurface = Color(0xFF25252B);
  static const Color darkBorder = Color(0xFF3F3F46);
  static const Color darkSecondaryText = Color(0xFFA1A1AA);

  static const double spacing2 = 4;
  static const double spacing3 = 8;
  static const double spacing4 = 12;
  static const double spacing5 = 16;
  static const double spacing6 = 24;
  static const double spacing7 = 32;

  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusDialog = 20;

  static const Color warning03 = Color(0xFFFEF0C7);
  static const Color warning06 = Color(0xFFFDB022);
  static const Color warning08 = Color(0xFFDC6803);

  static const Color primaryBlack = lightText;
  static const Color primaryWhite = Color(0xffFFFFFF);
  static const Color backGround100 = darkBackground;
  static const Color textBlack = lightText;
  static const Color backGround50 = lightBackground;

  static const Color primary600 = Color(0xFF662F05);
  static const Color primary500 = Color(0xFFB2530A);
  static const Color primary400 = Color(0xFFFF790F);
  static const Color primary300 = brandPrimary;
  static const Color primary200 = Color(0xFFFFA056);
  static const Color primary100 = Color(0xFFFFC89E);
  static const Color primary50 = Color(0xFFFFF1E5);

  static const Color orange50 = primary50;
  static const Color orange100 = primary100;
  static const Color orange200 = primary200;
  static Color orange300 = brandPrimary;
  static const Color orange400 = primary500;
  static const Color orange500 = primary600;
  static const Color orange600 = darkBackground;

  static const Color accent600 = Color(0xFF590E03);
  static const Color accent500 = Color(0xFFC93C11);
  static const Color accent400 = Color(0xFFFE4A10);
  static const Color accent300 = brandSecondary;
  static const Color accent200 = Color(0xFFFF7E5D);
  static const Color accent100 = Color(0xFFFFB39E);
  static const Color accent50 = Color(0xFFFFE8E0);

  static const Color secondary600 = accent600;
  static const Color secondary500 = accent500;
  static const Color secondary400 = accent400;
  static const Color secondary300 = brandSecondary;
  static const Color secondary200 = accent200;
  static const Color secondary100 = accent100;
  static const Color secondary50 = accent50;

  static const Color info600 = Color(0xff00171A);
  static const Color info500 = Color(0xff004B55);
  static const Color info400 = Color(0xff007F90);
  static const Color info300 = Color(0xff00B2CB);
  static const Color info200 = Color(0xff4CCBDC);
  static const Color info100 = Color(0xff98E4ED);
  static const Color info50 = Color(0xffE5FCFF);

  static const Color success600 = Color(0xff04150E);
  static const Color success500 = Color(0xff115536);
  static const Color success400 = Color(0xff1E955E);
  static const Color success300 = Color(0xff2AD587);
  static const Color success200 = Color(0xff6AE2AB);
  static const Color success100 = Color(0xffAAEFCF);
  static const Color success50 = Color(0xffEAFBF3);

  static const Color danger600 = Color(0xff1A0300);
  static const Color danger500 = Color(0xff590900);
  static const Color danger400 = Color(0xff980F00);
  static const Color danger300 = Color(0xffD61600);
  static const Color danger200 = Color(0xffE45C4C);
  static const Color danger100 = Color(0xffF2A298);
  static const Color danger50 = Color(0xffFFE8E5);

  static const Color pending600 = Color(0xff1A1500);
  static const Color pending500 = Color(0xff66550B);
  static const Color pending400 = Color(0xffB29516);
  static const Color pending300 = Color(0xffFFD622);
  static const Color pending200 = Color(0xffFFE263);
  static const Color pending100 = Color(0xffFFEEA4);
  static const Color pending50 = Color(0xffFFFAE5);

  static const Color grey1000 = darkSurface;
  static const Color grey900 = lightText;
  static const Color grey800 = darkBorder;
  static const Color grey700 = lightSecondaryText;
  static const Color grey600 = lightSecondaryText;
  static const Color grey500 = darkSecondaryText;
  static const Color grey400 = lightBorder;
  static const Color grey300 = lightBorder;
  static const Color grey200 = lightSecondarySurface;
  static const Color grey100 = lightBackground;
  static const Color grey50 = lightSurface;

  static const Color surface50 = lightBackground;
  static const Color surface1000 = darkBackground;

  static const Color green50 = success50;
  static const Color green600 = success600;

  static const List<Color> dashConnectorGradient = [
    brandSecondary,
    brandPrimary
  ];

  static Color getRandomColor({required bool isDarkTheme}) {
    final colorList = isDarkTheme
        ? [primary100, accent100, success100, info100, pending100, danger100]
        : [primary600, accent600, success500, info500, pending500, danger500];
    final random = Random();
    return colorList[random.nextInt(colorList.length)];
  }

  static Color readableForeground(Color background, Color preferredForeground) {
    if (_contrastRatio(background, preferredForeground) >= 4.5) {
      return preferredForeground;
    }

    const darkForeground = lightText;
    const lightForeground = primaryWhite;
    return _contrastRatio(background, darkForeground) >=
            _contrastRatio(background, lightForeground)
        ? darkForeground
        : lightForeground;
  }

  static Color accessibleBrandAccent({required bool isDarkTheme}) {
    final background = isDarkTheme ? darkSurface : lightSurface;
    if (_contrastRatio(background, orange300) >= 4.5) {
      return orange300;
    }

    if (_contrastRatio(background, primary500) >= 4.5) {
      return primary500;
    }

    return readableForeground(background, orange300);
  }

  static double _contrastRatio(Color first, Color second) {
    final firstLuminance = first.computeLuminance();
    final secondLuminance = second.computeLuminance();
    final lighter =
        firstLuminance > secondLuminance ? firstLuminance : secondLuminance;
    final darker =
        firstLuminance > secondLuminance ? secondLuminance : firstLuminance;
    return (lighter + 0.05) / (darker + 0.05);
  }
}
