import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../routes/domain/models.dart';
import '../../routes/data/passenger_stations.dart';
import '../../routes/presentation/providers.dart';
import 'search_providers.dart';
import 'stop_dropdown_entries.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(journeyQueryProvider);
    final stops = ref.watch(allStopsProvider);
    final popular = ref.watch(popularStopsProvider);
    final user = ref.watch(authStateProvider);
    final notifier = ref.read(journeyQueryProvider.notifier);

    final entries = stopDropdownEntries(stops.value ?? const <Stop>[]);

    void showMessage() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choose where you start and where you go.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Where are you going today?'),
        actions: [
          IconButton(
            key: const Key('home_account_button'),
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              context.go(user == null ? '/saved/sign-in' : '/account');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...stops.when(
            data: (list) => list.isEmpty
                ? <Widget>[const Text('No stops available.')]
                : <Widget>[],
            loading: () => <Widget>[const LinearProgressIndicator()],
            error: (error, stack) => <Widget>[
              const Text('Could not load stops. Please try again.'),
            ],
          ),
          if (entries.isNotEmpty) ...[
            DropdownMenu<String>(
              key: ValueKey('from-${query.fromId}'),
              label: const Text('From'),
              selectOnly: true,
              expandedInsets: EdgeInsets.zero,
              initialSelection: query.fromId == null
                  ? null
                  : passengerStationId(query.fromId!),
              dropdownMenuEntries: entries,
              onSelected: notifier.setFrom,
            ),
            const SizedBox(height: 12),
            DropdownMenu<String>(
              key: ValueKey('to-${query.toId}'),
              label: const Text('To'),
              selectOnly: true,
              expandedInsets: EdgeInsets.zero,
              initialSelection: query.toId == null
                  ? null
                  : passengerStationId(query.toId!),
              dropdownMenuEntries: entries,
              onSelected: notifier.setTo,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (query.fromId == null || query.toId == null) {
                showMessage();
                return;
              }
              context.go('/results');
            },
            child: const Text('Find routes'),
          ),
          const SizedBox(height: 24),
          Text(
            'Popular destinations',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...popular.when(
            data: (list) => list.isEmpty
                ? <Widget>[const Text('No popular destinations available.')]
                : <Widget>[
                    for (final s in list)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(popularPassengerStops[s.id] ?? s.name),
                          subtitle: s.name == popularPassengerStops[s.id]
                              ? null
                              : Text(s.name),
                          onTap: () {
                            notifier.setTo(s.id);
                            if (query.fromId == null) {
                              showMessage();
                              return;
                            }
                            context.go('/results');
                          },
                        ),
                      ),
                  ],
            loading: () => const <Widget>[
              Center(child: CircularProgressIndicator()),
            ],
            error: (error, stack) => const <Widget>[
              Text('Could not load destinations.'),
            ],
          ),
        ],
      ),
    );
  }
}
