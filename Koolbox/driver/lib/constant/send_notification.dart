/// Legacy client-side push requests are deliberately disabled.
///
/// Driver order, support, and wallet notifications must be emitted by trusted
/// Cloud Functions. This compatibility shim prevents old call sites from
/// downloading service-account JSON, minting OAuth tokens, or logging FCM
/// tokens while the app is migrated to server-owned events.
class SendNotification {
  @Deprecated('Push delivery is server-owned; use the matching backend event.')
  static Future<void> sendOneNotification({
    required String token,
    required String title,
    required String body,
    required bool isPayment,
    required bool isSaveNotification,
    required Map<String, dynamic> payload,
    bool isNewOrder = false,
  }) async {
    // No-op by design. Client-provided notification payloads are not trusted.
  }
}
