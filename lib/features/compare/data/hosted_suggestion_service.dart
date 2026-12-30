import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/suggestion_service.dart';
import 'fake_suggestion_service.dart';

class HostedSuggestionService implements SuggestionService {
  HostedSuggestionService(this.client, this.baseUrl);

  final http.Client client;
  final String baseUrl;

  @override
  Future<Suggestion> suggest({
    required String fromName,
    required String toName,
    required Preference preference,
    required List<RouteOption> options,
    String? fromStopId,
    String? toStopId,
  }) async {
    if (options.isEmpty) {
      throw const SuggestionException('Pick routes to compare first.');
    }
    if (fromStopId == null || toStopId == null) {
      throw const SuggestionException('Select a journey first.');
    }
    try {
      final response = await client
          .post(
            Uri.parse(
              '${baseUrl.replaceFirst(RegExp(r'/$'), '')}/ai/suggestion',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'fromStopId': fromStopId,
              'toStopId': toStopId,
              'preference': preference.name,
              'routeIds': options.map((option) => option.routeId).toList(),
              'consent': true,
            }),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) throw const FormatException();
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic> ||
          data['source'] != 'hosted' ||
          data['routeId'] is! String ||
          !options.any((option) => option.routeId == data['routeId']) ||
          data['reason'] is! String ||
          (data['reason'] as String).isEmpty ||
          (data['reason'] as String).length > 500) {
        throw const FormatException();
      }
      return Suggestion(
        routeId: data['routeId'] as String,
        reason: data['reason'] as String,
        hosted: true,
      );
    } catch (_) {
      final local = await FakeSuggestionService().suggest(
        fromName: fromName,
        toName: toName,
        preference: preference,
        options: options,
      );
      return Suggestion(
        routeId: local.routeId,
        reason: local.reason,
        notice: 'Hosted AI is unavailable. Showing a local suggestion.',
      );
    }
  }
}
