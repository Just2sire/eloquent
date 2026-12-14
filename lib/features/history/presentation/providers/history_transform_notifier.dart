import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/errors/app_error.dart";
import "../../../dictation/data/services/prompts.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../../dictation/presentation/providers/dictation_providers.dart";
import "../../domain/entities/index.dart";
import "history_providers.dart";

part "history_transform_notifier.g.dart";

/// État courant d'un post-traitement sur une session de l'historique.
class HistoryTransformState {
  const HistoryTransformState({
    this.isRunning = false,
    this.streamingBuffer,
  });

  final bool isRunning;

  /// Tokens accumulés pendant la génération en cours ; null hors génération.
  final String? streamingBuffer;
}

/// Notifier de post-traitement pour une session de l'historique.
///
/// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
/// instance, créée à la demande et détruite à la navigation retour.
@riverpod
class HistoryTransform extends _$HistoryTransform {
  @override
  HistoryTransformState build(String uid) => const HistoryTransformState();

  Future<void> transform(TransformType type) async {
    if (state.isRunning) return;

    final session = await ref.read(historyRepositoryProvider).getSession(uid);
    if (session == null) return;
    if (!ref.mounted) return;

    state = const HistoryTransformState(isRunning: true, streamingBuffer: "");

    final prompt = buildTransformPrompt(
      text: session.cleanedText,
      type: type,
      language: session.language,
    );
    final llm = ref.read(llmDataSourceProvider);
    final buffer = StringBuffer();

    try {
      await for (final token in llm.run(prompt)) {
        if (!ref.mounted) return;
        buffer.write(token);
        state = HistoryTransformState(
          isRunning: true,
          streamingBuffer: buffer.toString(),
        );
      }
      if (!ref.mounted) return;

      final result = buffer.toString().trim();
      state = const HistoryTransformState();

      await ref.read(historyRepositoryProvider).save(
        TranscriptionSession(
          uid: session.uid,
          createdAt: session.createdAt,
          language: session.language,
          rawText: session.rawText,
          cleanedText: session.cleanedText,
          wordCount: session.wordCount,
          durationSeconds: session.durationSeconds,
          wpm: session.wpm,
          title: session.title,
          tags: session.tags,
          lastTransformResult: result,
          lastTransformType: type,
        ),
      );
      if (!ref.mounted) return;
      ref.invalidate(historyProvider);
    } on AppError {
      if (!ref.mounted) return;
      state = const HistoryTransformState();
      rethrow;
    } on Exception catch (e) {
      if (!ref.mounted) return;
      state = const HistoryTransformState();
      throw LlmInferenceError(e.toString());
    }
  }
}
