import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/contact_us_controller.dart';

class ContactUsView extends GetView<ContactUsController> {
  const ContactUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<ContactUsController>(
      init: ContactUsController(),
      builder: (controller) {
        return Padding(
          padding: paddingEdgeInsets(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScreenHeaderCard(
                icon: Icons.contact_mail_rounded,
                title: controller.title.value.tr,
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Column(
                  children: [
                    Container(
                      padding: paddingEdgeInsets(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: CustomTextFormField(title: "Email Subject *".tr, hintText: "Enter email subject".tr, controller: controller.emailSubjectController.value)),
                              const SizedBox(
                                width: 20,
                              ),
                              Expanded(child: CustomTextFormField(title: "Address *".tr, hintText: "Enter address".tr, controller: controller.addressController.value)),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: CustomTextFormField(title: "Email *".tr, hintText: "Enter email".tr, controller: controller.emailController.value),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Expanded(
                                child: CustomTextFormField(
                                    title: "Phone Number *".tr,
                                    hintText: "Enter phone number".tr,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp('[0-9,+]')),
                                    ],
                                    controller: controller.phoneNumberController.value),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: CustomTextFormField(title: "AndroidApp URL *".tr, hintText: "Enter AndroidApp URL".tr, controller: controller.androidAppURLController.value)),
                              const SizedBox(
                                width: 20,
                              ),
                              Expanded(child: CustomTextFormField(title: "IosApp URL *".tr, hintText: "Enter IosApp URL".tr, controller: controller.iosAppURLController.value)),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            children: [
                              const Spacer(),
                              CustomButtonWidget(
                                  title: "Save".tr,
                                  onPress: () async {
                                    if (Constant.isDemo) {
                                      DialogBox.demoDialogBox();
                                    } else {
                                      controller.setContactData();
                                    }
                                  }),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
