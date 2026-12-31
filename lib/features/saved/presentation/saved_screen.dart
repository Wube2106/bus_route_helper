import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_providers.dart';
import 'saved_providers.dart';
import 'saved_view_providers.dart';
import '../../routes/presentation/fare_presentation.dart';
import '../../search/presentation/search_providers.dart';
import '../domain/saved_routes_repository.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider);
    final entries = ref.watch(savedEntriesProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved Routes')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Sign in to see and save your routes.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/saved/sign-in'),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Routes'),
        actions: [
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.go('/account'),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.account_circle_outlined),
            ),
            title: Text(user.email),
            subtitle: const Text('Signed in'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/account'),
          ),
          const Divider(height: 1),
          Expanded(
            child: entries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    error is SavedRoutesException
                        ? error.message
                        : 'Could not load saved routes. Please try again.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      'No saved routes yet. Save one from its details screen.',
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final e in list)
                      Card(
                        child: ListTile(
                          title: Text(e.routeName),
                          subtitle: Text(
                            e.isAvailable
                                ? '${e.typeLabel} · ${e.fromName} → ${e.toName}\n'
                                      '${e.fare == null ? 'Fare unavailable' : formatRecordedFare(e.fare!)}'
                                : 'This route is no longer available · ${e.fromName} → ${e.toName}',
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Remove',
                            onPressed: () async {
                              try {
                                await ref
                                    .read(savedRoutesProvider.notifier)
                                    .remove(e.saved);
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        error is SavedRoutesException
                                            ? error.message
                                            : 'Could not remove this route. Please try again.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                          onTap: e.isAvailable
                              ? () {
                                  ref
                                      .read(journeyQueryProvider.notifier)
                                      .setJourney(
                                        fromId: e.saved.boardStopId,
                                        toId: e.saved.alightStopId,
                                      );
                                  context.go('/route/${e.saved.routeId}');
                                }
                              : null,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
