import "package:isar_community/isar.dart";

import "../../../dictation/domain/enums/index.dart";
import "../../domain/entities/index.dart";

part "transcription_session_model.g.dart";

/// Représentation Isar d'une session de dictée.
@collection
class TranscriptionSessionModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;

  @Index()
  late DateTime createdAt;

  @Enumerated(EnumType.name)
  late DictationLanguage language;

  late String rawText;
  late String cleanedText;
  late int wordCount;
  late int durationSeconds;
  late double wpm;

  String? title;

  @Index(type: IndexType.value)
  List<String> tags = [];

  String? lastTransformResult;

  @Enumerated(EnumType.name)
  TransformType? lastTransformType;
}

/// Conversion du modèle Isar vers l'entité domaine.
extension TranscriptionSessionModelMapper on TranscriptionSessionModel {
  TranscriptionSession toEntity() {
    return TranscriptionSession(
      uid: uid,
      createdAt: createdAt,
      language: language,
      rawText: rawText,
      cleanedText: cleanedText,
      wordCount: wordCount,
      durationSeconds: durationSeconds,
      wpm: wpm,
      title: title,
      tags: List.unmodifiable(tags),
      lastTransformResult: lastTransformResult,
      lastTransformType: lastTransformType,
    );
  }
}

/// Conversion de l'entité domaine vers le modèle Isar.
extension TranscriptionSessionEntityMapper on TranscriptionSession {
  TranscriptionSessionModel toModel() {
    return TranscriptionSessionModel()
      ..uid = uid
      ..createdAt = createdAt
      ..language = language
      ..rawText = rawText
      ..cleanedText = cleanedText
      ..wordCount = wordCount
      ..durationSeconds = durationSeconds
      ..wpm = wpm
      ..title = title
      ..tags = List.of(tags)
      ..lastTransformResult = lastTransformResult
      ..lastTransformType = lastTransformType;
  }
}
