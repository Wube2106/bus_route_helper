import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../preferences/presentation/preferences_providers.dart';
import '../../routes/domain/models.dart';
import '../domain/suggestion_service.dart';
import 'compare_view_providers.dart';
import 'suggestion_controller.dart';
import 'suggestion_providers.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  Future<void> _requestSuggestion(BuildContext context, WidgetRef ref) async {
    var consent = ref.read(aiConsentProvider);

    if (consent == null) {
      consent = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Route suggestion consent'),
          content: const Text(
            'To generate a route suggestion, the app sends your journey '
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

      // Dismissing the dialog is not an explicit decision.
      if (consent == null) return;

      await ref.read(aiConsentProvider.notifier).setConsent(consent);
    }

    if (!context.mounted) return;

    if (!consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Route suggestion was not requested. You can still compare the routes.',
          ),
        ),
      );
      return;
    }

    await ref.read(suggestionControllerProvider.notifier).request();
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
                onPressed: () => _requestSuggestion(context, ref),
                child: const Text('Get route suggestion'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Suggestions are generated automatically using your selected '
                'preference and route information. They may not always be '
                'accurate. Please verify route details before travelling.',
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
                                'Route suggestion',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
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
    final fare = entry.fareEtb == null ? 'unknown' : 'ETB ${entry.fareEtb}';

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
