// ignore_for_file: body_might_complete_normally_catch_error, invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class LoginScreenController extends GetxController {
  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> passwordController = TextEditingController().obs;
  Rx<TextEditingController> firstNameController = TextEditingController().obs;
  Rx<TextEditingController> lastNameController = TextEditingController().obs;
  Rx<UserModel> userModel = UserModel().obs;
  RxString loginType = "".obs;
  Rx<String> otpCode = "".obs;
  RxBool isPasswordVisible = true.obs;
  RxBool isVerifyOTPButtonEnabled = false.obs;
  RxBool isLoginButtonEnabled = false.obs;
  RxBool isVerifyButtonEnabled = false.obs;

  void checkFieldsFilled() {
    try {
      isLoginButtonEnabled.value = emailController.value.text.isNotEmpty && passwordController.value.text.isNotEmpty;
    } catch (e, stackTrace) {
      developer.log("Error in checkFieldsFilled: $e", stackTrace: stackTrace);
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    return await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> emailSignIn() async {
    ShowToastDialog.showLoader("Please Wait..".tr);

    final String email = emailController.value.text;
    final String password = passwordController.value.text;

    try {
      final userCredential = await signInWithEmailAndPassword(email, password);

      if (userCredential == null) {
        ShowToastDialog.closeLoader();
        return;
      }
      UserModel? userProfile = await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid()!);
      String fcmToken = await NotificationService.getToken();

      if (userProfile != null) {
        userProfile.fcmToken = fcmToken;
        await FireStoreUtils.updateUser(userProfile);
        if (userProfile.isActive == true) {
          ShowToastDialog.showToast("Logged in successfully!".tr);
          ShowToastDialog.closeLoader();
          await Constant.getAddress();
          Get.offAll(const DashboardScreenView());
        } else {
          ShowToastDialog.closeLoader();
          Get.offAll(const AccountDisabledScreen());
        }
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast("Incorrect email or password.".tr);
      }
    } on FirebaseAuthException catch (e) {
      developer.log("Firebase code : ${e.code}");
      ShowToastDialog.closeLoader();
      switch (e.code) {
        case 'invalid-email':
          ShowToastDialog.showToast("The email address is not valid.".tr);
          break;
        case 'invalid-credential':
          ShowToastDialog.showToast("Invalid email or password. Please try again.".tr);
          break;
        case 'user-disabled':
          ShowToastDialog.showToast("This user account has been disabled.".tr);
          break;
        case 'user-not-found':
          ShowToastDialog.showToast("No user found with this email.".tr);
          break;
        case 'wrong-password':
          ShowToastDialog.showToast("Incorrect password. Please try again.".tr);
          break;
        case 'too-many-requests':
          ShowToastDialog.showToast("Too many attempts. Please try again later.".tr);
          break;
        case 'network-request-failed':
          ShowToastDialog.showToast("Network error. Please check your connection.".tr);
          break;
        default:
          ShowToastDialog.showToast("${"Login failed:".tr} ${e.message}");
          break;
      }
    } catch (e) {
      developer.log("Login error", error: e);
      ShowToastDialog.closeLoader();
    }
  }

  final GoogleSignIn googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  Future<void> initializeGoogleSignIn() async {
    final clientId = Constant.clientIdForGoogleLogin.trim();
    final initialization = _googleSignInInitialization ??= googleSignIn.initialize(
      serverClientId: clientId.isEmpty ? null : clientId,
    );
    try {
      await initialization;
    } catch (_) {
      if (identical(_googleSignInInitialization, initialization)) {
        _googleSignInInitialization = null;
      }
      rethrow;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      await initializeGoogleSignIn();
      if (!googleSignIn.supportsAuthenticate()) {
        if (kDebugMode) {
          print('This platform does not support authenticate().');
        }
        return null;
      }

      // Obtain the auth details from the request
      GoogleSignInAccount? googleSignInAccount = await googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleSignInAccount.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e, stack) {
      developer.log("Error in signInWithGoogle", error: e, stackTrace: stack);
    }
    return null;
  }

  Future<void> loginWithGoogle() async {
    ShowToastDialog.showLoader("Please Wait..".tr);

    try {
      final value = await signInWithGoogle();

      ShowToastDialog.closeLoader();

      if (value == null) {
        ShowToastDialog.showToast("Google sign-in failed.".tr);
        return;
      }

      final fcmToken = await NotificationService.getToken();

      if (value.additionalUserInfo?.isNewUser == true) {
        UserModel userModel = UserModel(
          id: value.user?.uid,
          email: value.user?.email,
          firstName: value.user!.displayName,
          profilePic: value.user?.photoURL,
          loginType: Constant.googleLoginType,
          fcmToken: fcmToken,
        );

        Get.to(SignupScreenView(), arguments: {'userModel': userModel});
      } else {
        bool userExist = await FireStoreUtils.userExistOrNot(value.user!.uid);
        ShowToastDialog.closeLoader();

        if (userExist) {
          UserModel? userModel = await FireStoreUtils.getUserProfile(value.user!.uid);

          if (userModel != null) {
            userModel.fcmToken = fcmToken;
            await FireStoreUtils.updateUser(userModel);
            if (userModel.isActive == true) {
              Get.offAll(const DashboardScreenView());
            } else {
              Get.offAll(const AccountDisabledScreen());
            }
          } else {
            ShowToastDialog.showToast("This account is not valid for this app.".tr);
          }
        } else {
          UserModel userModel = UserModel(
            id: value.user?.uid,
            email: value.user?.email,
            firstName: value.user?.displayName,
            profilePic: value.user?.photoURL,
            loginType: Constant.googleLoginType,
            fcmToken: fcmToken,
          );

          Get.to(SignupScreenView(), arguments: {'userModel': userModel});
        }
      }
    } catch (e, stackTrace) {
      developer.log("Error in loginWithGoogle: $e", stackTrace: stackTrace);
    }
  }

  Future<Map<String, dynamic>?> signInWithApple() async {
    try {
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
      return {
        "appleCredential": appleCredential,
        "userCredential": userCredential,
      };
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        debugPrint("User cancelled Apple Sign-In");
        // You can return a specific value or null here
      } else {
        debugPrint("Apple Sign-In failed: ${e.code} - ${e.message}");
      }
    } catch (e) {
      debugPrint("Unexpected error during Apple Sign-In: $e");
    }
    return null;
  }

  String generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    try {
      final bytes = utf8.encode(input);
      final digest = sha256.convert(bytes);
      return digest.toString();
    } catch (e, stackTrace) {
      developer.log("Error in sha256ofString: $e", stackTrace: stackTrace);
      return '';
    }
  }

  Future<void> loginWithApple() async {
    ShowToastDialog.showLoader("Please Wait..".tr);

    try {
      final signIn = await signInWithApple();
      if (signIn == null) {
        ShowToastDialog.showToast("Apple Sign-In failed.".tr);
        return;
      }

      Map<String, dynamic> map = signIn;

      AuthorizationCredentialAppleID appleCredential = map['appleCredential'];
      UserCredential userCredential = map['userCredential'];

      final fcmToken = await NotificationService.getToken();

      // ------------------ New User ------------------
      if (userCredential.additionalUserInfo!.isNewUser == true) {
        UserModel userModel = UserModel(
          id: userCredential.user!.uid,
          firstName: appleCredential.givenName ?? appleCredential.familyName ?? '',
          email: appleCredential.email ?? userCredential.user!.email ?? '',
          loginType: Constant.appleLoginType,
          fcmToken: fcmToken,
        );

        Get.to(SignupScreenView(), arguments: {'userModel': userModel});
        return;
      }

      // ------------------ Existing User ------------------
      final uid = userCredential.user!.uid;
      final userExists = await FireStoreUtils.userExistOrNot(uid);

      if (!userExists) {
        final userModel = UserModel(
          id: uid,
          firstName: appleCredential.givenName ?? appleCredential.familyName ?? '',
          email: appleCredential.email ?? userCredential.user!.email ?? '',
          loginType: Constant.appleLoginType,
          fcmToken: fcmToken,
        );
        Get.to(SignupScreenView(), arguments: {'userModel': userModel});
        return;
      }

      final userModel = await FireStoreUtils.getUserProfile(uid);
      if (userModel == null) {
        ShowToastDialog.showToast("This account is not valid for this app.".tr);
        return;
      }
      // Update FCM
      userModel.fcmToken = fcmToken;
      await FireStoreUtils.updateUser(userModel);

      // Navigation based on status
      if (userModel.isActive == true) {
        Get.offAll(const DashboardScreenView());
      } else {
        Get.offAll(const AccountDisabledScreen());
      }
    } catch (e, stackTrace) {
      developer.log("Error in loginWithApple: $e", stackTrace: stackTrace);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }
}
