import 'package:customer/dependency/shimmer.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Reusable, self-contained shimmer skeleton loaders (no external dependency).
/// Used instead of full-screen spinners so lists/screens feel alive while
/// Firestore data loads.

/// A single shimmering rounded block.
class SkeletonBox extends StatelessWidget {
  final double height;
  final double width;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<DarkThemeProvider>(context).isDarkTheme();
    final base = isDark ? AppThemeData.grey800 : AppThemeData.grey200;
    final highlight = isDark ? AppThemeData.grey700 : AppThemeData.grey100;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Container(height: height, width: width, color: base),
      ),
    );
  }
}

/// A home-screen-shaped shimmer skeleton (header + category chips + cards).
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<DarkThemeProvider>(context).isDarkTheme();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(height: 28, width: 180),
            const SizedBox(height: 16),
            const SkeletonBox(height: 40),
            const SizedBox(height: 16),
            Row(
              children: List.generate(
                3,
                (i) => const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: SkeletonBox(height: 90),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SkeletonBox(height: 22, width: 160),
            const SizedBox(height: 12),
            ...List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppThemeData.darkSurface
                        : AppThemeData.lightSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: const [
                      SkeletonBox(height: 72, width: 72, borderRadius: 12),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(height: 16, width: 140),
                            SizedBox(height: 8),
                            SkeletonBox(height: 12, width: 200),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
