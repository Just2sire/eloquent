import "package:isar_community/isar.dart";
import "package:path_provider/path_provider.dart";

import "../../../core/configs/env.dart";
import "../../../features/dictionary/data/models/index.dart";
import "../../../features/history/data/models/index.dart";

/// Collections Isar enregistrées à l'ouverture de la base.
///
/// Chaque modèle `@collection` doit être ajouté ici, sinon sa collection
/// n'existe pas au runtime.
final List<CollectionSchema<dynamic>> kIsarSchemas =
    <CollectionSchema<dynamic>>[
      TranscriptionSessionModelSchema,
      DictEntryModelSchema,
    ];

/// Ouvre la base Isar de l'application, ou retourne l'instance déjà ouverte.
///
/// Le nom est préfixé par l'environnement : les builds de développement et de
/// production ne partagent donc jamais leurs données locales.
Future<Isar> openIsarDatabase() async {
  final name = Env.scopedKey("eloquent");
  final existing = Isar.getInstance(name);
  if (existing != null) return existing;

  final directory = await getApplicationSupportDirectory();
  return Isar.open(kIsarSchemas, directory: directory.path, name: name);
}
