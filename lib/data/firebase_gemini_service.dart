import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'app_secrets.dart';

/// Gemini via **Firebase AI Logic + Vertex AI** (billed on Firebase Blaze / GCP).
/// Does not use AI Studio prepaid credits or [AppSecrets.geminiApiKey].
abstract final class FirebaseGeminiService {
  FirebaseGeminiService._();

  static GenerativeModel? _chatModel;
  static GenerativeModel? _singleShotModel;

  static GenerativeModel _model({Content? systemInstruction}) {
    final ai = FirebaseAI.vertexAI(
      location: AppSecrets.vertexAiLocation,
    );
    return ai.generativeModel(
      model: AppSecrets.geminiModel,
      systemInstruction: systemInstruction,
      generationConfig: GenerationConfig(
        temperature: systemInstruction != null ? 0.5 : 0.4,
        maxOutputTokens: systemInstruction != null ? 512 : 1024,
      ),
    );
  }

  static Future<String?> generateText(String prompt) async {
    if (!_canCall()) return null;
    try {
      _singleShotModel ??= _model();
      final response = await _singleShotModel!.generateContent([
        Content.text(prompt),
      ]);
      return response.text?.trim();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('FirebaseGeminiService.generateText: $e\n$st');
      }
      return null;
    }
  }

  /// Multi-turn chat with optional system instruction (RAG context).
  static Future<String?> generateChat({
    required String systemInstruction,
    required List<({String role, String text})> turns,
    required String userMessage,
  }) async {
    if (!_canCall()) return null;
    try {
      _chatModel ??= _model(
        systemInstruction: Content.text(systemInstruction),
      );

      final contents = <Content>[];
      for (final turn in turns) {
        if (turn.role == 'user') {
          contents.add(Content.text(turn.text));
        } else {
          contents.add(Content.model([TextPart(turn.text)]));
        }
      }
      contents.add(Content.text(userMessage));

      final response = await _chatModel!.generateContent(contents);
      return response.text?.trim();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('FirebaseGeminiService.generateChat: $e\n$st');
      }
      return null;
    }
  }

  static bool _canCall() {
    if (!AppSecrets.useFirebaseVertexAi) return false;
    if (FirebaseAuth.instance.currentUser == null) {
      if (kDebugMode) {
        debugPrint('FirebaseGeminiService: sign in required for Vertex AI');
      }
      return false;
    }
    return true;
  }
}
