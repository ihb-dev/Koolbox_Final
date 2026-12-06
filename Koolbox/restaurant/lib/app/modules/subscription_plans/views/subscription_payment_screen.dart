import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A paid subscription cannot be activated by a client-side payment callback.
/// Keep this explanation until Koolbox selects and deploys a verified backend
/// payment integration.
class SubscriptionPaymentScreen extends StatelessWidget {
  final bool isFromProfile;

  const SubscriptionPaymentScreen({super.key, required this.isFromProfile});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.lock_outline,
                size: 42, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              "Subscription payments are unavailable".tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              "Koolbox has not approved a payment provider. No payment will be attempted, and this screen cannot activate a subscription. Choose a plan after server-side payment verification is available."
                  .tr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => Get.back(),
              child: Text("Close".tr),
            ),
          ],
        ),
      ),
    );
  }
}
