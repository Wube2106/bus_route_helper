import '../../routes/domain/models.dart';
import '../domain/last_search.dart';

class PreferencesBootstrap {
  const PreferencesBootstrap({
    required this.lastSearch,
    required this.transportFilter,
  });

  final LastSearch? lastSearch;
  final TransportType? transportFilter;
}
