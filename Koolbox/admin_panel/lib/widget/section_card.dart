// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Standardised rounded content card used as the wrapper around every
/// admin section (DataTable, KPI grid, settings group, ...).
///
/// Renders an optional title + subtitle on the left and a trailing
/// widget (filter chips, rows-per-page dropdown, "Add" button, ...) on
/// the right. On narrow viewports the trailing widget drops to a new
/// row so it never overflows.
///
/// The body is whatever the caller passes in — no opinions about what
/// goes inside, just the consistent outer chrome.
class SectionCard extends StatelessWidget {
  /// Optional bold title shown at the top-left.
  final String? title;

  /// Optional subtitle / count line under the title.
  final String? subtitle;

  /// Optional trailing widget (CTA, filter, rows-per-page).
  final Widget? trailing;

  /// Required body content.
  final Widget child;

  /// Inner padding around the whole card. Defaults to 16 on every side.
  final EdgeInsets padding;

  /// Override breakpoint at which the trailing widget wraps below the
  /// title. Default 540 px matches the rest of the admin panel.
  final double tightBreakpoint;

  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.tightBreakpoint = 540,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final hasHeader = (title?.isNotEmpty ?? false) || (subtitle?.isNotEmpty ?? false) || trailing != null;

    return Container(
      padding: padding,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) ...[
            _SectionHeader(
              title: title,
              subtitle: subtitle,
              trailing: trailing,
              isDark: isDark,
              tightBreakpoint: tightBreakpoint,
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final bool isDark;
  final double tightBreakpoint;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.isDark,
    required this.tightBreakpoint,
  });

  @override
  Widget build(BuildContext context) {
    final hasTitleBlock = (title?.isNotEmpty ?? false) || (subtitle?.isNotEmpty ?? false);
    final titleBlock = hasTitleBlock
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title?.isNotEmpty ?? false)
                TextCustom(
                  title: title!,
                  fontSize: 16,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                ),
              if ((subtitle?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 2),
                TextCustom(
                  title: subtitle!,
                  fontSize: 12,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
              ],
            ],
          )
        : const SizedBox.shrink();

    return LayoutBuilder(builder: (context, c) {
      final tight = c.maxWidth < tightBreakpoint;
      if (tight) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasTitleBlock) titleBlock,
            if (trailing != null) ...[
              if (hasTitleBlock) const SizedBox(height: 12),
              Align(alignment: Alignment.centerLeft, child: trailing!),
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (hasTitleBlock) Expanded(child: titleBlock),
          if (!hasTitleBlock) const Spacer(),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      );
    });
  }
}

/// Single KPI tile — icon halo on the left, label + bold value on the
/// right. Use inside a `Wrap` or grid; the tile fills its constrained
/// width.
class KpiTile extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final String label;

  /// Closure-based value so the tile rebuilds reactively when the
  /// underlying Rx changes — wrap the body in `Obx` at call site if you
  /// read Rx values here.
  final String value;

  const KpiTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: tone.withOpacity(isDark ? 0.20 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: tone, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: label,
                  fontSize: 12,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch600,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                TextCustom(
                  title: value,
                  fontSize: 22,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
