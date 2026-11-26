import 'dart:developer' as developer;
import 'dart:math';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/landing_page_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller for the "Landing Page" settings screen.
///
/// All fields live inside a single Firestore document
/// (`settings/landing_page`). On save we write the whole document back so the
/// public marketing site (static HTML under `Go4Food/landing_page/`) picks up
/// the change on its next load — no deploy required.
class LandingPageController extends GetxController {
  RxString title = "Landing Page".tr.obs;

  RxBool isLoading = false.obs;
  RxBool isSaving = false.obs;

  Rx<LandingPageModel> model = LandingPageModel().obs;

  // ---------- Brand ----------
  final brandNameController = TextEditingController();
  final taglineController = TextEditingController();
  final logoUrlController = TextEditingController();
  final faviconUrlController = TextEditingController();

  // ---------- Hero ----------
  final heroTitleController = TextEditingController();
  final heroSubtitleController = TextEditingController();
  final heroImageUrlController = TextEditingController();
  final heroPrimaryCtaTextController = TextEditingController();
  final heroPrimaryCtaLinkController = TextEditingController();
  final heroSecondaryCtaTextController = TextEditingController();
  final heroSecondaryCtaLinkController = TextEditingController();

  // ---------- About ----------
  final aboutTitleController = TextEditingController();
  final aboutTextController = TextEditingController();
  final aboutImageUrlController = TextEditingController();

  // ---------- App download ----------
  final appDownloadTitleController = TextEditingController();
  final appDownloadTextController = TextEditingController();
  final playStoreUrlController = TextEditingController();
  final appStoreUrlController = TextEditingController();
  final appMockupImageUrlController = TextEditingController();

  // ---------- Contact / footer ----------
  final contactEmailController = TextEditingController();
  final contactPhoneController = TextEditingController();
  final contactAddressController = TextEditingController();
  final facebookUrlController = TextEditingController();
  final instagramUrlController = TextEditingController();
  final twitterUrlController = TextEditingController();
  final linkedinUrlController = TextEditingController();
  final youtubeUrlController = TextEditingController();
  final footerTextController = TextEditingController();

  RxBool isPublished = true.obs;

  // Tracks which TextEditingControllers are currently uploading an image.
  // Keyed by the identityHashCode of the target controller so each field
  // can show its own spinner independently.
  final RxSet<int> _uploadingFields = <int>{}.obs;

  bool isUploadingFor(TextEditingController c) => _uploadingFields.contains(identityHashCode(c));

  // ---------- Dynamic lists ----------
  // Each entry in `featureForms` / `stepForms` is a set of TextEditingControllers
  // that we reconcile back into the model on save. We hold them as Rx so the
  // view can .obs without rebuilding text fields (which would lose focus).
  RxList<FeatureFormItem> featureForms = <FeatureFormItem>[].obs;
  RxList<StepFormItem> stepForms = <StepFormItem>[].obs;
  RxList<TestimonialFormItem> testimonialForms = <TestimonialFormItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onClose() {
    for (final c in [
      brandNameController,
      taglineController,
      logoUrlController,
      faviconUrlController,
      heroTitleController,
      heroSubtitleController,
      heroImageUrlController,
      heroPrimaryCtaTextController,
      heroPrimaryCtaLinkController,
      heroSecondaryCtaTextController,
      heroSecondaryCtaLinkController,
      aboutTitleController,
      aboutTextController,
      aboutImageUrlController,
      appDownloadTitleController,
      appDownloadTextController,
      playStoreUrlController,
      appStoreUrlController,
      appMockupImageUrlController,
      contactEmailController,
      contactPhoneController,
      contactAddressController,
      facebookUrlController,
      instagramUrlController,
      twitterUrlController,
      linkedinUrlController,
      youtubeUrlController,
      footerTextController,
    ]) {
      c.dispose();
    }
    for (final f in featureForms) {
      f.dispose();
    }
    for (final s in stepForms) {
      s.dispose();
    }
    for (final t in testimonialForms) {
      t.dispose();
    }
    super.onClose();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final data = await FireStoreUtils.getLandingPage();
      model.value = data ?? _defaultModel();
      _hydrateControllersFromModel();
    } catch (_) {
      model.value = _defaultModel();
      _hydrateControllersFromModel();
    } finally {
      isLoading.value = false;
    }
  }

  void _hydrateControllersFromModel() {
    final m = model.value;
    brandNameController.text = m.brandName ?? '';
    taglineController.text = m.tagline ?? '';
    logoUrlController.text = m.logoUrl ?? '';
    faviconUrlController.text = m.faviconUrl ?? '';

    heroTitleController.text = m.heroTitle ?? '';
    heroSubtitleController.text = m.heroSubtitle ?? '';
    heroImageUrlController.text = m.heroImageUrl ?? '';
    heroPrimaryCtaTextController.text = m.heroPrimaryCtaText ?? '';
    heroPrimaryCtaLinkController.text = m.heroPrimaryCtaLink ?? '';
    heroSecondaryCtaTextController.text = m.heroSecondaryCtaText ?? '';
    heroSecondaryCtaLinkController.text = m.heroSecondaryCtaLink ?? '';

    aboutTitleController.text = m.aboutTitle ?? '';
    aboutTextController.text = m.aboutText ?? '';
    aboutImageUrlController.text = m.aboutImageUrl ?? '';

    appDownloadTitleController.text = m.appDownloadTitle ?? '';
    appDownloadTextController.text = m.appDownloadText ?? '';
    playStoreUrlController.text = m.playStoreUrl ?? '';
    appStoreUrlController.text = m.appStoreUrl ?? '';
    appMockupImageUrlController.text = m.appMockupImageUrl ?? '';

    contactEmailController.text = m.contactEmail ?? '';
    contactPhoneController.text = m.contactPhone ?? '';
    contactAddressController.text = m.contactAddress ?? '';
    facebookUrlController.text = m.facebookUrl ?? '';
    instagramUrlController.text = m.instagramUrl ?? '';
    twitterUrlController.text = m.twitterUrl ?? '';
    linkedinUrlController.text = m.linkedinUrl ?? '';
    youtubeUrlController.text = m.youtubeUrl ?? '';
    footerTextController.text = m.footerText ?? '';

    isPublished.value = m.isPublished ?? true;

    // Dispose previous dynamic list controllers before replacing them.
    for (final f in featureForms) {
      f.dispose();
    }
    for (final s in stepForms) {
      s.dispose();
    }
    for (final t in testimonialForms) {
      t.dispose();
    }
    featureForms.value = (m.features ?? [])
        .map((f) => FeatureFormItem(
              icon: f.icon ?? '',
              title: f.title ?? '',
              description: f.description ?? '',
            ))
        .toList();
    stepForms.value = (m.howItWorks ?? [])
        .map((s) => StepFormItem(
              title: s.title ?? '',
              description: s.description ?? '',
              imageUrl: s.imageUrl ?? '',
            ))
        .toList();
    testimonialForms.value = (m.testimonials ?? [])
        .map((t) => TestimonialFormItem(
              name: t.name ?? '',
              role: t.role ?? '',
              avatarInitials: t.avatarInitials ?? '',
              avatarUrl: t.avatarUrl ?? '',
              rating: t.rating ?? 5,
              quote: t.quote ?? '',
            ))
        .toList();
  }

  void addFeature() {
    featureForms.add(FeatureFormItem());
  }

  void removeFeature(int index) {
    if (index < 0 || index >= featureForms.length) return;
    featureForms[index].dispose();
    featureForms.removeAt(index);
  }

  void addStep() {
    stepForms.add(StepFormItem());
  }

  void removeStep(int index) {
    if (index < 0 || index >= stepForms.length) return;
    stepForms[index].dispose();
    stepForms.removeAt(index);
  }

  void addTestimonial() {
    testimonialForms.add(TestimonialFormItem(rating: 5));
  }

  void removeTestimonial(int index) {
    if (index < 0 || index >= testimonialForms.length) return;
    testimonialForms[index].dispose();
    testimonialForms.removeAt(index);
  }

  Future<void> saveData() async {
    if (brandNameController.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please enter brand name.".tr);
      return;
    }
    if (heroTitleController.text.trim().isEmpty) {
      ShowToastDialog.errorToast("Please enter hero title.".tr);
      return;
    }

    isSaving.value = true;
    Constant.waitingLoader();
    try {
      final m = LandingPageModel(
        brandName: brandNameController.text.trim(),
        tagline: taglineController.text.trim(),
        logoUrl: logoUrlController.text.trim(),
        faviconUrl: faviconUrlController.text.trim(),
        heroTitle: heroTitleController.text.trim(),
        heroSubtitle: heroSubtitleController.text.trim(),
        heroImageUrl: heroImageUrlController.text.trim(),
        heroPrimaryCtaText: heroPrimaryCtaTextController.text.trim(),
        heroPrimaryCtaLink: heroPrimaryCtaLinkController.text.trim(),
        heroSecondaryCtaText: heroSecondaryCtaTextController.text.trim(),
        heroSecondaryCtaLink: heroSecondaryCtaLinkController.text.trim(),
        aboutTitle: aboutTitleController.text.trim(),
        aboutText: aboutTextController.text.trim(),
        aboutImageUrl: aboutImageUrlController.text.trim(),
        features: featureForms
            .map((f) => LandingFeatureItem(
                  icon: f.iconController.text.trim(),
                  title: f.titleController.text.trim(),
                  description: f.descriptionController.text.trim(),
                ))
            .toList(),
        howItWorks: stepForms
            .map((s) => LandingStepItem(
                  title: s.titleController.text.trim(),
                  description: s.descriptionController.text.trim(),
                  imageUrl: s.imageUrlController.text.trim(),
                ))
            .toList(),
        testimonials: testimonialForms
            .map((t) => LandingTestimonialItem(
                  name: t.nameController.text.trim(),
                  role: t.roleController.text.trim(),
                  avatarInitials: t.avatarInitialsController.text.trim(),
                  avatarUrl: t.avatarUrlController.text.trim(),
                  rating: t.rating.value,
                  quote: t.quoteController.text.trim(),
                ))
            .toList(),
        appDownloadTitle: appDownloadTitleController.text.trim(),
        appDownloadText: appDownloadTextController.text.trim(),
        playStoreUrl: playStoreUrlController.text.trim(),
        appStoreUrl: appStoreUrlController.text.trim(),
        appMockupImageUrl: appMockupImageUrlController.text.trim(),
        contactEmail: contactEmailController.text.trim(),
        contactPhone: contactPhoneController.text.trim(),
        contactAddress: contactAddressController.text.trim(),
        facebookUrl: facebookUrlController.text.trim(),
        instagramUrl: instagramUrlController.text.trim(),
        twitterUrl: twitterUrlController.text.trim(),
        linkedinUrl: linkedinUrlController.text.trim(),
        youtubeUrl: youtubeUrlController.text.trim(),
        footerText: footerTextController.text.trim(),
        isPublished: isPublished.value,
      );
      final ok = await FireStoreUtils.setLandingPage(m);
      if (ok) {
        model.value = m;
        ShowToastDialog.successToast("Landing page updated".tr);
      } else {
        ShowToastDialog.errorToast("Failed to save. Try again.".tr);
      }
    } catch (_) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      isSaving.value = false;
      if (Get.isDialogOpen ?? false) Get.back();
    }
  }

  // --------------------------------------------------------------
  // Image upload
  //
  // Usage from the view:
  //   LandingImageUploadField(controller: landingPageController,
  //                           target: landingPageController.logoUrlController,
  //                           folder: "landing_page_logo")
  //
  // Workflow:
  //   1. pickAndUploadImage opens a file picker limited to images.
  //   2. File bytes are uploaded to Firebase Storage under
  //      `{folder}/{timestamp}_{randomname}`.
  //   3. The public download URL is written back into `target.text`, which
  //      the view displays as the new preview.
  //   4. On Save, the URL goes to Firestore — so the landing page picks it
  //      up on next load.
  //
  // We deliberately do NOT write to Firestore here. Writes only happen on
  // the single "Save" button, matching the rest of the admin panel.
  // --------------------------------------------------------------
  Future<void> pickAndUploadImage({
    required TextEditingController target,
    required String folder,
  }) async {
    if (Constant.isDemo) {
      ShowToastDialog.errorToast("Uploads are disabled in demo mode.".tr);
      return;
    }

    FilePickerResult? result;
    try {
      result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true, // ensure bytes are populated on web
      );
    } catch (e, stack) {
      developer.log("FilePicker failed", error: e, stackTrace: stack);
      ShowToastDialog.errorToast("Could not open file picker: $e".tr);
      return;
    }
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.first;
    final bytes = picked.bytes;
    if (bytes == null || bytes.isEmpty) {
      ShowToastDialog.errorToast("Could not read the selected file (no bytes).".tr);
      return;
    }

    _uploadingFields.add(identityHashCode(target));
    try {
      // --- safe random filename ---
      // NOTE: `1 << 32` on Flutter Web evaluates to 1 (JS bitwise ops are
      // 32-bit and shift amounts wrap mod 32). Using 2^31-1 works on both
      // native and web so we always get a non-trivial suffix.
      final rand = Random().nextInt(0x7fffffff).toRadixString(16);
      final ext = (picked.extension ?? 'png').toLowerCase();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$rand.$ext';
      final mime = _mimeForExt(ext);

      // Auth sanity-check. Firebase Storage rules almost always require
      // request.auth != null; if the admin panel's session has expired we'd
      // otherwise see an opaque "unauthorized" error.
      if (FirebaseAuth.instance.currentUser == null) {
        developer.log(
          "Image upload blocked: no signed-in Firebase user. "
          "The admin panel needs an active FirebaseAuth session.",
        );
      }

      final ref = FirebaseStorage.instance.ref().child(folder).child(fileName);
      if (kDebugMode) {
        developer.log(
          "Uploading ${bytes.length} bytes to ${ref.fullPath} ($mime)…",
        );
      }
      final snapshot = await ref.putData(
        bytes,
        SettableMetadata(contentType: mime),
      );
      final url = await snapshot.ref.getDownloadURL();
      developer.log("Upload succeeded: $url");

      target.text = url;
      ShowToastDialog.successToast("Image uploaded".tr);
    } on FirebaseException catch (e, stack) {
      developer.log(
        "FirebaseException while uploading image",
        error: "${e.code}: ${e.message}",
        stackTrace: stack,
      );
      ShowToastDialog.errorToast(_friendlyStorageError(e));
    } catch (e, stack) {
      developer.log("Image upload failed", error: e, stackTrace: stack);
      ShowToastDialog.errorToast("Upload failed: $e".tr);
    } finally {
      _uploadingFields.remove(identityHashCode(target));
    }
  }

  /// Translate raw Firebase Storage errors into actionable toast messages.
  /// The default "Upload failed" hides the cause; this makes the issue
  /// immediately obvious (usually Storage rules or an expired session).
  String _friendlyStorageError(FirebaseException e) {
    switch (e.code) {
      case 'unauthorized':
      case 'storage/unauthorized':
        return "Upload denied by Storage rules. "
            "Allow write on `${e.plugin}` for signed-in admins.";
      case 'storage/unauthenticated':
        return "Your admin session expired. Please log in again and retry.";
      case 'storage/canceled':
        return "Upload canceled.";
      case 'storage/quota-exceeded':
        return "Firebase Storage quota exceeded for this project.";
      case 'storage/retry-limit-exceeded':
        return "Upload timed out. Check your connection and retry.";
      case 'storage/invalid-format':
      case 'storage/object-not-found':
        return "Upload failed: ${e.message ?? e.code}";
      default:
        return "Upload failed (${e.code}): ${e.message ?? 'unknown error'}";
    }
  }

  /// Removes the URL from a target controller (preview disappears, field
  /// becomes empty). The actual Storage object is left in place — the admin
  /// can always re-use it by pasting the URL back. If you need hard-delete,
  /// we can wire `FirebaseStorage.ref(url).delete()` here, but for simplicity
  /// we just detach the reference on the page.
  void clearImage(TextEditingController target) {
    target.text = '';
  }

  String _mimeForExt(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
      case 'ico':
        return 'image/x-icon';
      default:
        return 'image/*';
    }
  }

  // Sensible defaults so the admin never sees empty fields on first open.
  LandingPageModel _defaultModel() {
    return LandingPageModel(
      brandName: "Go4Food",
      tagline: "Good food, fast delivery.",
      logoUrl: "",
      heroTitle: "Delicious food delivered to your door.",
      heroSubtitle: "Discover nearby restaurants, order your favorites, and track delivery in real-time.",
      heroImageUrl: "",
      heroPrimaryCtaText: "Order now",
      heroPrimaryCtaLink: "#download",
      heroSecondaryCtaText: "Become a partner",
      heroSecondaryCtaLink: "#contact",
      aboutTitle: "Why Go4Food",
      aboutText: "Go4Food connects you with the best local restaurants. Fresh, fast and reliable — every order, every time.",
      aboutImageUrl: "",
      features: [
        LandingFeatureItem(icon: "🍔", title: "Wide selection", description: "Thousands of dishes from top local restaurants."),
        LandingFeatureItem(icon: "⚡", title: "Fast delivery", description: "Hot food on your doorstep in minutes."),
        LandingFeatureItem(icon: "📍", title: "Live tracking", description: "Follow your order on the map until it arrives."),
        LandingFeatureItem(icon: "💳", title: "Secure payments", description: "Pay online or at the door — your choice."),
      ],
      howItWorks: [
        LandingStepItem(title: "Choose Food", description: "Choose from the best eateries in your city.", imageUrl: ""),
        LandingStepItem(title: "Prepare Food", description: "Delivering deliciousness with speed, safety and care.", imageUrl: ""),
        LandingStepItem(title: "Delivered", description: "Get your food hot & fresh in minutes.", imageUrl: ""),
      ],
      testimonials: [
        LandingTestimonialItem(
          name: "Floyd Miles",
          role: "Foodie",
          avatarInitials: "FM",
          rating: 5,
          quote: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
        ),
      ],
      appDownloadTitle: "Get the Go4Food app",
      appDownloadText: "Available on Android and iOS. Faster ordering, exclusive offers.",
      playStoreUrl: "",
      appStoreUrl: "",
      appMockupImageUrl: "",
      contactEmail: "support@go4food.com",
      contactPhone: "+1 (555) 000-0000",
      contactAddress: "123 Food Street, Foodtown",
      facebookUrl: "",
      instagramUrl: "",
      twitterUrl: "",
      linkedinUrl: "",
      youtubeUrl: "",
      footerText: "© Go4Food. All rights reserved.",
      isPublished: true,
    );
  }
}

class FeatureFormItem {
  final TextEditingController iconController;
  final TextEditingController titleController;
  final TextEditingController descriptionController;

  FeatureFormItem({String icon = '', String title = '', String description = ''})
      : iconController = TextEditingController(text: icon),
        titleController = TextEditingController(text: title),
        descriptionController = TextEditingController(text: description);

  void dispose() {
    iconController.dispose();
    titleController.dispose();
    descriptionController.dispose();
  }
}

class StepFormItem {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController imageUrlController;

  StepFormItem({String title = '', String description = '', String imageUrl = ''})
      : titleController = TextEditingController(text: title),
        descriptionController = TextEditingController(text: description),
        imageUrlController = TextEditingController(text: imageUrl);

  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
  }
}

class TestimonialFormItem {
  final TextEditingController nameController;
  final TextEditingController roleController;
  final TextEditingController avatarInitialsController;
  final TextEditingController avatarUrlController;
  final TextEditingController quoteController;
  final RxInt rating;

  TestimonialFormItem({
    String name = '',
    String role = '',
    String avatarInitials = '',
    String avatarUrl = '',
    int rating = 5,
    String quote = '',
  })  : nameController = TextEditingController(text: name),
        roleController = TextEditingController(text: role),
        avatarInitialsController = TextEditingController(text: avatarInitials),
        avatarUrlController = TextEditingController(text: avatarUrl),
        quoteController = TextEditingController(text: quote),
        rating = rating.obs;

  void dispose() {
    nameController.dispose();
    roleController.dispose();
    avatarInitialsController.dispose();
    avatarUrlController.dispose();
    quoteController.dispose();
  }
}
