import 'package:customer/services/google_sign_in_error.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  test('cancellation does not display a sign-in failure', () {
    expect(
      googleSignInErrorMessage(const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      )),
      isNull,
    );
  });

  test('configuration failures direct the user to support', () {
    expect(
      googleSignInErrorMessage(const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
      )),
      'Google sign-in is not configured. Please contact support.',
    );
  });

  test('network and existing-account errors remain distinguishable', () {
    expect(
      googleSignInErrorMessage(
          FirebaseAuthException(code: 'network-request-failed')),
      'Network error. Please check your connection.',
    );
    expect(
      googleSignInErrorMessage(FirebaseAuthException(
          code: 'account-exists-with-different-credential')),
      'An account already exists with a different sign-in method.',
    );
  });
}
