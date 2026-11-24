/// Adéquation entre la mémoire disponible et celle requise par un modèle.
///
/// - [comfortable] : marge confortable pour charger le modèle.
/// - [tight] : le modèle tient mais sans marge ; risque de ralentissements.
/// - [insufficient] : mémoire disponible insuffisante pour le charger.
enum MemoryFit { comfortable, tight, insufficient }
