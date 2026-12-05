import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// AI generation is disabled until its provider credentials are handled by a
/// trusted server integration. This browser view must never accept API keys.
class AiSettingView extends StatelessWidget {
  const AiSettingView({super.key});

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
              Icon(Icons.psychology_outlined, size: 36, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text("AI Settings".tr, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                "AI generation is currently unavailable. Provider API keys must be stored and used by a trusted server integration; they cannot be entered into or sent from this browser panel.".tr,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
