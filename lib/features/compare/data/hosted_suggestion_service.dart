import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/suggestion_service.dart';
import 'fake_suggestion_service.dart';

class HostedSuggestionService implements SuggestionService {
  HostedSuggestionService(this.client, this.baseUrl);

  final http.Client client;
  final String baseUrl;

  String _noticeForResponse(http.Response response) {
    String? code;
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['detail'] is Map) {
        final detail = body['detail'] as Map;
        code = detail['code'] as String?;
      }
    } on FormatException {
      // A non-JSON error response still receives the generic status notice.
    }

    return switch (code) {
      'provider_rate_limited' => 'The AI provider is rate limited. Try again later. Showing a local suggestion.',
      'rate_limited' => 'Too many AI requests were sent. Wait a minute and try again. Showing a local suggestion.',
      'provider_timeout' =>
        'The AI provider timed out. Showing a local suggestion.',
      'provider_unavailable' => 'The AI provider is not configured or is unavailable. Showing a local suggestion.',
      'invalid_provider_response' => 'The AI provider response could not be validated. Showing a local suggestion.',
      'no_recorded_fare' => 'A hosted cheapest-route suggestion needs a recorded fare. Showing a local suggestion.',
      'invalid_journey' => 'The backend could not validate this journey. Showing a local suggestion.',
      _ =>
        'Hosted AI is unavailable (HTTP ${response.statusCode}). Showing a local suggestion.',
    };
  }

  Future<Suggestion> _localFallback({
    required String fromName,
    required String toName,
    required Preference preference,
    required List<RouteOption> options,
    required String notice,
  }) async {
    final local = await FakeSuggestionService().suggest(
      fromName: fromName,
      toName: toName,
      preference: preference,
      options: options,
    );
    return Suggestion(
      routeId: local.routeId,
      reason: local.reason,
      notice: notice,
    );
  }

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
      if (response.statusCode != 200) {
        return await _localFallback(
          fromName: fromName,
          toName: toName,
          preference: preference,
          options: options,
          notice: _noticeForResponse(response),
        );
      }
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
    } on TimeoutException {
      return _localFallback(
        fromName: fromName,
        toName: toName,
        preference: preference,
        options: options,
        notice: 'Hosted AI timed out. Showing a local suggestion.',
      );
    } on http.ClientException {
      return _localFallback(
        fromName: fromName,
        toName: toName,
        preference: preference,
        options: options,
        notice: 'Cannot reach the hosted AI endpoint. Check the production API URL and browser CORS configuration. Showing a local suggestion.',
      );
    } on FormatException {
      return _localFallback(
        fromName: fromName,
        toName: toName,
        preference: preference,
        options: options,
        notice: 'Hosted AI returned an invalid response. Showing a local suggestion.',
      );
    } catch (_) {
      return _localFallback(
        fromName: fromName,
        toName: toName,
        preference: preference,
        options: options,
        notice: 'Hosted AI is unavailable. Showing a local suggestion.',
      );
    }
  }
}
