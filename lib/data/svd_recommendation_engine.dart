import 'local_recommendation_engine.dart';
import 'recommendation_repository.dart';

/// Thesis REQ-5.2.1 specifies **SVD** (matrix factorization) for collaborative filtering.
///
/// Production SVD would run server-side (Cloud Function / Django) over an
/// implicit-feedback matrix: students × programs/colleges with survey scores.
/// This client stub documents that architecture and falls back to the
/// rule-based [LocalRecommendationEngine] so recommendations remain explainable
/// without a Surprise/scikit-learn runtime in Flutter.
abstract final class SvdRecommendationEngine {
  SvdRecommendationEngine._();

  static const int latentFactors = 8;
  static const bool enabled = false;

  /// When [enabled] is false, delegates to the local rule-based engine.
  static Future<List<RecommendationResult>> recommend({
    required Map<String, dynamic> answers,
  }) async {
    if (!enabled) {
      return LocalRecommendationEngine.compute(answers);
    }

    // Placeholder for future Cloud Function call:
    // final response = await FirebaseFunctions.instance
    //     .httpsCallable('svdRecommend')
    //     .call({'answers': answers});
    // return parseResults(response.data);

    return LocalRecommendationEngine.compute(answers);
  }
}
