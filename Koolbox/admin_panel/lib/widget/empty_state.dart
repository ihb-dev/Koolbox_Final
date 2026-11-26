// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// A friendlier "nothing here yet" placeholder for empty tables and
/// sections.
///
/// Renders a soft tinted halo with an icon, a title, and an optional
/// helper subtitle — instead of just a single line of text floating in
/// the middle of an empty card.
///
/// Used by the Owner / Customer detail screens for their Restaurants,
/// Wallet, Subscription and Address sections, but is generic enough to
/// drop into any list-with-empty-state context.
class EmptyStateView extends StatelessWidget {
  /// The Material icon shown inside the halo.
  final IconData icon;

  /// Bold heading line.
  final String title;

  /// Optional one-or-two-line description below the title.
  final String? subtitle;

  /// Brand tone for the halo + icon. Defaults to the app's primary
  /// orange so callers don't have to think about it.
  final Color? tone;

  /// Optional CTA — when both `actionLabel` and `onAction` are provided
  /// a button is rendered below the subtitle.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Outer padding around the whole block. Defaults to a generous
  /// vertical spacing so the placeholder feels deliberate inside a
  /// roomy card.
  final EdgeInsets padding;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tone,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final Color t = tone ?? AppThemeData.primary500;

    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Two concentric rings around the icon — the outer ring is
            // very soft, the inner one slightly stronger. Reads as a
            // gentle "spotlight" without using an illustration asset.
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.withOpacity(isDark ? 0.14 : 0.08),
              ),
              child: Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.withOpacity(isDark ? 0.30 : 0.18),
                  ),
                  child: Center(
                    child: Icon(icon, size: 32, color: t),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextCustom(
              title: title,
              fontSize: 16,
              fontFamily: FontFamily.bold,
              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
              textAlign: TextAlign.center,
            ),
            if ((subtitle ?? "").isNotEmpty) ...[
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: TextCustom(
                  title: subtitle!,
                  fontSize: 13,
                  fontFamily: FontFamily.regular,
                  color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
                  textAlign: TextAlign.center,
                  maxLine: 3,
                ),
              ),
            ],
            if (onAction != null && (actionLabel?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: t,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
