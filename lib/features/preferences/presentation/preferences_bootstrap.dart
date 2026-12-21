import '../../routes/domain/models.dart';
import '../domain/last_search.dart';

class PreferencesBootstrap {
  const PreferencesBootstrap({
    required this.lastSearch,
    required this.transportFilter,
    required this.aiConsent,
  });

  final LastSearch? lastSearch;
  final TransportType? transportFilter;
  final bool? aiConsent;
}
