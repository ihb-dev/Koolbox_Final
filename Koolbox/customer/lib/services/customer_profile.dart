import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/constant/collection_name.dart';

/// Outcome of an atomic create-if-missing operation.
class CustomerProfileResult {
  const CustomerProfileResult({required this.profile, required this.created});

  final UserModel profile;
  final bool created;
}

/// A server transaction creates a customer profile only when it does not exist.
/// Existing balances, addresses, status, and user-edited details are never
/// overwritten by a stale signup form.
Future<CustomerProfileResult> ensureCustomerProfile(
    FirebaseFirestore firestore, String uid, UserModel candidate) async {
  final ref = firestore.collection(CollectionName.customers).doc(uid);
  return firestore.runTransaction((transaction) async {
    final snapshot = await transaction.get(ref);
    if (snapshot.exists) {
      final existing = snapshot.data();
      if (existing == null) throw StateError('Customer profile is empty.');
      return CustomerProfileResult(
        profile: UserModel.fromJson(existing)..id = snapshot.id,
        created: false,
      );
    }
    if (candidate.id != uid || candidate.userType != 'user') {
      throw StateError('Invalid customer profile identity.');
    }
    transaction.set(ref, candidate.toJson());
    return CustomerProfileResult(profile: candidate, created: true);
  });
}
