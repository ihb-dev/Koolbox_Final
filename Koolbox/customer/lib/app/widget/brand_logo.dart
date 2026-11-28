import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Theme-aware Koolbox brand mark for app bars and headers.
///
/// In Dark Mode the symbol renders directly against the dark surface. In
/// Light Mode it is placed on a soft brand-tinted tile so the white areas of
/// the artwork remain crisp against `#FFFFFF` / `#F9F8F4` (no white-on-white).
///
/// NOTE: A dedicated high-contrast "light-mode logo" master asset is requested
/// from the owner (see the consolidated asset request). This widget renders the
/// current symbol safely in the meantime and will be a drop-in once the master
/// asset is provided.
class KoolboxBrandLogo extends StatelessWidget {
  final double size;
  final double borderRadius;

  const KoolboxBrandLogo({super.key, this.size = 32, this.borderRadius = 10});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final double logoSize = size * 0.76;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: isDark
            ? AppThemeData.darkElevatedSurface
            : AppThemeData.primary50,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark ? AppThemeData.darkBorder : AppThemeData.lightBorder,
          width: 0.5,
        ),
      ),
      child: Image.asset(
        "assets/images/koolbox_symbol.png",
        width: logoSize,
        height: logoSize,
        fit: BoxFit.contain,
      ),
    );
  }
}
