import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/constant/collection_name.dart';

/// A server transaction only creates the profile if it does not exist. It does
/// not overwrite existing balances, addresses, status or user-edited details.
Future<UserModel> ensureEmailCustomerProfile(
    FirebaseFirestore firestore, String uid, UserModel candidate) async {
  final ref = firestore.collection(CollectionName.customers).doc(uid);
  return firestore.runTransaction((transaction) async {
    final snapshot = await transaction.get(ref);
    if (snapshot.exists) {
      final existing = snapshot.data();
      if (existing == null) throw StateError('Customer profile is empty.');
      return UserModel.fromJson(existing);
    }
    if (candidate.id != uid || candidate.userType != 'user') {
      throw StateError('Invalid customer profile identity.');
    }
    transaction.set(ref, candidate.toJson());
    return candidate;
  });
}
