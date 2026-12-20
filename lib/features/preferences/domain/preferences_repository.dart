import '../../routes/domain/models.dart';
import 'last_search.dart';

abstract interface class PreferencesRepository {
  Future<LastSearch?> readLastSearch();

  Future<void> writeLastSearch(LastSearch? search);

  Future<TransportType?> readTransportFilter();

  Future<void> writeTransportFilter(TransportType? filter);

  Future<bool?> readAiConsent();

  Future<void> writeAiConsent(bool consent);
}
