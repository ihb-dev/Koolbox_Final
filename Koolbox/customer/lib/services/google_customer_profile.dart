import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Creates the customer document once. Existing profiles, including financial
/// fields, account status and user-edited details, are never overwritten.
class GoogleCustomerProfile {
  GoogleCustomerProfile(this.firestore);

  final FirebaseFirestore firestore;

  Future<Map<String, dynamic>> ensure(User user) async {
    final ref = firestore.collection(CollectionName.customers).doc(user.uid);
    return firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (snapshot.exists) {
        final data = snapshot.data();
        if (data == null) throw StateError('Customer profile is empty.');
        return data;
      }
      final data = newGoogleCustomerProfile(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoURL: user.photoURL,
        createdAt: Timestamp.now(),
      );
      transaction.set(ref, data);
      return data;
    });
  }
}

/// Keys used by the existing Customer model are retained alongside the
/// Firebase identity fields. No Google-provided value grants an elevated role.
Map<String, dynamic> newGoogleCustomerProfile({
  required String uid,
  required String? email,
  required String? displayName,
  required String? photoURL,
  required Timestamp createdAt,
}) {
  return {
    'id': uid,
    'uid': uid,
    'email': email ?? '',
    'displayName': displayName ?? '',
    'photoURL': photoURL ?? '',
    'firstName': displayName?.trim() ?? '',
    'lastName': '',
    'profilePic': photoURL ?? '',
    'loginType': 'google',
    'userType': 'user',
    'isActive': true,
    'walletAmount': '0.0',
    'rewardPoints': '0',
    'createdAt': createdAt,
  };
}
