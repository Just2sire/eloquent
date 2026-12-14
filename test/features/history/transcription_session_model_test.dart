import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/history/data/models/index.dart";
import "package:eloquent/features/history/domain/entities/index.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("le modèle Isar conserve tous les champs vers l'entité", () {
    final createdAt = DateTime(2026, 11, 20, 10, 30);
    final model = TranscriptionSessionModel()
      ..uid = "session-1"
      ..createdAt = createdAt
      ..language = DictationLanguage.fr
      ..rawText = "euh bonjour"
      ..cleanedText = "Bonjour."
      ..wordCount = 2
      ..durationSeconds = 4
      ..wpm = 30
      ..title = "Bonjour au monde"
      ..tags = ["test", "demo"]
      ..lastTransformResult = "Résumé"
      ..lastTransformType = TransformType.summary;

    final entity = model.toEntity();

    expect(entity.uid, "session-1");
    expect(entity.createdAt, createdAt);
    expect(entity.language, DictationLanguage.fr);
    expect(entity.rawText, "euh bonjour");
    expect(entity.cleanedText, "Bonjour.");
    expect(entity.wordCount, 2);
    expect(entity.durationSeconds, 4);
    expect(entity.wpm, 30);
    expect(entity.title, "Bonjour au monde");
    expect(entity.tags, ["test", "demo"]);
    expect(entity.lastTransformResult, "Résumé");
    expect(entity.lastTransformType, TransformType.summary);
  });

  test("l'entité se projette vers le modèle Isar", () {
    final createdAt = DateTime(2026, 11, 20, 10, 30);
    final entity = TranscriptionSession(
      uid: "session-2",
      createdAt: createdAt,
      language: DictationLanguage.en,
      rawText: "um hello",
      cleanedText: "Hello.",
      wordCount: 2,
      durationSeconds: 3,
      wpm: 40,
    );

    final model = entity.toModel();

    expect(model.uid, "session-2");
    expect(model.createdAt, createdAt);
    expect(model.language, DictationLanguage.en);
    expect(model.rawText, "um hello");
    expect(model.cleanedText, "Hello.");
    expect(model.wordCount, 2);
    expect(model.durationSeconds, 3);
    expect(model.wpm, 40);
    expect(model.title, isNull);
    expect(model.tags, isEmpty);
    expect(model.lastTransformResult, isNull);
    expect(model.lastTransformType, isNull);
  });
}
