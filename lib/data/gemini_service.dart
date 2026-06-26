import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app_secrets.dart';
import 'firebase_gemini_service.dart';

enum GeminiFailureKind { quotaExceeded, network, invalidResponse, unknown }

class GeminiResponse {
  const GeminiResponse({
    this.text,
    required this.statusCode,
    this.failure,
    this.modelUsed,
  });

  final String? text;
  final int statusCode;
  final GeminiFailureKind? failure;
  final String? modelUsed;

  bool get isSuccess => text != null && text!.trim().isNotEmpty;
}

/// Gemini calls: optional Vertex (needs App Check), else direct REST API key (no App Check).
abstract final class GeminiService {
  GeminiService._();

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const List<String> _restModelIds = [
    'gemini-2.0-flash',
    'gemini-flash-latest',
    'gemini-2.5-flash',
  ];

  /// Single prompt (recommendations).
  static Future<GeminiResponse> generateContent({
    required String prompt,
    String? systemInstruction,
    Map<String, dynamic>? generationConfig,
  }) async {
    if (AppSecrets.useFirebaseVertexAi) {
      final text = await FirebaseGeminiService.generateText(
        systemInstruction != null
            ? '$systemInstruction\n\n$prompt'
            : prompt,
      );
      if (text != null && text.isNotEmpty) {
        return GeminiResponse(
          text: text,
          statusCode: 200,
          modelUsed: 'vertex:${AppSecrets.geminiModel}',
        );
      }
    }

    if (AppSecrets.useLiveGemini && AppSecrets.geminiApiKey.trim().isNotEmpty) {
      return _generateViaRestApi(
        contents: [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        systemInstruction: systemInstruction,
        generationConfig: generationConfig,
      );
    }

    return const GeminiResponse(
      statusCode: 0,
      failure: GeminiFailureKind.unknown,
    );
  }

  /// Chat with history maps (chatbot).
  static Future<GeminiResponse> generateChat({
    required String systemInstruction,
    required List<Map<String, dynamic>> contents,
    Map<String, dynamic>? generationConfig,
  }) async {
    if (AppSecrets.useFirebaseVertexAi) {
      final turns = <({String role, String text})>[];
      for (final c in contents) {
        final role = c['role'] as String? ?? 'user';
        final parts = c['parts'] as List?;
        final text = parts?.isNotEmpty == true
            ? (parts!.first as Map)['text'] as String? ?? ''
            : '';
        if (text.isNotEmpty) {
          turns.add((role: role, text: text));
        }
      }
      if (turns.isEmpty) {
        return const GeminiResponse(statusCode: 0, failure: GeminiFailureKind.unknown);
      }
      final userMessage = turns.last.text;
      final prior = turns.length > 1
          ? turns.sublist(0, turns.length - 1)
          : <({String role, String text})>[];
      final text = await FirebaseGeminiService.generateChat(
        systemInstruction: systemInstruction,
        turns: prior,
        userMessage: userMessage,
      );
      if (text != null && text.isNotEmpty) {
        return GeminiResponse(
          text: text,
          statusCode: 200,
          modelUsed: 'vertex:${AppSecrets.geminiModel}',
        );
      }
    }

    if (AppSecrets.useLiveGemini && AppSecrets.geminiApiKey.trim().isNotEmpty) {
      return _generateViaRestApi(
        contents: contents,
        systemInstruction: systemInstruction,
        generationConfig: generationConfig,
      );
    }

    return const GeminiResponse(
      statusCode: 0,
      failure: GeminiFailureKind.unknown,
    );
  }

  static Future<GeminiResponse> _generateViaRestApi({
    required List<Map<String, dynamic>> contents,
    String? systemInstruction,
    Map<String, dynamic>? generationConfig,
  }) async {
    final key = AppSecrets.geminiApiKey.trim();
    final body = <String, dynamic>{
      'contents': contents,
      if (systemInstruction != null && systemInstruction.isNotEmpty)
        'systemInstruction': {
          'parts': [
            {'text': systemInstruction},
          ],
        },
      if (generationConfig != null) 'generationConfig': generationConfig,
    };

    GeminiFailureKind? lastFailure;
    var lastStatus = 0;

    for (final model in _restModelIds) {
      try {
        final response = await http
            .post(
              Uri.parse('$_baseUrl/$model:generateContent'),
              headers: {
                'Content-Type': 'application/json',
                'X-goog-api-key': key,
              },
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 45));

        lastStatus = response.statusCode;

        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final text = _extractText(decoded);
          if (text != null && text.trim().isNotEmpty) {
            if (kDebugMode) debugPrint('Gemini REST OK ($model)');
            return GeminiResponse(
              text: text.trim(),
              statusCode: 200,
              modelUsed: model,
            );
          }
          lastFailure = GeminiFailureKind.invalidResponse;
          continue;
        }

        if (response.statusCode == 429) {
          lastFailure = GeminiFailureKind.quotaExceeded;
          if (kDebugMode) {
            debugPrint('Gemini REST quota ($model): ${_errorMessage(response.body)}');
          }
          continue;
        }

        if (response.statusCode == 404) continue;
        lastFailure = GeminiFailureKind.unknown;
      } catch (e, st) {
        lastFailure = GeminiFailureKind.network;
        if (kDebugMode) debugPrint('Gemini REST error ($model): $e\n$st');
      }
    }

    return GeminiResponse(
      statusCode: lastStatus,
      failure: lastFailure ?? GeminiFailureKind.unknown,
    );
  }

  static String? _errorMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final error = decoded['error'];
      if (error is Map) return error['message'] as String?;
    } catch (_) {}
    return null;
  }

  static String? _extractText(Map<String, dynamic> decoded) {
    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map) return null;
    final content = first['content'];
    if (content is! Map) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;
    final part = parts.first;
    if (part is! Map) return null;
    return part['text'] as String?;
  }
}
