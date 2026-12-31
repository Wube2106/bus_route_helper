import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../saved/domain/saved_route.dart';
import '../../saved/domain/saved_routes_repository.dart';
import '../../saved/presentation/saved_providers.dart';
import '../../search/presentation/search_providers.dart';
import '../domain/models.dart';
import 'fare_presentation.dart';

class RouteDetailsScreen extends ConsumerStatefulWidget {
  const RouteDetailsScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RouteDetailsScreen> createState() => _RouteDetailsScreenState();
}

class _RouteDetailsScreenState extends ConsumerState<RouteDetailsScreen> {
  bool _saving = false;
  String get routeId => widget.routeId;

  @override
  Widget build(BuildContext context) {
    final routeAsync = ref.watch(routeByIdProvider(routeId));
    final stops = ref.watch(stopsOfRouteProvider(routeId));
    final fare = ref.watch(routeFareProvider(routeId));
    final resolved = ref.watch(resolvedRouteJourneyProvider(routeId)).value;

    Future<void> save(List<Stop> stopList) async {
      if (_saving || stopList.isEmpty) return;
      setState(() => _saving = true);
      try {
        if (ref.read(authStateProvider) == null) {
          final signedIn = await context.push<bool>(
            '/saved/sign-in?returnToSave=true',
          );
          if (!context.mounted || signedIn != true) return;
          if (ref.read(authStateProvider) == null) return;
        }

        final journey = await ref.read(
          resolvedRouteJourneyProvider(routeId).future,
        );
        if (!context.mounted) return;
        final query = ref.read(journeyQueryProvider);
        if (journey == null && query.fromId != null && query.toId != null) {
          throw StateError('The selected journey is not on this route.');
        }
        await ref
            .read(savedRoutesProvider.notifier)
            .add(
              SavedRoute(
                routeId: routeId,
                boardStopId: journey?.fromId ?? stopList.first.id,
                alightStopId: journey?.toId ?? stopList.last.id,
                createdAt: DateTime.now(),
              ),
            )
            .timeout(const Duration(seconds: 15));
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Route saved.')));
        }
      } on TimeoutException {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Save not confirmed. Check your connection and Saved Routes before retrying.',
              ),
            ),
          );
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error is SavedRoutesException
                    ? error.message
                    : 'Could not save this route. Please try again.',
              ),
            ),
          );
        }
      } finally {
        if (context.mounted) setState(() => _saving = false);
      }
    }

    return routeAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Route Details')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Route Details')),
        body: const Center(
          child: Text('Could not load route details. Please try again.'),
        ),
      ),
      data: (route) {
        if (route == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Route Details')),
            body: const Center(child: Text('Route not found.')),
          );
        }

        final type = route.type == TransportType.anbessa
            ? 'Anbessa'
            : 'Minibus';

        return Scaffold(
          appBar: AppBar(title: Text(route.name)),
          body: stops.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => const Center(
              child: Text('Could not load route stops. Please try again.'),
            ),
            data: (stopList) {
              if (stopList.isEmpty) {
                return const Center(
                  child: Text('No stops are available for this route.'),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: ListTile(
                            title: fare.when(
                              loading: () => const Text('Loading fare...'),
                              error: (error, stack) =>
                                  const Text('Fare unavailable.'),
                              data: (value) => Text(
                                value == null
                                    ? 'No recorded fare for this journey'
                                    : formatRecordedFare(value),
                              ),
                            ),
                            subtitle: Text(type),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Stops along this route',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final stop in stopList)
                          ListTile(
                            leading: Icon(
                              stop.id == resolved?.fromId ||
                                      stop.id == resolved?.toId
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                            ),
                            title: Text(stop.name),
                            subtitle: stop.id == resolved?.fromId
                                ? const Text('Board here')
                                : stop.id == resolved?.toId
                                ? const Text('Get off here')
                                : null,
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _saving ? null : () => save(stopList),
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Save route'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => context.go('/map?route=$routeId'),
                            child: const Text('View on map'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
