import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// SMTP credentials stay outside the Admin Panel browser session.
class SmtpSettingsView extends StatelessWidget {
  const SmtpSettingsView({super.key});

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
              Icon(Icons.mail_lock_outlined, size: 36, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text("SMTP Settings".tr, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                "Email delivery credentials are managed by the trusted server-side mail provider. Do not enter SMTP passwords into this browser panel.".tr,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
