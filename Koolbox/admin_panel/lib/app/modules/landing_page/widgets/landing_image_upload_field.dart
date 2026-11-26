import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../controllers/landing_page_controller.dart';

/// Reusable image-upload tile used everywhere the admin needs to attach an
/// image to the landing page (logo, favicon, hero image, about image,
/// testimonial avatars, per-step images, etc.).
///
///  ┌─────────────┐
///  │  preview    │   ← `size` × `size`, rounded corners
///  │             │
///  └─────────────┘
///  [ Change ]  [ 🗑 ]     ← picks a file & uploads to Firebase Storage
///
/// The URL lives in [target]. When the upload completes the controller
/// writes the new download URL into [target.text]; the preview reacts
/// because [target] is passed through a ValueListenableBuilder.
class LandingImageUploadField extends StatelessWidget {
  /// Label shown above the preview (e.g. "Logo", "Favicon").
  final String label;

  /// The text controller that stores the image URL. When empty, we show a
  /// placeholder. When non-empty, we render the image from the network.
  final TextEditingController target;

  /// Firebase Storage folder under which this image is uploaded.
  /// Keep these stable so admin replacements land in predictable prefixes.
  final String folder;

  /// Landing page controller (needed for the upload method).
  final LandingPageController controller;

  /// Size of the square preview. Defaults to 140×140 — good for logos.
  /// Use a smaller value (e.g. 64) for testimonial avatars.
  final double size;

  /// Helper text below the label.
  final String? helperText;

  /// If true, renders a circle preview instead of a rounded square.
  /// Good for testimonial avatars.
  final bool circle;

  const LandingImageUploadField({
    super.key,
    required this.label,
    required this.target,
    required this.folder,
    required this.controller,
    this.size = 140,
    this.helperText,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextCustom(title: label, fontSize: 14, fontFamily: FontFamily.medium),
        if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          TextCustom(
            title: helperText!,
            fontSize: 12,
            color: AppThemeData.lynch500,
          ),
        ],
        const SizedBox(height: 8),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: target,
          builder: (context, value, _) {
            final url = value.text.trim();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _preview(url),
                const SizedBox(height: 10),
                _actions(url.isNotEmpty),
              ],
            );
          },
        ),
      ],
    );
  }

  // ---------------- preview ----------------
  Widget _preview(String url) {
    final themeChange = Provider.of<DarkThemeProvider>(Get.context!);
    final borderRadius = BorderRadius.circular(circle ? size : 14);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
        borderRadius: borderRadius,
        border: Border.all(color: themeChange.isDarkTheme() ? AppThemeData.lynch800   : AppThemeData.lynch200, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Obx(() {
        if (controller.isUploadingFor(target)) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        if (url.isEmpty) {
          return const Center(
            child: Icon(
              Icons.image_outlined,
              color: AppThemeData.lynch400,
              size: 32,
            ),
          );
        }
        return Image.network(
          url,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: AppThemeData.lynch400,
              size: 32,
            ),
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
        );
      }),
    );
  }

  // ---------------- buttons ----------------
  Widget _actions(bool hasImage) {
    return Obx(() {
      final busy = controller.isUploadingFor(target);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton.icon(
            onPressed: busy
                ? null
                : () => controller.pickAndUploadImage(
                      target: target,
                      folder: folder,
                    ),
            icon: Icon(hasImage ? Icons.sync : Icons.upload_outlined, size: 16),
            label: Text(hasImage ? "Change".tr : "Upload".tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeData.primary500,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (hasImage)
            IconButton(
              tooltip: "Remove".tr,
              onPressed: busy ? null : () => controller.clearImage(target),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0x22D32F2F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
            ),
        ],
      );
    });
  }
}
