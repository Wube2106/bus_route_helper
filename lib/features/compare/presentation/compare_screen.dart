import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../routes/domain/models.dart';
import '../../routes/presentation/fare_presentation.dart';
import '../domain/suggestion_service.dart';
import 'compare_view_providers.dart';
import 'ai_consent_provider.dart';
import 'suggestion_controller.dart';
import 'suggestion_providers.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  Future<void> _requestSuggestion(WidgetRef ref) async {
    await ref.read(suggestionControllerProvider.notifier).request();
  }

  Future<void> _hostedOptions(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hosted AI suggestions'),
        content: const Text(
          'If you allow this request, your selected stop IDs, route IDs and '
          'preference will be sent to the Bus Route Helper backend and '
          'processed by OpenAI. Your account details are not sent. '
          'You can switch back to local suggestions at any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Use local only'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Allow and request'),
          ),
        ],
      ),
    );
    if (!context.mounted || choice == null) return;
    try {
      await ref.read(aiConsentProvider.notifier).setConsent(choice);
      if (!context.mounted) return;
      await ref
          .read(suggestionControllerProvider.notifier)
          .request(hosted: choice);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update AI consent.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(compareEntriesProvider);
    final names = ref.watch(compareJourneyNamesProvider);
    final preference = ref.watch(preferenceProvider);
    final suggestion = ref.watch(suggestionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to results',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/results'),
        ),
        title: const Text('Compare Routes'),
      ),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            const Center(child: Text('Could not load the routes.')),
        data: (list) {
          if (list.length < 2) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pick two routes on the results screen first.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go('/results'),
                      child: const Text('Back to results'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(
                    '${names.value?.from ?? '?'} → ${names.value?.to ?? '?'}',
                  ),
                  subtitle: const Text('Same journey, two options'),
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final firstCard = _CompareCard(entry: list[0]);
                  final secondCard = _CompareCard(entry: list[1]);

                  if (constraints.maxWidth < 600) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        firstCard,
                        const SizedBox(height: 12),
                        secondCard,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: firstCard),
                      const SizedBox(width: 12),
                      Expanded(child: secondCard),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              SegmentedButton<Preference>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: Preference.cheapest,
                    label: Text('Cheapest'),
                  ),
                  ButtonSegment(
                    value: Preference.fewestStops,
                    label: Text('Fewest stops'),
                  ),
                  ButtonSegment(value: Preference.none, label: Text('Either')),
                ],
                selected: {preference},
                onSelectionChanged: (set) =>
                    ref.read(preferenceProvider.notifier).select(set.first),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _requestSuggestion(ref),
                child: const Text('Get route suggestion'),
              ),
              OutlinedButton(
                onPressed: suggestion.isLoading
                    ? null
                    : () => _hostedOptions(context, ref),
                child: const Text('Hosted AI options'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Local suggestions use recorded route information. Hosted AI '
                'is optional. Verify route details before travelling.',
              ),
              const SizedBox(height: 12),
              suggestion.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(
                  error is SuggestionException
                      ? error.message
                      : 'Could not get a suggestion.',
                ),
                data: (result) => result == null
                    ? const SizedBox.shrink()
                    : Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.hosted
                                    ? 'Hosted AI suggestion'
                                    : 'Local route suggestion',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              if (result.notice != null) Text(result.notice!),
                              Text(result.reason),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CompareCard extends StatelessWidget {
  const _CompareCard({required this.entry});

  final CompareEntry entry;

  @override
  Widget build(BuildContext context) {
    final type = entry.route.type == TransportType.anbessa
        ? 'Anbessa'
        : 'Minibus';
    final fare = entry.fare == null
        ? 'No recorded fare'
        : formatRecordedFare(entry.fare!);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.route.name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text('Type: $type'),
            Text('Stops: ${entry.stopCount}'),
            Text('Fare: $fare'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go('/route/${entry.route.id}'),
                child: const Text('View details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
