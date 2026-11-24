import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/constants/model_catalog.dart";
import "../../../ai/domain/entities/index.dart";
import "../../../ai/domain/enums/index.dart";
import "../../data/datasources/index.dart";
import "../../domain/enums/index.dart";

part "dictation_providers.g.dart";

/// Source de transcription streaming (mode `dual`, Sherpa), partagée.
@Riverpod(keepAlive: true)
AsrDataSource asrDataSource(Ref ref) => SherpaAsrDataSource();

/// Source de nettoyage LLM (mode `dual`, Qwen), partagée.
@Riverpod(keepAlive: true)
LlmDataSource llmDataSource(Ref ref) => EdgeAiLlmDataSource();

/// Modèle multimodal unique (mode `single`, Gemma 4) : ASR + nettoyage.
@Riverpod(keepAlive: true)
MultimodalDataSource multimodalDataSource(Ref ref) =>
    EdgeAiMultimodalDataSource();

/// ASR « semblant de streaming » (mode `single`) adossé au modèle multimodal.
@Riverpod(keepAlive: true)
AsrDataSource multimodalAsrDataSource(Ref ref) =>
    MultimodalAsrDataSource(ref.watch(multimodalDataSourceProvider));

/// Modèle de reconnaissance vocale d'un palier pour une langue donnée.
///
/// `null` quand le catalogue ne propose aucun modèle ASR pour cette
/// combinaison : l'appelant doit alors retomber sur le modèle par défaut.
@Riverpod(keepAlive: true)
AiModelConfig? asrModel(Ref ref, DeviceTier tier, DictationLanguage language) {
  final models = kTierModels[tier] ?? const <AiModelConfig>[];

  return _firstMatching(
    models,
    (model) => model.type == AiModelType.asr && model.language == language.name,
  );
}

/// Modèle de nettoyage LLM d'un palier donné.
@Riverpod(keepAlive: true)
AiModelConfig? llmModel(Ref ref, DeviceTier tier) {
  final models = kTierModels[tier] ?? const <AiModelConfig>[];

  return _firstMatching(models, (model) => model.type == AiModelType.llm);
}

AiModelConfig? _firstMatching(
  List<AiModelConfig> models,
  bool Function(AiModelConfig model) matches,
) {
  for (final model in models) {
    if (matches(model)) {
      return model;
    }
  }

  return null;
}
