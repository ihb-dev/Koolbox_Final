import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Wallet top-ups remain disabled until a payment provider is selected and
/// verified through a trusted server-side integration.
class AddMoneyView extends StatelessWidget {
  const AddMoneyView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text("Wallet deposits".tr)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline,
                        size: 42, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                      "Online wallet deposits are unavailable".tr,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "No payment provider is approved for Koolbox yet. No payment will be attempted. Existing DZD wallet balances and cash-on-delivery workflows are unaffected."
                          .tr,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: Get.back,
                      icon: const Icon(Icons.arrow_back),
                      label: Text("Back".tr),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
