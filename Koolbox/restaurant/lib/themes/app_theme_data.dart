import 'dart:math';

import 'package:flutter/material.dart';

class AppThemeData {
  static const Color warning03 = Color(0xFFFEF0C7);
  static const Color warning06 = Color(0xFFFDB022);
  static const Color warning08 = Color(0xFFDC6803);

  static const Color primaryBlack = Color(0xff09090B);
  static const Color primaryWhite = Color(0xffFFFFFF);
  static const Color textBlack = Color(0xff09090B);

  static const Color surface50 = Color(0xffFAFAFA);
  static const Color surface1000 = Color(0xff09090B);
  static const Color darkBackground = Color(0xff1C1C22);
  static const ratingBarColor = Color(0xffFFD622);


  static const Color primary600 = Color(0xff180202);
  static const Color primary500 = Color(0xff611A1A);
  static const Color primary400 = Color(0xffAA3232);
  static  Color primary300 = Color(0xffF24A4A);
  static const Color primary200 = Color(0xffF67E7E);
  static const Color primary100 = Color(0xffFAB2B2);
  static const Color primary50 = Color(0xffFDE7E7);

  static const Color accent600 = Color(0xff020218);
  static const Color accent500 = Color(0xff1A1A61);
  static const Color accent400 = Color(0xff3232AA);
  static const Color accent300 = Color(0xff4A4AF2);
  static const Color accent200 = Color(0xff7E7EF6);
  static const Color accent100 = Color(0xffB2B2FA);
  static const Color accent50 = Color(0xffE7E7FD);

  static const Color secondary600 = Color(0xff020218);
  static const Color secondary500 = Color(0xff1A1A61);
  static const Color secondary400 = Color(0xff3232AA);
  static const Color secondary300 = Color(0xff4A4AF2);
  static const Color secondary200 = Color(0xff7E7EF6);
  static const Color secondary100 = Color(0xffB2B2FA);
  static const Color secondary50 = Color(0xffE7E7FD);

  static const Color info600 = Color(0xff00171A);
  static const Color info500 = Color(0xff004B55);
  static const Color info400 = Color(0xff007F90);
  static const Color  info300 = Color(0xff00B2CB);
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


  static const Color orange50 = Color(0xffFFF1E5);
  static const Color orange100 = Color(0xffFFC89E);
  static const Color orange200 = Color(0xffFFA056);
  static const Color orange300 = Color(0xffFF790F);
  static const Color orange400 = Color(0xffB2530A);
  static const Color orange500 = Color(0xff662F05);
  static const Color orange600 = Color(0xff1A0B00);


  static const Color grey1000 = Color(0xff09090B);
  static const Color grey900 = Color(0xff18181B);
  static const Color grey800 = Color(0xff3F3F46);
  static const Color grey700 = Color(0xff52525B);
  static const Color grey600 = Color(0xff71717A);
  static const Color grey500 = Color(0xffA1A1AA);
  static const Color grey400 = Color(0xffD4D4D8);
  static const Color grey300 = Color(0xffE4E4E7);
  static const Color grey200 = Color(0xffF4F4F5);
  static const Color grey100 = Color(0xffFAFAFA);
  static const Color grey50 = Color(0xffFFFFFF);

  static const Color green50 = Color(0xffE6FEF1);
  static const Color green600 = Color(0xff01190B);

  static const Color contentColorBlue = Color(0xFF2196F3);
  static const Color contentColorCyan = Color(0xFF50E4FF);

  static Color getRandomColor() {
    List<Color> colorList = [
      const Color(0xffB29516),
      const Color(0xff007F90),
      const Color(0xff4A4AF2),
      const Color(0xff980F00),
      const Color(0xff3232AA),
      const Color(0xff1E955E),
      const Color(0xff6f166e),
      const Color(0xff226906),
      const Color(0xff731939),
    ];

    final random = Random();

    return colorList[random.nextInt(colorList.length)];
  }

}
