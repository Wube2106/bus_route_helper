import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/api_config.dart';
import '../../routes/presentation/providers.dart';
import '../data/hosted_suggestion_service.dart';
import '../data/fake_suggestion_service.dart';
import '../domain/suggestion_service.dart';

final suggestionServiceProvider = Provider<SuggestionService>(
  (ref) => FakeSuggestionService(),
);

final hostedSuggestionServiceProvider = Provider<SuggestionService>(
  (ref) =>
      HostedSuggestionService(ref.watch(httpClientProvider), ApiConfig.baseUrl),
);

class PreferenceNotifier extends Notifier<Preference> {
  @override
  Preference build() => Preference.none;

  void select(Preference preference) => state = preference;
}

final preferenceProvider = NotifierProvider<PreferenceNotifier, Preference>(
  PreferenceNotifier.new,
);
