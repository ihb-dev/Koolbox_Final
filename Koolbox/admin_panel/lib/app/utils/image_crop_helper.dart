// Centralised pick + crop helper for the admin panel.
//
// Mirrors the restaurant app's helper so admin-side restaurant/product
// uploads land in Firebase Storage at the right aspect ratio for the
// customer-app slot they will be displayed in.
//
// The admin panel runs on Flutter Web; image_cropper requires a
// `WebUiSettings` with a BuildContext to render its overlay there. Each
// call site passes its own context.

import 'dart:developer' as developer;

import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class ImageCropHelper {
  ImageCropHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Pick + force-crop. Returns cropped file path / blob URL, or null on
  /// cancel/error. [context] is required for the web cropper overlay; on
  /// mobile it can be any valid widget context.
  static Future<String?> pickAndCrop({
    required BuildContext context,
    ImageSource source = ImageSource.gallery,
    required CropAspectRatio aspect,
    int imageQuality = 85,
    int compressQuality = 80,
    String dialogTitle = 'Crop Image',
  }) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: imageQuality,
      );
      if (picked == null) return null;

      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        compressQuality: compressQuality,
        aspectRatio: aspect,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: dialogTitle,
            // Match status bar to toolbar so the top reads as one solid bar
            // instead of a visible white gap behind the system clock/icons.
            toolbarColor: AppThemeData.primary500,
            statusBarColor: AppThemeData.primary600,
            toolbarWidgetColor: Colors.white,
            backgroundColor: Colors.black,
            activeControlsWidgetColor: AppThemeData.primary300,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: true,
            hideBottomControls: false,
          ),
          IOSUiSettings(
            title: dialogTitle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
          if (kIsWeb)
            WebUiSettings(
              context: context,
              presentStyle: WebPresentStyle.dialog,
            ),
        ],
      );
      return cropped?.path;
    } catch (e, stack) {
      developer.log('pickAndCrop error', error: e, stackTrace: stack);
      return null;
    }
  }

  // Common preset ratios.
  static const CropAspectRatio square = CropAspectRatio(ratioX: 1, ratioY: 1);
  static const CropAspectRatio cover16x9 = CropAspectRatio(ratioX: 16, ratioY: 9);
}
