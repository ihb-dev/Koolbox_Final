// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// Standardised rounded breadcrumb header used at the top of every
/// admin list screen.
///
/// Shape (left → right):
///
///   [icon halo]   Title
///                 Dashboard / Title          [optional trailing widget]
///
/// Migrating an existing screen is just:
///
///   ScreenHeaderCard(
///     icon: Icons.category_rounded,
///     title: controller.title.value.tr,
///     trailing: addButton,   // or null
///   )
///
/// On narrow widths the trailing widget wraps below the identity block
/// so the header never overflows on mobile.
class ScreenHeaderCard extends StatelessWidget {
  final String title;
  final IconData icon;

  /// Optional CTA / actions row anchored to the right on desktop and
  /// stacked under the title on mobile.
  final Widget? trailing;

  /// Optional explicit breadcrumb label override. Defaults to `title`.
  final String? breadcrumbLabel;

  /// Optional brand tone for the icon halo. Defaults to the app primary.
  final Color? tone;

  const ScreenHeaderCard({
    super.key,
    required this.title,
    required this.icon,
    this.trailing,
    this.breadcrumbLabel,
    this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final Color t = tone ?? AppThemeData.primary500;

    final identity = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: t.withOpacity(isDark ? 0.20 : 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: t, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextCustom(
                title: title,
                fontSize: 20,
                fontFamily: FontFamily.bold,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(children: [
                InkWell(
                  onTap: () => Get.offAllNamed(Routes.DASHBOARD_SCREEN),
                  child: TextCustom(
                    title: "Dashboard".tr,
                    fontSize: 13,
                    fontFamily: FontFamily.medium,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                  ),
                ),
                const TextCustom(title: ' / ', fontSize: 13, fontFamily: FontFamily.medium, color: AppThemeData.lynch500),
                Flexible(
                  child: TextCustom(
                    title: breadcrumbLabel ?? title,
                    fontSize: 13,
                    fontFamily: FontFamily.medium,
                    color: AppThemeData.primary500,
                    maxLine: 1,
                    textOverflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: LayoutBuilder(builder: (context, c) {
        final tight = c.maxWidth < 1100;
        if (tight) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              identity,
              if (trailing != null) ...[
                const SizedBox(height: 14),
                trailing!,
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: identity),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        );
      }),
    );
  }
}
