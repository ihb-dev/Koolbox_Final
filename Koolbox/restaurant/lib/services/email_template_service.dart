import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';

class EmailTemplateService {
  /// Queues an allowlisted transactional email through trusted server code.
  /// The client-provided recipient and variables are retained for call-site
  /// compatibility only; recipients and template values are resolved server-side.
  static Future<void> sendEmail({
    required String type,
    String? toEmail,
    Map<String, String> variables = const <String, String>{},
    String? referralCode,
    String? vendorId,
    String? orderId,
  }) async {
    if (toEmail?.isNotEmpty == true || variables.isNotEmpty) {
      developer
          .log('Ignoring client-supplied email recipient and template values.');
    }
    if (type == 'wallet_topup') {
      // Wallet top-ups are not currently finalized by a trusted payment
      // operation, so do not send a client-asserted balance notification.
      developer.log(
          'Skipped wallet top-up email without verified server settlement.');
      return;
    }

    final request = <String, Object>{'type': type};
    if (referralCode != null && referralCode.trim().isNotEmpty) {
      request['referralCode'] = referralCode.trim();
    }
    if (vendorId != null && vendorId.trim().isNotEmpty) {
      request['vendorId'] = vendorId.trim();
    }
    if (orderId != null && orderId.trim().isNotEmpty) {
      request['orderId'] = orderId.trim();
    }

    try {
      await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('queueAccountEmail')
          .call<Map<String, dynamic>>(request);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      developer.log(
        'Transactional email was not queued (${error.code}).',
        stackTrace: stackTrace,
      );
    } catch (error, stackTrace) {
      developer.log('Transactional email queue request failed.',
          error: error, stackTrace: stackTrace);
    }
  }
}
