import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/landing_page_controller.dart';
import '../widgets/landing_image_upload_field.dart';

class LandingPageView extends GetView<LandingPageController> {
  const LandingPageView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<LandingPageController>(
      init: LandingPageController(),
      builder: (controller) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeaderCard(
                icon: Icons.web_rounded,
                title: controller.title.value.tr,
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Obx(
                  () => controller.isLoading.value
                      ? Padding(padding: paddingEdgeInsets(), child: Constant.loader())
                      : controller.loadFailed.value
                          ? Padding(
                              padding: paddingEdgeInsets(horizontal: 24, vertical: 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Could not load existing landing page settings. Retry before editing or saving.",
                                    fontSize: 15,
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: controller.loadData,
                                    child: Text("Retry".tr),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: paddingEdgeInsets(horizontal: 24, vertical: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _sectionTitle("Brand".tr),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Brand Name".tr,
                                      hintText: "Enter brand name".tr,
                                      controller: controller.brandNameController,
                                    ),
                                    CustomTextFormField(
                                      title: "Tagline".tr,
                                      hintText: "Short one-liner shown beside the logo".tr,
                                      controller: controller.taglineController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      LandingImageUploadField(
                                        label: "Logo".tr,
                                        target: controller.logoUrlController,
                                        folder: "landing_page/logo",
                                        controller: controller,
                                        helperText: "Shown in header & footer. PNG/SVG works best.".tr,
                                        size: 140,
                                      ),
                                      spaceW(width: 28),
                                      LandingImageUploadField(
                                        label: "Favicon".tr,
                                        target: controller.faviconUrlController,
                                        folder: "landing_page/favicon",
                                        controller: controller,
                                        helperText: "Browser tab icon. 48×48 px PNG/ICO recommended.".tr,
                                        size: 100,
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 24),
                                  _sectionTitle("Hero section".tr),
                                  CustomTextFormField(
                                    title: "Hero Title".tr,
                                    hintText: "Big headline".tr,
                                    controller: controller.heroTitleController,
                                  ),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "Hero Subtitle".tr,
                                    hintText: "Supporting paragraph".tr,
                                    controller: controller.heroSubtitleController,
                                    maxLine: 3,
                                  ),
                                  spaceH(height: 16),
                                  LandingImageUploadField(
                                    label: "Hero Image".tr,
                                    target: controller.heroImageUrlController,
                                    folder: "landing_page/hero",
                                    controller: controller,
                                    helperText: "Large phone mockup / illustration on the right of the hero.".tr,
                                    size: 200,
                                  ),
                                  spaceH(height: 16),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Primary Button Text".tr,
                                      hintText: "e.g. Order now",
                                      controller: controller.heroPrimaryCtaTextController,
                                    ),
                                    CustomTextFormField(
                                      title: "Primary Button Link".tr,
                                      hintText: "https:// or #download".tr,
                                      controller: controller.heroPrimaryCtaLinkController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Secondary Button Text".tr,
                                      hintText: "e.g. Become a partner",
                                      controller: controller.heroSecondaryCtaTextController,
                                    ),
                                    CustomTextFormField(
                                      title: "Secondary Button Link".tr,
                                      hintText: "https:// or #contact".tr,
                                      controller: controller.heroSecondaryCtaLinkController,
                                    ),
                                  ]),
                                  spaceH(height: 24),
                                  _sectionTitle("About section".tr),
                                  CustomTextFormField(
                                    title: "About Title".tr,
                                    hintText: "e.g. Why Koolbox",
                                    controller: controller.aboutTitleController,
                                  ),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "About Text".tr,
                                    hintText: "A short paragraph about the brand".tr,
                                    controller: controller.aboutTextController,
                                    maxLine: 4,
                                  ),
                                  spaceH(height: 16),
                                  LandingImageUploadField(
                                    label: "About Image".tr,
                                    target: controller.aboutImageUrlController,
                                    folder: "landing_page/about",
                                    controller: controller,
                                    helperText: "Shown beside the About text (optional).".tr,
                                    size: 200,
                                  ),
                                  spaceH(height: 24),
                                  _featuresSection(controller, themeChange),
                                  spaceH(height: 24),
                                  _stepsSection(controller, themeChange),
                                  spaceH(height: 24),
                                  _testimonialsSection(controller, themeChange),
                                  spaceH(height: 24),
                                  _sectionTitle("App download".tr),
                                  CustomTextFormField(
                                    title: "Section Title".tr,
                                    hintText: "e.g. Get the Koolbox app".tr,
                                    controller: controller.appDownloadTitleController,
                                  ),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "Section Text".tr,
                                    hintText: "Short pitch to install the app".tr,
                                    controller: controller.appDownloadTextController,
                                    maxLine: 3,
                                  ),
                                  spaceH(height: 16),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Play Store URL".tr,
                                      hintText: "https://play.google.com/...",
                                      controller: controller.playStoreUrlController,
                                    ),
                                    CustomTextFormField(
                                      title: "App Store URL".tr,
                                      hintText: "https://apps.apple.com/...",
                                      controller: controller.appStoreUrlController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  LandingImageUploadField(
                                    label: "App Mockup Image".tr,
                                    target: controller.appMockupImageUrlController,
                                    folder: "landing_page/app_mockup",
                                    controller: controller,
                                    helperText: "Phone mockup on the Download section (optional — falls back to Hero Image).".tr,
                                    size: 200,
                                  ),
                                  spaceH(height: 24),
                                  _sectionTitle("Contact & Footer".tr),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Contact Email".tr,
                                      hintText: "Enter a verified support email",
                                      controller: controller.contactEmailController,
                                    ),
                                    CustomTextFormField(
                                      title: "Contact Phone".tr,
                                      hintText: "Enter a verified support phone",
                                      controller: controller.contactPhoneController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "Contact Address".tr,
                                    hintText: "Street, city".tr,
                                    controller: controller.contactAddressController,
                                    maxLine: 2,
                                  ),
                                  spaceH(height: 16),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Facebook URL".tr,
                                      hintText: "https://facebook.com/...",
                                      controller: controller.facebookUrlController,
                                    ),
                                    CustomTextFormField(
                                      title: "Instagram URL".tr,
                                      hintText: "https://instagram.com/...",
                                      controller: controller.instagramUrlController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  _responsiveRow(context, [
                                    CustomTextFormField(
                                      title: "Twitter / X URL".tr,
                                      hintText: "https://x.com/...",
                                      controller: controller.twitterUrlController,
                                    ),
                                    CustomTextFormField(
                                      title: "LinkedIn URL".tr,
                                      hintText: "https://linkedin.com/...",
                                      controller: controller.linkedinUrlController,
                                    ),
                                  ]),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "YouTube URL".tr,
                                    hintText: "https://youtube.com/...",
                                    controller: controller.youtubeUrlController,
                                  ),
                                  spaceH(height: 16),
                                  CustomTextFormField(
                                    title: "Footer Copyright Text".tr,
                                    hintText: "© Your Brand. All rights reserved.",
                                    controller: controller.footerTextController,
                                  ),
                                  spaceH(height: 20),
                                  Obx(
                                    () => Row(
                                      children: [
                                        Switch(
                                          value: controller.isPublished.value,
                                          activeThumbColor: AppThemeData.primary500,
                                          onChanged: (v) => controller.isPublished.value = v,
                                        ),
                                        spaceW(width: 8),
                                        TextCustom(
                                          title: controller.isPublished.value ? "Published (visible to visitors)".tr : "Unpublished (hidden from visitors)".tr,
                                          fontSize: 14,
                                          fontFamily: FontFamily.medium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  spaceH(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      CustomButtonWidget(
                                        padding: const EdgeInsets.symmetric(horizontal: 22),
                                        title: "Save".tr,
                                        onPress: () async {
                                          if (Constant.isDemo) {
                                            DialogBox.demoDialogBox();
                                          } else {
                                            controller.saveData();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppThemeData.primary500,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          spaceW(width: 10),
          TextCustom(title: title, fontSize: 16, fontFamily: FontFamily.bold),
        ],
      ),
    );
  }

  // Two fields side-by-side on desktop, stacked on tablet/mobile.
  Widget _responsiveRow(BuildContext context, List<Widget> children) {
    if (ResponsiveWidget.isDesktop(context) && children.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: children[0]),
          spaceW(width: 20),
          Expanded(child: children[1]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) spaceH(height: 16),
        ]
      ],
    );
  }

  Widget _featuresSection(LandingPageController controller, DarkThemeProvider themeChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle("Feature cards".tr),
            TextButton.icon(
              onPressed: controller.addFeature,
              icon: const Icon(Icons.add_circle_outline, color: AppThemeData.primary500),
              label: TextCustom(title: "Add feature".tr, color: AppThemeData.primary500, fontFamily: FontFamily.medium, fontSize: 14),
            ),
          ],
        ),
        Obx(() {
          if (controller.featureForms.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextCustom(
                title: "No features yet — tap 'Add feature' to create one.".tr,
                fontSize: 13,
                color: AppThemeData.lynch500,
              ),
            );
          }
          return Column(
            children: [
              for (int i = 0; i < controller.featureForms.length; i++) _featureCard(controller, i),
            ],
          );
        }),
      ],
    );
  }

  Widget _featureCard(LandingPageController controller, int index) {
    final f = controller.featureForms[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppThemeData.lynch200, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextCustom(title: "Feature #${index + 1}", fontSize: 14, fontFamily: FontFamily.bold),
                IconButton(
                  tooltip: "Remove".tr,
                  onPressed: () => controller.removeFeature(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
            spaceH(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: CustomTextFormField(
                    title: "Icon".tr,
                    hintText: "🍔",
                    controller: f.iconController,
                  ),
                ),
                spaceW(width: 16),
                Expanded(
                  child: CustomTextFormField(
                    title: "Title".tr,
                    hintText: "Short title".tr,
                    controller: f.titleController,
                  ),
                ),
              ],
            ),
            spaceH(height: 12),
            CustomTextFormField(
              title: "Description".tr,
              hintText: "One-line description".tr,
              controller: f.descriptionController,
              maxLine: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepsSection(LandingPageController controller, DarkThemeProvider themeChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle("How it works".tr),
            TextButton.icon(
              onPressed: controller.addStep,
              icon: const Icon(Icons.add_circle_outline, color: AppThemeData.primary500),
              label: TextCustom(title: "Add step".tr, color: AppThemeData.primary500, fontFamily: FontFamily.medium, fontSize: 14),
            ),
          ],
        ),
        Obx(() {
          if (controller.stepForms.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextCustom(
                title: "No steps yet — tap 'Add step' to create one.".tr,
                fontSize: 13,
                color: AppThemeData.lynch500,
              ),
            );
          }
          return Column(
            children: [
              for (int i = 0; i < controller.stepForms.length; i++) _stepCard(controller, i),
            ],
          );
        }),
      ],
    );
  }

  Widget _stepCard(LandingPageController controller, int index) {
    final s = controller.stepForms[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppThemeData.lynch200, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextCustom(title: "Step #${index + 1}", fontSize: 14, fontFamily: FontFamily.bold),
                IconButton(
                  tooltip: "Remove".tr,
                  onPressed: () => controller.removeStep(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
            spaceH(height: 8),
            CustomTextFormField(
              title: "Title".tr,
              hintText: "Short step title".tr,
              controller: s.titleController,
            ),
            spaceH(height: 12),
            CustomTextFormField(
              title: "Description".tr,
              hintText: "One-line description".tr,
              controller: s.descriptionController,
              maxLine: 2,
            ),
            spaceH(height: 12),
            LandingImageUploadField(
              label: "Step Image (optional)".tr,
              target: s.imageUrlController,
              folder: "landing_page/steps",
              controller: controller,
              size: 120,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // Testimonials
  // ---------------------------------------------------------------
  Widget _testimonialsSection(LandingPageController controller, DarkThemeProvider themeChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle("Testimonials".tr),
            TextButton.icon(
              onPressed: controller.addTestimonial,
              icon: const Icon(Icons.add_circle_outline, color: AppThemeData.primary500),
              label: TextCustom(
                title: "Add testimonial".tr,
                color: AppThemeData.primary500,
                fontFamily: FontFamily.medium,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Obx(() {
          if (controller.testimonialForms.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextCustom(
                title: "No testimonials yet — tap 'Add testimonial' to create one.".tr,
                fontSize: 13,
                color: AppThemeData.lynch500,
              ),
            );
          }
          return Column(
            children: [
              for (int i = 0; i < controller.testimonialForms.length; i++) _testimonialCard(controller, i),
            ],
          );
        }),
      ],
    );
  }

  Widget _testimonialCard(LandingPageController controller, int index) {
    final t = controller.testimonialForms[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppThemeData.lynch200, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextCustom(title: "Testimonial #${index + 1}", fontSize: 14, fontFamily: FontFamily.bold),
                IconButton(
                  tooltip: "Remove".tr,
                  onPressed: () => controller.removeTestimonial(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
            spaceH(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextFormField(
                    title: "Name".tr,
                    hintText: "Enter a real customer testimonial",
                    controller: t.nameController,
                  ),
                ),
                spaceW(width: 16),
                Expanded(
                  child: CustomTextFormField(
                    title: "Role (optional)".tr,
                    hintText: "e.g. Foodie",
                    controller: t.roleController,
                  ),
                ),
              ],
            ),
            spaceH(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 140,
                  child: CustomTextFormField(
                    title: "Initials".tr,
                    hintText: "FM",
                    controller: t.avatarInitialsController,
                  ),
                ),
                spaceW(width: 16),
                LandingImageUploadField(
                  label: "Avatar (optional)".tr,
                  target: t.avatarUrlController,
                  folder: "landing_page/testimonials",
                  controller: controller,
                  size: 80,
                  circle: true,
                ),
              ],
            ),
            spaceH(height: 12),
            CustomTextFormField(
              title: "Quote".tr,
              hintText: "What the customer said".tr,
              controller: t.quoteController,
              maxLine: 3,
            ),
            spaceH(height: 12),
            Row(
              children: [
                TextCustom(
                  title: "Rating".tr,
                  fontSize: 14,
                  fontFamily: FontFamily.medium,
                ),
                spaceW(width: 12),
                Obx(
                  () => Row(
                    children: List.generate(5, (i) {
                      final filled = i < t.rating.value;
                      return IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                        onPressed: () => t.rating.value = i + 1,
                        icon: Icon(
                          filled ? Icons.star : Icons.star_border,
                          color: filled ? Colors.amber : AppThemeData.lynch400,
                          size: 22,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
