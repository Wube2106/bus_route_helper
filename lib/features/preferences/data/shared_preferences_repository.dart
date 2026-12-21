import 'package:shared_preferences/shared_preferences.dart';

import '../../routes/domain/models.dart';
import '../domain/last_search.dart';
import '../domain/preferences_repository.dart';

class SharedPreferencesRepository implements PreferencesRepository {
  SharedPreferencesRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _fromStopIdKey = 'preferences.last_search.from_stop_id';
  static const _toStopIdKey = 'preferences.last_search.to_stop_id';
  static const _transportFilterKey = 'preferences.transport_filter';
  static const _aiConsentKey = 'preferences.ai_consent';

  @override
  Future<LastSearch?> readLastSearch() async {
    try {
      final fromStopId = _preferences.getString(_fromStopIdKey);
      final toStopId = _preferences.getString(_toStopIdKey);

      if (fromStopId == null ||
          toStopId == null ||
          fromStopId.trim().isEmpty ||
          toStopId.trim().isEmpty) {
        return null;
      }

      return LastSearch(
        fromStopId: fromStopId,
        toStopId: toStopId,
      );
    } on TypeError {
      await _preferences.remove(_fromStopIdKey);
      await _preferences.remove(_toStopIdKey);
      return null;
    }
  }

  @override
  Future<void> writeLastSearch(LastSearch? search) async {
    if (search == null ||
        search.fromStopId.trim().isEmpty ||
        search.toStopId.trim().isEmpty) {
      await _preferences.remove(_fromStopIdKey);
      await _preferences.remove(_toStopIdKey);
      return;
    }

    await _preferences.setString(_fromStopIdKey, search.fromStopId);
    await _preferences.setString(_toStopIdKey, search.toStopId);
  }

  @override
  Future<TransportType?> readTransportFilter() async {
    try {
      final storedValue = _preferences.getString(_transportFilterKey);

      if (storedValue == null) return null;

      for (final type in TransportType.values) {
        if (type.name == storedValue) return type;
      }

      await _preferences.remove(_transportFilterKey);
      return null;
    } on TypeError {
      await _preferences.remove(_transportFilterKey);
      return null;
    }
  }

  @override
  Future<void> writeTransportFilter(TransportType? filter) async {
    if (filter == null) {
      await _preferences.remove(_transportFilterKey);
      return;
    }

    await _preferences.setString(_transportFilterKey, filter.name);
  }

  @override
  Future<bool?> readAiConsent() async {
    try {
      return _preferences.getBool(_aiConsentKey);
    } on TypeError {
      await _preferences.remove(_aiConsentKey);
      return null;
    }
  }

  @override
  Future<void> writeAiConsent(bool consent) async {
    await _preferences.setBool(_aiConsentKey, consent);
  }
}
