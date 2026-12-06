import 'package:customer/app/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('user profile serialization never includes the password', () {
    final profile = UserModel(
      id: 'test-user',
      email: 'test@example.invalid',
      password: 'local-test-only',
    );

    expect(profile.toJson(), isNot(contains('password')));
  });
}
