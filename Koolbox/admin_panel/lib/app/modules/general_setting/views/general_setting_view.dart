import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Displays the server-side FCM configuration boundary. Secrets are not
/// accepted, uploaded, or displayed by the Admin Panel browser.
class GeneralSettingView extends StatelessWidget {
  const GeneralSettingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.notifications_active_outlined, size: 36, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text("Notification Settings".tr, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                "Push notifications are delivered by trusted Cloud Functions. Do not upload service-account JSON, paste private keys, or store FCM server credentials in Firestore or this browser panel. APNs and public web-push settings must be managed in their provider consoles; the callable notification endpoint requires an active authorized administrator.".tr,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
