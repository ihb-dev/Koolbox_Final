// ignore_for_file: deprecated_member_use

import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Styles {
  static ThemeData themeData(bool isDarkTheme, BuildContext context) {
    final brightness = isDarkTheme ? Brightness.dark : Brightness.light;
    final background = isDarkTheme
        ? AppThemeData.darkBackground
        : AppThemeData.lightBackground;
    final surface =
        isDarkTheme ? AppThemeData.darkSurface : AppThemeData.lightSurface;
    final onSurface = isDarkTheme
        ? AppThemeData.lightSecondarySurface
        : AppThemeData.lightText;
    final border =
        isDarkTheme ? AppThemeData.darkBorder : AppThemeData.lightBorder;
    final secondaryText = isDarkTheme
        ? AppThemeData.darkSecondaryText
        : AppThemeData.lightSecondaryText;
    final linkColor =
        AppThemeData.accessibleBrandAccent(isDarkTheme: isDarkTheme);
    final brandForeground = AppThemeData.readableForeground(
      AppThemeData.orange300,
      AppThemeData.lightText,
    );
    final errorColor =
        isDarkTheme ? AppThemeData.danger100 : AppThemeData.danger400;
    final errorForeground =
        isDarkTheme ? AppThemeData.lightText : AppThemeData.primaryWhite;
    final colorScheme = isDarkTheme
        ? ColorScheme.dark(
            primary: AppThemeData.orange300,
            onPrimary: brandForeground,
            secondary: AppThemeData.brandSecondary,
            onSecondary: AppThemeData.readableForeground(
              AppThemeData.brandSecondary,
              AppThemeData.lightText,
            ),
            surface: surface,
            onSurface: onSurface,
            error: errorColor,
            onError: errorForeground,
          )
        : ColorScheme.light(
            primary: AppThemeData.orange300,
            onPrimary: brandForeground,
            secondary: AppThemeData.brandSecondary,
            onSecondary: AppThemeData.readableForeground(
              AppThemeData.brandSecondary,
              AppThemeData.lightText,
            ),
            surface: surface,
            onSurface: onSurface,
            error: errorColor,
            onError: errorForeground,
          );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppThemeData.radiusMedium),
      borderSide: BorderSide(color: border),
    );

    return ThemeData(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: background,
        canvasColor: surface,
        cardColor: surface,
        dialogBackgroundColor: isDarkTheme
            ? AppThemeData.darkElevatedSurface
            : AppThemeData.lightSurface,
        primaryColor: AppThemeData.orange300,
        brightness: brightness,
        textTheme: const TextTheme().apply(
          fontFamily: FontFamily.regular,
          bodyColor: onSurface,
          displayColor: onSurface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: background,
          foregroundColor: onSurface,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                isDarkTheme ? Brightness.light : Brightness.dark,
            statusBarBrightness:
                isDarkTheme ? Brightness.dark : Brightness.light,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDarkTheme
              ? AppThemeData.darkElevatedSurface
              : AppThemeData.lightSurface,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppThemeData.spacing5,
              vertical: AppThemeData.spacing4),
          hintStyle: TextStyle(color: secondaryText),
          labelStyle: TextStyle(color: onSurface),
          border: inputBorder,
          enabledBorder: inputBorder,
          disabledBorder: inputBorder,
          focusedBorder: inputBorder.copyWith(
              borderSide: BorderSide(
                  color: AppThemeData.accessibleBrandAccent(
                      isDarkTheme: isDarkTheme),
                  width: 1.5)),
          errorBorder: inputBorder.copyWith(
              borderSide: BorderSide(color: colorScheme.error)),
          focusedErrorBorder: inputBorder.copyWith(
              borderSide: BorderSide(color: colorScheme.error, width: 1.5)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppThemeData.orange300,
            foregroundColor: brandForeground,
            elevation: 0,
            minimumSize: const Size(64, 48),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppThemeData.radiusMedium)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: linkColor,
            side: BorderSide(color: border),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppThemeData.radiusMedium)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: linkColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppThemeData.radiusSmall)),
          ),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppThemeData.radiusLarge),
            side: BorderSide(color: border),
          ),
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: surface,
          dialTextStyle:
              TextStyle(fontWeight: FontWeight.bold, color: onSurface),
          dialTextColor: onSurface,
          hourMinuteTextColor: onSurface,
          dayPeriodTextColor: brandForeground,
          dayPeriodColor: AppThemeData.orange300,
          dialHandColor:
              AppThemeData.accessibleBrandAccent(isDarkTheme: isDarkTheme),
          hourMinuteColor: AppThemeData.orange300.withOpacity(0.2),
          dialBackgroundColor: isDarkTheme
              ? AppThemeData.darkElevatedSurface
              : AppThemeData.lightSecondarySurface,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: AppThemeData.orange300,
            foregroundColor: brandForeground),
        dialogTheme: DialogThemeData(
          backgroundColor: isDarkTheme
              ? AppThemeData.darkElevatedSurface
              : AppThemeData.lightSurface,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppThemeData.radiusDialog)),
          barrierColor: Colors.black.withOpacity(isDarkTheme ? 0.6 : 0.4),
          elevation: 10,
        ),
        popupMenuTheme: PopupMenuThemeData(
            color: isDarkTheme
                ? AppThemeData.darkElevatedSurface
                : AppThemeData.lightSurface),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppThemeData.darkElevatedSurface,
          contentTextStyle: const TextStyle(
              color: AppThemeData.lightSurface, fontFamily: FontFamily.regular),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppThemeData.radiusMedium)),
        ),
        progressIndicatorTheme: ProgressIndicatorThemeData(
            color:
                AppThemeData.accessibleBrandAccent(isDarkTheme: isDarkTheme)),
        dividerTheme: DividerThemeData(color: border, thickness: 1),
        iconTheme: IconThemeData(color: secondaryText));
  }
}
