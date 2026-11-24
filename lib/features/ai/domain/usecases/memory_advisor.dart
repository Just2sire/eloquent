import "../enums/index.dart";

/// Marge confortable : RAM disponible > 1,6× la taille du modèle.
const double kComfortableMemoryRatio = 1.6;

/// Évalue si un modèle de [requiredMb] peut être chargé avec [availableMb] de
/// RAM disponible.
///
/// Charger un bundle LiteRT-LM occupe grossièrement sa taille en mémoire : on
/// refuse en dessous, on signale un risque sans marge, et on valide au-delà de
/// [kComfortableMemoryRatio].
MemoryFit assessMemory({required int requiredMb, required int availableMb}) {
  if (availableMb < requiredMb) return MemoryFit.insufficient;
  if (availableMb < requiredMb * kComfortableMemoryRatio) {
    return MemoryFit.tight;
  }
  return MemoryFit.comfortable;
}
