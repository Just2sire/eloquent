import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../../core/constants/model_catalog.dart";
import "../../domain/entities/index.dart";
import "../../domain/enums/index.dart";
import "../../domain/usecases/memory_advisor.dart";
import "device_capability_providers.dart";

part "model_strategy_providers.g.dart";

const _bytesPerMb = 1024 * 1024;

/// Mémoire vive disponible de l'appareil, en mégaoctets.
@riverpod
Future<int> availableRamMb(Ref ref) {
  return ref.watch(deviceCapabilityProbeProvider).getAvailableRamMb();
}

/// Modèle polyvalent (mode `single`) disponible pour un palier donné, ou `null`
/// si le palier est trop faible pour le proposer.
@riverpod
AiModelConfig? singleStrategyModel(Ref ref, DeviceTier tier) {
  if (tier.index < kGemma4E2B.minTier.index) return null;
  return kGemma4E2B;
}

/// Adéquation entre la RAM disponible et le modèle polyvalent du palier.
///
/// Renvoie `null` si le mode `single` n'est pas proposé pour ce palier.
@riverpod
Future<MemoryFit?> singleStrategyMemoryFit(Ref ref, DeviceTier tier) async {
  final model = ref.watch(singleStrategyModelProvider(tier));
  if (model == null) return null;

  final availableMb = await ref.watch(availableRamMbProvider.future);
  return assessMemory(
    requiredMb: model.sizeBytes ~/ _bytesPerMb,
    availableMb: availableMb,
  );
}
