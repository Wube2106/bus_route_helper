import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../preferences/presentation/preferences_providers.dart';
import 'suggestion_controller.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  Future<void> _requestSuggestion(
    BuildContext context,
    WidgetRef ref,
  ) async {
    var consent = ref.read(aiConsentProvider);

    if (consent == null) {
      consent = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('AI suggestion consent'),
          content: const Text(
            'To generate an AI suggestion, the app will send your journey '
            'start and destination names, your selected suggestion preference, '
            'and details of the two compared routes (route ID, transport type, '
            'number of stops, and fare) to the suggestion service. '
            'Do you agree to this data being sent?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Decline'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Agree'),
            ),
          ],
        ),
      );

      // Closing the dialog is not an explicit decision. Do not save it.
      if (consent == null) return;

      await ref.read(aiConsentProvider.notifier).setConsent(consent);
    }

    if (!context.mounted) return;

    if (!consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'AI suggestion was not requested. You can still compare the routes.',
          ),
        ),
      );
      return;
    }

    await ref.read(suggestionControllerProvider.notifier).request();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compare Routes')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Compare Routes'),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _requestSuggestion(context, ref),
              child: const Text('Get AI suggestion'),
            ),
          ],
        ),
      ),
    );
  }
}
