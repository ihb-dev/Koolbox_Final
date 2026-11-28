import 'dart:developer' as developer;

import 'package:cloud_functions/cloud_functions.dart';

class EmailTemplateService {
  static Future<void> sendEmail({
    required String type,
    String? referralCode,
  }) async {
    try {
      final data = <String, Object>{'type': type};
      if (referralCode != null && referralCode.isNotEmpty) {
        data['referralCode'] = referralCode;
      }
      await FirebaseFunctions.instanceFor(region: 'us-central1')
          .httpsCallable('queueCustomerEmail')
          .call(data);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      developer.log(
        'Customer email was not queued (${error.code}).',
        stackTrace: stackTrace,
      );
    }
  }
}
