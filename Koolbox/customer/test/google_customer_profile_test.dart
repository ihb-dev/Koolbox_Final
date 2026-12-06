import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/services/google_customer_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new Google profile has compatible identity and safe role defaults', () {
    final created = Timestamp.fromMillisecondsSinceEpoch(1000);
    final profile = newGoogleCustomerProfile(
      uid: 'user-1',
      email: 'test@example.invalid',
      displayName: 'Test User',
      photoURL: 'https://example.invalid/photo',
      createdAt: created,
    );
    expect(profile['id'], 'user-1');
    expect(profile['uid'], 'user-1');
    expect(profile['email'], 'test@example.invalid');
    expect(profile['displayName'], 'Test User');
    expect(profile['photoURL'], 'https://example.invalid/photo');
    expect(profile['firstName'], 'Test User');
    expect(profile['profilePic'], profile['photoURL']);
    expect(profile['userType'], 'user');
    expect(profile['walletAmount'], '0.0');
    expect(profile['rewardPoints'], '0');
    expect(profile['isActive'], isTrue);
    expect(profile['createdAt'], created);
  });

  test('missing optional Google details do not become literal null strings',
      () {
    final profile = newGoogleCustomerProfile(
        uid: 'u',
        email: null,
        displayName: null,
        photoURL: null,
        createdAt: Timestamp(0, 0));
    expect(profile['email'], '');
    expect(profile['displayName'], '');
    expect(profile['photoURL'], '');
  });
}
