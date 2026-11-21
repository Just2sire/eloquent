import "dart:io";

import "../../domain/enums/index.dart";

/// Fichier système exposant la mémoire de l'appareil sous Android et Linux.
const kMemInfoPath = "/proc/meminfo";

/// Détecte les capacités matérielles de l'appareil pour choisir le palier.
///
/// La RAM totale vient de `/proc/meminfo`, comme dans le POC 0.3 : c'est la
/// source que `device_info_plus` consulte en second recours, et elle ne demande
/// aucune permission.
class DeviceCapabilityProbe {
  DeviceCapabilityProbe([File? memInfoFile])
    : _memInfoFile = memInfoFile ?? File(kMemInfoPath);

  final File _memInfoFile;

  /// Palier correspondant à la RAM totale, ou Tier 1 si elle est illisible.
  Future<DeviceTier> detectTier() async {
    final memory = await _readMemory();
    return _tierForRamMb(memory.totalMb);
  }

  /// Mémoire système disponible, en mégaoctets.
  Future<int> getAvailableRamMb() async {
    final memory = await _readMemory();
    return memory.availableMb;
  }

  /// Toujours faux : `dart:io` n'expose pas la prise en charge de Vulkan et le
  /// pipeline LLM utilise OpenCL. À remplacer par une sonde native si un
  /// runtime l'exige.
  Future<bool> supportsVulkan() async {
    // TODO(Just2sire): [Phase 2] Sonde native Vulkan si un runtime l'exige.
    return false;
  }

  Future<({int totalMb, int availableMb})> _readMemory() async {
    try {
      return parseMemInfoMb(await _memInfoFile.readAsString());
    } on FileSystemException {
      return (totalMb: 0, availableMb: 0);
    }
  }
}

/// Lit `MemTotal` et `MemAvailable` (en kilo-octets) d'un `/proc/meminfo`.
({int totalMb, int availableMb}) parseMemInfoMb(String content) {
  var totalKb = 0;
  var availableKb = 0;

  for (final line in content.split("\n")) {
    if (line.startsWith("MemTotal:")) {
      totalKb = _kilobytes(line);
    } else if (line.startsWith("MemAvailable:")) {
      availableKb = _kilobytes(line);
    }
  }

  return (totalMb: totalKb ~/ 1024, availableMb: availableKb ~/ 1024);
}

/// Seuils mesurés par le POC 0.3 : 8 Go puis 12 Go de RAM totale.
DeviceTier _tierForRamMb(int totalRamMb) {
  if (totalRamMb >= 12 * 1024) return DeviceTier.tier3;
  if (totalRamMb >= 8 * 1024) return DeviceTier.tier2;
  return DeviceTier.tier1;
}

int _kilobytes(String line) {
  final match = RegExp(r"(\d+)").firstMatch(line);
  final digits = match?.group(1);
  return digits == null ? 0 : int.parse(digits);
}
