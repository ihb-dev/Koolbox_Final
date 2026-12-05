import 'package:admin_panel/app/constant/constants.dart';
import 'package:cloud_functions/cloud_functions.dart';

/// Admin notification requests are sent to a trusted Cloud Function. The
/// Admin Panel must never fetch a service-account JSON file or call FCM REST
/// with a server credential from this browser client.
class SendNotification {
  static final FirebaseFunctions _functions = FirebaseFunctions.instance;

  static Future<void> sendTopicNotification({
    required String topic,
    required String title,
    required String body,
  }) async {
    await _send({
      'topic': topic,
      'title': title,
      'body': body,
      'saveNotification': false,
    });
  }

  static Future<void> sendOneNotification({
    required String token,
    required String title,
    required String body,
    required bool isSaveNotification,
    required Map<String, dynamic> payload,
    bool isNewOrder = false,
  }) async {
    await _send(
      {
        'token': token,
        'title': title,
        'body': body,
        'payload': _stringData(payload),
        'isNewOrder': isNewOrder,
        'saveNotification': isSaveNotification,
        'notificationId': Constant.getUuid(),
      },
      retryOnUnavailable: isSaveNotification,
    );
  }

  static Map<String, String> _stringData(Map<String, dynamic> payload) {
    final result = <String, String>{};
    for (final entry in payload.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is String || value is num || value is bool) {
        result[entry.key] = value.toString();
      } else {
        throw ArgumentError('Notification data must contain only scalar values.');
      }
    }
    return result;
  }

  static Future<void> _send(
    Map<String, Object?> request, {
    bool retryOnUnavailable = false,
  }) async {
    final maxAttempts = retryOnUnavailable ? 2 : 1;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        await _functions.httpsCallable('sendAdminNotification').call(request);
        return;
      } on FirebaseFunctionsException catch (error) {
        if (retryOnUnavailable && error.code == 'unavailable' && attempt + 1 < maxAttempts) {
          // Reuse the same request ID. The callable records a failed delivery
          // and permits a bounded retry without creating another in-app row.
          await Future<void>.delayed(const Duration(seconds: 1));
          continue;
        }
        // Do not log or rethrow request payloads: they include device tokens and
        // recipient identifiers. Surface only the function error code.
        throw StateError('Notification request failed (${error.code}).');
      }
    }
  }
}
