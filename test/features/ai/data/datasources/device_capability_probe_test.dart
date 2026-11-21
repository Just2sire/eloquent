import "dart:io";

import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:flutter_test/flutter_test.dart";

DeviceCapabilityProbe _probeFor(Directory root, String content) {
  final file = File("${root.path}/meminfo")..writeAsStringSync(content);
  return DeviceCapabilityProbe(file);
}

/// Sonde dont le `/proc/meminfo` annonce `totalGb` giga-octets de RAM.
DeviceCapabilityProbe _probeForRam(Directory root, int totalGb) {
  return _probeFor(root, "MemTotal: ${totalGb * 1024 * 1024} kB");
}

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync("eloquent_meminfo_");
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  group("parseMemInfoMb", () {
    test("lit la mémoire totale et disponible", () {
      // Arrange
      const content = "MemTotal:       7800000 kB\n"
          "MemAvailable:   3500000 kB\n";

      // Act
      final memory = parseMemInfoMb(content);

      // Assert
      expect(memory.totalMb, 7617);
      expect(memory.availableMb, 3417);
    });

    test("renvoie zéro quand les champs manquent", () {
      // Arrange / Act
      final memory = parseMemInfoMb("SwapTotal: 0 kB");

      // Assert
      expect(memory, (totalMb: 0, availableMb: 0));
    });
  });

  group("detectTier", () {
    test("classe 7 Go en Tier 1", () async {
      // Arrange
      final probe = _probeForRam(root, 7);

      // Act
      final tier = await probe.detectTier();

      // Assert
      expect(tier, DeviceTier.tier1);
    });

    test("bascule en Tier 2 à 8 Go", () async {
      // Arrange
      final probe = _probeForRam(root, 8);

      // Act
      final tier = await probe.detectTier();

      // Assert
      expect(tier, DeviceTier.tier2);
    });

    test("bascule en Tier 3 à 12 Go", () async {
      // Arrange
      final probe = _probeForRam(root, 12);

      // Act
      final tier = await probe.detectTier();

      // Assert
      expect(tier, DeviceTier.tier3);
    });

    test("retombe sur Tier 1 quand la mémoire est illisible", () async {
      // Arrange
      final probe = DeviceCapabilityProbe(File("${root.path}/absent"));

      // Act
      final tier = await probe.detectTier();

      // Assert
      expect(tier, DeviceTier.tier1);
    });
  });

  group("getAvailableRamMb", () {
    test("lit la mémoire disponible", () async {
      // Arrange
      final probe = _probeFor(
        root,
        "MemTotal: 4096000 kB\nMemAvailable: 2048000 kB",
      );

      // Act
      final availableMb = await probe.getAvailableRamMb();

      // Assert
      expect(availableMb, 2000);
    });

    test("renvoie zéro quand le fichier est absent", () async {
      // Arrange
      final probe = DeviceCapabilityProbe(File("${root.path}/absent"));

      // Act
      final availableMb = await probe.getAvailableRamMb();

      // Assert
      expect(availableMb, 0);
    });
  });

  group("supportsVulkan", () {
    test("ne revendique pas Vulkan", () async {
      // Arrange
      final probe = DeviceCapabilityProbe(File("${root.path}/absent"));

      // Act
      final supported = await probe.supportsVulkan();

      // Assert
      expect(supported, isFalse);
    });
  });
}
