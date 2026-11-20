import "../../../dictation/domain/enums/index.dart";

/// Session de dictée complète, indépendante de son mode de stockage.
class TranscriptionSession {
  const TranscriptionSession({
    required this.uid,
    required this.createdAt,
    required this.language,
    required this.rawText,
    required this.cleanedText,
    required this.wordCount,
    required this.durationSeconds,
    required this.wpm,
    this.lastTransformResult,
    this.lastTransformType,
  });

  final String uid;
  final DateTime createdAt;
  final DictationLanguage language;
  final String rawText;
  final String cleanedText;
  final int wordCount;
  final int durationSeconds;
  final double wpm;
  final String? lastTransformResult;
  final TransformType? lastTransformType;
}
