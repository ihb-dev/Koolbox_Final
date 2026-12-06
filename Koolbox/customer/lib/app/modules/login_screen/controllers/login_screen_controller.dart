// ignore_for_file: body_might_complete_normally_catch_error, invalid_return_type_for_catch_error, depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:customer/constant/collection_name.dart';
import 'package:customer/services/google_sign_in_error.dart';
import 'package:customer/services/google_customer_profile.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
      isLoginButtonEnabled.value = emailController.value.text.isNotEmpty &&
          passwordController.value.text.isNotEmpty;
    } catch (e, stackTrace) {
      developer.log("Error in checkFieldsFilled: $e", stackTrace: stackTrace);
    }
  }

  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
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
      final user = userCredential.user;
      if (user == null) throw StateError('Firebase did not return a user.');
      final snapshot = await FireStoreUtils.fireStore
          .collection(CollectionName.customers)
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
      if (!snapshot.exists) {
        ShowToastDialog.closeLoader();
        Get.to(() => SignupScreenView(), arguments: {
          'type': Constant.emailLoginType,
          'email': user.email ?? email.trim(),
        });
        return;
      }
      final data = snapshot.data();
      if (data == null) throw StateError('Customer profile is empty.');
      UserModel? userProfile = UserModel.fromJson(data);
      Constant.userModel = userProfile;

      if (userProfile != null) {
        try {
          final fcmToken = await NotificationService.getToken()
              .timeout(const Duration(seconds: 5));
          if (fcmToken.isNotEmpty && fcmToken != userProfile.fcmToken) {
            await snapshot.reference.update({'fcmToken': fcmToken}).timeout(
                const Duration(seconds: 5));
            userProfile.fcmToken = fcmToken;
          }
        } catch (e) {
          developer.log('Unable to update notification token', error: e);
        }
        if (userProfile.isActive == true) {
          ShowToastDialog.showToast("Logged in successfully!".tr);
          ShowToastDialog.closeLoader();
          try {
            await (Constant.getAddress() as Future<dynamic>)
                .timeout(const Duration(seconds: 5));
          } catch (e) {
            developer.log('Unable to restore selected address', error: e);
          }
          Get.offAll(() => DashboardScreenView());
        } else {
          ShowToastDialog.closeLoader();
          Get.offAll(() => AccountDisabledScreen());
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
          ShowToastDialog.showToast(
              "Invalid email or password. Please try again.".tr);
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
          ShowToastDialog.showToast(
              "Too many attempts. Please try again later.".tr);
          break;
        case 'network-request-failed':
          ShowToastDialog.showToast(
              "Network error. Please check your connection.".tr);
          break;
        default:
          ShowToastDialog.showToast("${"Login failed:".tr} ${e.message}");
          break;
      }
    } catch (e) {
      developer.log("Login error", error: e);
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(
          'Unable to check your profile. Please check your connection and try again.'
              .tr);
    }
  }

  final GoogleSignIn googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  Future<void> initializeGoogleSignIn() async {
    final clientId = Constant.clientIdForGoogleLogin.trim();
    final initialization =
        _googleSignInInitialization ??= googleSignIn.initialize(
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

  Future<UserCredential> signInWithGoogle() async {
    await initializeGoogleSignIn();
    if (!googleSignIn.supportsAuthenticate()) {
      throw UnsupportedError(
          'Google authentication is not supported on this platform.');
    }
    final account = await googleSignIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google did not return an ID token.');
    }
    return FirebaseAuth.instance
        .signInWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        )
        .timeout(const Duration(seconds: 20));
  }

  bool _googleSignInInProgress = false;

  Future<void> loginWithGoogle() async {
    if (_googleSignInInProgress) return;
    _googleSignInInProgress = true;
    ShowToastDialog.showLoader("Please Wait..".tr);
    String? errorMessage;
    var authenticated = false;

    try {
      final credential = await signInWithGoogle();
      final user = credential.user;
      if (user == null) throw StateError('Firebase did not return a user.');
      authenticated = true;

      // A server transaction prevents concurrent first logins from replacing
      // an existing profile. Firestore errors must not be treated as absence.
      final data = await GoogleCustomerProfile(FireStoreUtils.fireStore)
          .ensure(user)
          .timeout(const Duration(seconds: 20));
      final profile = UserModel.fromJson(data);
      Constant.userModel = profile;
      if (profile.isActive != true) {
        Get.offAll(() => AccountDisabledScreen());
        return;
      }
      try {
        final fcmToken = await NotificationService.getToken()
            .timeout(const Duration(seconds: 5));
        if (fcmToken.isNotEmpty && fcmToken != profile.fcmToken) {
          await FireStoreUtils.fireStore
              .collection(CollectionName.customers)
              .doc(user.uid)
              .update({'fcmToken': fcmToken}).timeout(
                  const Duration(seconds: 5));
          profile.fcmToken = fcmToken;
        }
      } catch (e) {
        developer.log('Unable to update notification token', error: e);
      }
      // New Google users may not have saved an address yet. Address loading
      // must not turn a successful authentication into a silent login failure.
      try {
        await (Constant.getAddress() as Future<dynamic>)
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        developer.log('Unable to restore selected address', error: e);
      }
      Get.offAll(() => DashboardScreenView());
    } catch (e, stack) {
      developer.log('Google sign-in failed', error: e, stackTrace: stack);
      if (e is TimeoutException && !authenticated) {
        errorMessage = 'Network error. Please check your connection.';
      } else if (e is TimeoutException ||
          (e is FirebaseException && e.plugin == 'cloud_firestore')) {
        errorMessage =
            'Unable to check your profile. Please check your connection and try again.';
      } else {
        errorMessage = googleSignInErrorMessage(e);
      }
    } finally {
      ShowToastDialog.closeLoader();
      _googleSignInInProgress = false;
      if (errorMessage != null) ShowToastDialog.showToast(errorMessage.tr);
    }
  }

  Future<Map<String, dynamic>> signInWithApple() async {
    final rawNonce = generateNonce();
    final nonce = sha256ofString(rawNonce);
    if (rawNonce.isEmpty || nonce.isEmpty) {
      throw StateError('Could not create an Apple sign-in nonce.');
    }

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
    );

    final userCredential = await FirebaseAuth.instance
        .signInWithCredential(oauthCredential)
        .timeout(const Duration(seconds: 20));
    return {
      "appleCredential": appleCredential,
      "userCredential": userCredential,
    };
  }

  String generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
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

  bool _appleSignInInProgress = false;

  Future<void> loginWithApple() async {
    if (_appleSignInInProgress) return;
    _appleSignInInProgress = true;
    ShowToastDialog.showLoader("Please Wait..".tr);
    String? errorMessage;

    try {
      final signIn = await signInWithApple();
      final appleCredential =
          signIn["appleCredential"] as AuthorizationCredentialAppleID;
      final userCredential = signIn["userCredential"] as UserCredential;
      final user = userCredential.user;
      if (user == null) throw StateError('Firebase did not return a user.');

      // The server document, not additionalUserInfo or an offline cache,
      // determines whether this account already has a customer profile.
      final snapshot = await FireStoreUtils.fireStore
          .collection(CollectionName.customers)
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));
      if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
        throw StateError('Authentication changed during Apple sign-in.');
      }

      if (!snapshot.exists) {
        final candidate = UserModel(
          id: user.uid,
          firstName: appleCredential.givenName ?? '',
          lastName: appleCredential.familyName ?? '',
          email: appleCredential.email ?? user.email ?? '',
          loginType: Constant.appleLoginType,
          profilePic: user.photoURL ?? '',
        );
        Get.to(() => SignupScreenView(),
            arguments: {'userModel': candidate});
        return;
      }

      final data = snapshot.data();
      if (data == null) throw StateError('Customer profile is empty.');
      final profile = UserModel.fromJson(data)..id = snapshot.id;
      Constant.userModel = profile;
      if (profile.isActive != true) {
        Get.offAll(() => AccountDisabledScreen());
        return;
      }

      // Token refresh is optional and must not rewrite wallet/status/profile
      // fields from a potentially stale client model.
      try {
        final fcmToken = await NotificationService.getToken()
            .timeout(const Duration(seconds: 5));
        if (fcmToken.isNotEmpty && fcmToken != profile.fcmToken) {
          await snapshot.reference.update({'fcmToken': fcmToken}).timeout(
              const Duration(seconds: 5));
          profile.fcmToken = fcmToken;
        }
      } catch (e) {
        developer.log('Unable to update notification token', error: e);
      }
      try {
        await (Constant.getAddress() as Future<dynamic>)
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        developer.log('Unable to restore selected address', error: e);
      }
      Get.offAll(() => DashboardScreenView());
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code != AuthorizationErrorCode.canceled) {
        developer.log('Apple sign-in authorization failed', error: e.code);
        errorMessage = 'Apple Sign-In failed.'.tr;
      }
    } on FirebaseAuthException catch (e, stack) {
      developer.log('Apple authentication failed',
          error: e.code, stackTrace: stack);
      errorMessage = e.code == 'network-request-failed'
          ? 'Network error. Please check your connection.'.tr
          : 'Apple Sign-In failed.'.tr;
    } on FirebaseException catch (e, stack) {
      developer.log('Unable to verify Apple customer profile',
          error: e, stackTrace: stack);
      errorMessage =
          'Unable to check your profile. Please check your connection and try again.'
              .tr;
    } on TimeoutException catch (e, stack) {
      developer.log('Apple sign-in timed out', error: e, stackTrace: stack);
      errorMessage = 'Network error. Please check your connection.'.tr;
    } catch (e, stackTrace) {
      developer.log("Error in loginWithApple",
          error: e, stackTrace: stackTrace);
      errorMessage = 'Apple Sign-In failed.'.tr;
    } finally {
      ShowToastDialog.closeLoader();
      _appleSignInInProgress = false;
      if (errorMessage != null) ShowToastDialog.showToast(errorMessage);
    }
  }
}
