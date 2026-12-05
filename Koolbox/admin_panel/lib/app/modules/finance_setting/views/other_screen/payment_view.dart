import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Payment settings stay read-only/disabled until a business-approved provider
/// has a verified server-side integration. Do not enter payment secrets here.
class PaymentView extends StatelessWidget {
  const PaymentView({super.key});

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
              Icon(Icons.lock_outline, color: theme.colorScheme.primary, size: 36),
              const SizedBox(height: 16),
              Text(
                "Online payments are disabled".tr,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                "No payment provider has been approved for Koolbox. Payment credentials must not be entered or stored in this panel. Wallet top-ups and paid subscription activation remain unavailable until a provider is selected, credentials are stored server-side, and payment verification is implemented and tested.".tr,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Text(
                "Cash on delivery and existing wallet balances are unaffected.".tr,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
