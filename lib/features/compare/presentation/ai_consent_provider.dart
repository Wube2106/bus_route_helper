import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiConsentNotifier extends AsyncNotifier<bool> {
  static const _key = 'preferences.ai_consent';

  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> setConsent(bool consent) async {
    await future;
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setBool(_key, consent);
    if (!saved) throw StateError('Could not save consent preference.');
    state = AsyncData(consent);
  }
}

final aiConsentProvider = AsyncNotifierProvider<AiConsentNotifier, bool>(
  AiConsentNotifier.new,
);
