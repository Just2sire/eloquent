// import "package:flutter_dotenv/flutter_dotenv.dart";

// import "logger.dart";

// /// Charge et expose les valeurs publiques du fichier `.env` embarqué.
// ///
// /// Le fichier réel vit à la racine du projet et n'est jamais commité. Son
// /// modèle documenté est `.env.example`. Les valeurs qu'il contient sont
// /// embarquées dans l'application : elles doivent rester publiques côté client.
// /// Le secret OAuth Google, en particulier, n'a rien à y faire.
// class DotEnvConfig {
//   DotEnvConfig._();

//   static bool _loadAttempted = false;

//   /// Charge `.env` une seule fois.
//   ///
//   /// Un fichier vide ou illisible n'interrompt pas le démarrage :
//   /// l'application reste utilisable sans configuration distante et les écrans
//   /// cloud affichent leur propre erreur. Le fichier doit toutefois exister au
//   /// build puisqu'il est déclaré dans les assets Flutter.
//   static Future<void> load() async {
//     if (_loadAttempted) return;
//     _loadAttempted = true;

//     try {
//       await dotenv.load(isOptional: true);

//       final definedVariableCount = dotenv.env.values
//           .where((value) => value.trim().isNotEmpty)
//           .length;

//       if (definedVariableCount == 0) {
//         Log.w(
//           "Fichier .env absent ou vide : copie .env.example vers .env pour "
//           "configurer Supabase et Google.",
//           tag: "Config",
//         );
//       } else {
//         Log.i(
//           "Configuration .env chargée ($definedVariableCount variables)",
//           tag: "Config",
//         );
//       }
//     } catch (error, stackTrace) {
//       Log.e(
//         "Échec du chargement de .env",
//         tag: "Config",
//         error: error,
//         stackTrace: stackTrace,
//       );
//     }
//   }

//   /// Valeur non vide de [name], ou `null` quand elle n'est pas définie.
//   static String? read(String name) {
//     if (!dotenv.isInitialized) return null;

//     final value = dotenv.maybeGet(name)?.trim();
//     if (value == null || value.isEmpty) return null;

//     return value;
//   }
// }
