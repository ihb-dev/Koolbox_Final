import 'package:admin_panel/app/services/admin_session_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('restores only an active account with its verified role', () {
    expect(canRestoreAdminSession(hasAccount: true, isActive: true,
        accountRoleId: 'role-a', loadedRoleId: 'role-a'), isTrue);
    expect(canRestoreAdminSession(hasAccount: false, isActive: true,
        accountRoleId: 'role-a', loadedRoleId: 'role-a'), isFalse);
    expect(canRestoreAdminSession(hasAccount: true, isActive: false,
        accountRoleId: 'role-a', loadedRoleId: 'role-a'), isFalse);
    expect(canRestoreAdminSession(hasAccount: true, isActive: true,
        accountRoleId: 'role-a', loadedRoleId: 'role-b'), isFalse);
    expect(canRestoreAdminSession(hasAccount: true, isActive: true,
        accountRoleId: '', loadedRoleId: ''), isFalse);
    expect(canRestoreAdminSession(hasAccount: true, isActive: true,
        accountRoleId: 'role-a', loadedRoleId: null), isFalse);
  });
}
