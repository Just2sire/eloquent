import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/constants/model_catalog.dart";
import "../../domain/entities/index.dart";
import "../../domain/enums/index.dart";

part "ai_model_providers.g.dart";

/// Modèles téléchargés au premier lancement pour un palier donné.
@Riverpod(keepAlive: true)
List<AiModelConfig> tierModels(Ref ref, DeviceTier tier) {
  return kTierModels[tier] ?? const [];
}
