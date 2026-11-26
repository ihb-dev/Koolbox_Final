// ignore_for_file: invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:io';
import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:http/http.dart' as http;
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/modules/home/controllers/home_controller.dart';
import 'package:admin_panel/app/services/app_session_controller.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

class AdminProfileController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();

  final GlobalKey<FormState> profileFromKey = GlobalKey<FormState>();
  final GlobalKey<FormState> changePasswordFromKey = GlobalKey<FormState>();

  RxBool isLoading = false.obs;
  RxString countryCode = (Constant.countryCode ?? "").obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> imageController = TextEditingController().obs;
  Rx<TextEditingController> passwordResetController = TextEditingController().obs;
  Rx<TextEditingController> currentPasswordController = TextEditingController().obs;
  Rx<TextEditingController> newPasswordController = TextEditingController().obs;
  Rx<TextEditingController> confirmPasswordController = TextEditingController().obs;
  RxInt selectedTabIndex = 0.obs;

  HomeController homeController = Get.put(HomeController());
  RxString selectedTab = "profile".tr.obs;

  Rx<File> imagePath = File('').obs;

  RxString mimeType = 'image/png'.obs;
  Rx<Uint8List> imagePickedFileBytes = Uint8List(0).obs;

  RxBool uploading = false.obs;
  RxString title = "Change Password".tr.obs;
  RxString profileTitle = "Profile".tr.obs;

  RxBool isPasswordVisible = true.obs;
  RxBool isCurrentPasswordVisible = true.obs;
  RxBool isNewPasswordVisible = true.obs;
  RxBool isConfirmPasswordVisible = true.obs;

  @override
  void onInit() {
    getData();
    super.onInit();
  }

  void getData() {
    isLoading.value = true;
    FireStoreUtils.getAllEmployee().then((value) async {
      if (value != null) {
        log("++++++++++++++> ${value.toJson()}");
        firstNameController.value.text = value.firstName ?? "";
        lastNameController.value.text = value.lastName ?? "";
        phoneNumberController.value.text = value.phoneNumber ?? "";
        countryCode.value = (value.countryCode ?? Constant.countryCode)!;
        emailController.value.text = value.email ?? "";
        imageController.value.text = value.profilePic ?? "";
        if (value.profilePic != null && value.profilePic!.isNotEmpty) {
          try {
            final response = await http.get(Uri.parse(value.profilePic!));
            if (response.statusCode == 200) {
              imagePickedFileBytes.value = response.bodyBytes;
              imagePath.value = File('');
            }
          } catch (e) {
            ShowToastDialog.errorToast("Profile_Error".trParams({"profileError": e.toString()}));
          }
        }
      }
      isLoading.value = false;
    });
  }

  Future<void> pickPhoto() async {
    uploading.value = true;
    ImagePicker picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (img == null) {
      uploading.value = false;
      return;
    }

    final allowedExtensions = ['jpg', 'jpeg', 'png'];
    String fileExtension = img.name
        .split('.')
        .last
        .toLowerCase();

    if (!allowedExtensions.contains(fileExtension)) {
      ShowToastDialog.errorToast("Invalid file type. Please select a JPG, JPEG, or PNG image.".tr);
      uploading.value = false;
      return;
    }
    File imageFile = File(img.path);

    imageController.value.text = img.name;
    imagePath.value = imageFile;
    imagePickedFileBytes.value = await img.readAsBytes();
    mimeType.value = "${img.mimeType}";
    uploading.value = false;
  }

  bool isEmailChanged() {
    return emailController.value.text.trim().toLowerCase() != Constant.employeeModel!.email!.toLowerCase();
  }

  Future<void> setAdminData(BuildContext context) async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final String newEmail = emailController.value.text.trim();
      final String currentEmail = currentUser.email ?? "";

      // If Email is being changed, show info dialog first
      if (newEmail != currentEmail) {
        if (currentPasswordController.value.text.isEmpty) {
          ShowToastDialog.errorToast("Please enter your current password to update email.".tr);
          return;
        }

        // Show explanation dialog before proceeding
        _showEmailInfoDialog(context: context, onConfirm: () => _executeProfileUpdate(currentUser, isEmailChanging: true));
      } else {
        // No email change, just update profile
        _executeProfileUpdate(currentUser, isEmailChanging: false);
      }
    } catch (e) {
      log("Update Error: $e");
      ShowToastDialog.errorToast("An unexpected error occurred.".tr);
    }
  }

  Future<void> _executeProfileUpdate(User currentUser, {required bool isEmailChanging}) async {
    try {
      Constant.waitingLoader();

      // 1. Handle Email Verification (if requested)
      if (isEmailChanging) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: currentPasswordController.value.text,
        );

        // Re-authenticate is mandatory for sensitive changes
        await currentUser.reauthenticateWithCredential(credential);

        // Sends link to NEW email. OLD email stays active until link is clicked.
        await currentUser.verifyBeforeUpdateEmail(emailController.value.text.trim());
      }

      // 2. Upload Profile Image (if changed)
      String? downloadUrl = Constant.employeeModel!.profilePic;
      if (imagePath.value.path.isNotEmpty) {
        downloadUrl = await FireStoreUtils.uploadPic(
          PickedFile(imagePath.value.path),
          "employee_profile_image/${Constant.employeeModel!.id}",
          Constant.employeeModel!.id.toString(),
          mimeType.value,
        );
      }

      // 3. Update Firestore Model
      EmployeeModel updatedUser = Constant.employeeModel!;
      updatedUser.firstName = firstNameController.value.text.trim();
      updatedUser.lastName = lastNameController.value.text.trim();
      updatedUser.phoneNumber = phoneNumberController.value.text.trim();
      updatedUser.countryCode = countryCode.value;
      updatedUser.profilePic = downloadUrl;
      updatedUser.slug = updatedUser.fullNameString().toSlug(delimiter: '-');
      updatedUser.searchNameKeywords = Constant.generateKeywords(updatedUser.fullNameString());
      updatedUser.searchEmailKeywords = Constant.generateKeywords(updatedUser.email.toString());

      // Update Firestore
      bool isSuccess = await FireStoreUtils.updateEmployee(updatedUser);

      ShowToastDialog.closeLoader();

      if (isSuccess) {
        Constant.employeeModel = updatedUser;
        currentPasswordController.value.clear();

        // Push the fresh profile into the permanent app-session
        // controller so the global app-bar (avatar + greeting) updates
        // immediately — without re-navigating or re-fetching from
        // Firestore.
        if (Get.isRegistered<AppSessionController>()) {
          Get
              .find<AppSessionController>()
              .employee
              .value = updatedUser;
        }

        if (isEmailChanging) {
          ShowToastDialog.successToast("Email_Sent".trParams({"emailSent": emailController.value.text}));
        } else {
          ShowToastDialog.successToast("Profile updated successfully.".tr);
        }
        Get.back(); // Return to previous screen
      }
    } on FirebaseAuthException catch (e) {
      ShowToastDialog.closeLoader();
      _handleAuthError(e);
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.errorToast("Update failed. Please try again.".tr);
    }
  }

  void _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        ShowToastDialog.errorToast("Current password is incorrect.".tr);
        break;
      case 'requires-recent-login':
        ShowToastDialog.errorToast("Please logout and login again to change sensitive data.".tr);
        break;
      default:
        ShowToastDialog.errorToast(e.message ?? "Authentication failed".tr);
    }
  }

  Future<void> changePasswordDirectly() async {
    final currentPass = currentPasswordController.value.text.trim();
    final newPass = newPasswordController.value.text.trim();
    final confirmPass = confirmPasswordController.value.text.trim();

    if (currentPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      ShowToastDialog.errorToast(" Missing information. Please complete all required fields.".tr);
      return;
    }
    if (newPass.length < 6) {
      ShowToastDialog.errorToast("Enter valid password(Min. 6 Character)".tr);
      return;
    }
    if (newPass != confirmPass) {
      ShowToastDialog.errorToast("Confirmation password does not match".tr);
      return;
    }

    try {
      Constant.waitingLoader();
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        ShowToastDialog.closeLoader();
        return;
      }

      // Re-authenticate
      AuthCredential credential = EmailAuthProvider.credential(
        email: currentUser.email!,
        password: currentPass,
      );
      await currentUser.reauthenticateWithCredential(credential);

      // Update password
      await currentUser.updatePassword(newPass);

      currentPasswordController.value.clear();
      newPasswordController.value.clear();
      confirmPasswordController.value.clear();
      Get.back();
      ShowToastDialog.successToast("Password updated successfully".tr);
    } on FirebaseAuthException catch (e) {
      Get.back();
      _handleAuthError(e);
    } catch (e) {
      Get.back();
      log("Error changing password: $e");
      ShowToastDialog.errorToast("An unexpected error occurred. Please try again.".tr);
    }
  }

  void _showEmailInfoDialog({required BuildContext context, required VoidCallback onConfirm}) {
    final themeChange = Provider.of<DarkThemeProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: SizedBox(
            width: 600,
            child: Padding(
              padding: paddingEdgeInsets(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextCustom(
                    title: "Email Change Information",
                    fontSize: 16,
                    fontFamily: FontFamily.bold,
                  ),
                  const SizedBox(height: 20),
                  Icon(Icons.mark_email_read_outlined, size: 50, color: AppThemeData.primary500),
                  const SizedBox(height: 15),
                  TextCustom(
                    title: "To update your email address, a verification link will be sent to the new email you enter.".tr,
                    maxLine: 3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  TextCustom(
                    title: "Your current email will remain active until you open the verification link and confirm the new email.".tr,
                    maxLine: 3,
                    fontSize: 14,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  TextCustom(
                    title: "Important: After completing the email verification, you will be required to log in again using your new email address.".tr,
                    maxLine: 3,
                    fontSize: 14,
                    textAlign: TextAlign.center,
                  ),
                  spaceH(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomButtonWidget(
                        title: "Close".tr,
                        buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                        onPress: () {
                          Navigator.pop(context);
                        },
                      ),
                      spaceW(),
                      CustomButtonWidget(
                        title: "Continue",
                        onPress: () {
                          Get.back();
                          onConfirm();
                        },
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
