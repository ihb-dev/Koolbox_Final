/// A restored session is usable only after both server documents agree.
bool canRestoreAdminSession({
  required bool hasAccount,
  required bool? isActive,
  required String? accountRoleId,
  required String? loadedRoleId,
}) {
  return hasAccount &&
      isActive == true &&
      accountRoleId != null &&
      accountRoleId.isNotEmpty &&
      accountRoleId == loadedRoleId;
}
