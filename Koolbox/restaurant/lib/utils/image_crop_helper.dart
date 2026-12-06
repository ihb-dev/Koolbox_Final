// Centralised pick + crop helper.
//
// Used by every place that uploads a restaurant or product photo so the file
// stored in Firebase Storage is already at the correct aspect ratio for the
// customer-app slot it lands in. This avoids stretching, letterboxing, or
// crops at display time.
//
// Recommended ratios (match customer-app slot ratios):
//   • Product image / restaurant logo / driver / category — 1:1
//   • Restaurant cover (banner) — 16:9

import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restaurant/themes/app_theme_data.dart';

class ImageCropHelper {
  ImageCropHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Picks an image from [source] then forces the user through the cropper
  /// with the requested aspect ratio. Returns the cropped file path or null
  /// if the user cancelled at any step.
  static Future<String?> pickAndCrop({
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
            statusBarColor: AppThemeData.primary500,
            toolbarWidgetColor: Colors.white,
            // Dark canvas behind the photo gives better contrast against the
            // crop grid.
            backgroundColor: Colors.black,
            // Highlight the active aspect-ratio chip / scale slider in the
            // brand accent so controls are obviously interactive.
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
        ],
      );
      return cropped?.path;
    } catch (e, stack) {
      developer.log('pickAndCrop error', error: e, stackTrace: stack);
      return null;
    }
  }

  // Common preset ratios used across the restaurant app.
  static const CropAspectRatio square = CropAspectRatio(ratioX: 1, ratioY: 1);
  static const CropAspectRatio cover16x9 =
      CropAspectRatio(ratioX: 16, ratioY: 9);
}
