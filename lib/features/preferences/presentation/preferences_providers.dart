import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/preferences_repository.dart';
import 'preferences_bootstrap.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => throw UnimplementedError(
    'Override preferencesRepositoryProvider in main().',
  ),
);

final preferencesBootstrapProvider = Provider<PreferencesBootstrap>(
  (ref) => throw UnimplementedError(
    'Override preferencesBootstrapProvider in main().',
  ),
);
