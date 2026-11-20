/// Erreur typée remontée par les couches data vers les couches supérieures.
///
/// Un Failure porte toujours un [message] exploitable par l'UI, et
/// éventuellement la [cause] technique d'origine pour la journalisation.
sealed class Failure {
  const Failure({required this.message, this.cause, this.label = "Failure"});

  /// Message affichable à l'utilisateur, en français.
  final String message;

  /// Exception d'origine, conservée pour les logs techniques.
  final Object? cause;

  /// Étiquette lisible du type d'erreur, utilisée dans les logs.
  final String label;

  @override
  String toString() => "$label: $message";
}

/// La connexion réseau est indisponible ou a expiré.
final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = "Connexion indisponible. Vérifie ta connexion internet.",
    super.cause,
    super.label = "NetworkFailure",
  });
}

/// Le serveur distant a renvoyé une erreur.
final class ServerFailure extends Failure {
  const ServerFailure({
    super.message = "Erreur serveur. Réessaie plus tard.",
    super.cause,
    super.label = "ServerFailure",
  });
}

/// Les données fournies ne respectent pas les règles métier.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    super.message = "Données invalides. Vérifie les champs.",
    super.cause,
    super.label = "ValidationFailure",
  });
}

/// La ressource demandée n'existe pas.
final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = "Contenu introuvable.",
    super.cause,
    super.label = "NotFoundFailure",
  });
}

/// L'écriture ou la lecture dans le stockage local a échoué.
final class StorageFailure extends Failure {
  const StorageFailure({
    super.message = "Impossible d'enregistrer tes données sur l'appareil.",
    super.cause,
    super.label = "StorageFailure",
  });
}

/// Les règles de sécurité refusent l'accès à la ressource.
final class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = "Accès refusé à cette donnée.",
    super.cause,
    super.label = "PermissionFailure",
  });
}

/// Raison précise d'un échec d'import de document.
enum DocumentFailureReason {
  /// Le fichier dépasse la taille maximale autorisée.
  fileTooLarge,

  /// Le fichier choisi n'est pas un document exploitable.
  invalidFile,

  /// Le document ne contient aucun texte lisible.
  emptyText,

  /// Le traitement OCR requis n'est pas disponible sur la plateforme.
  ocrUnsupported,

  /// Le sélecteur de fichiers n'a pas pu être ouvert.
  pickerUnavailable,

  /// Le traitement du document a échoué pour une autre raison.
  processingFailed,
}

/// L'import ou l'extraction d'un document a échoué.
///
/// La couche présentation choisit le message localisé à partir de [reason] ;
/// le [Failure.message] générique n'est qu'un repli.
final class DocumentFailure extends Failure {
  const DocumentFailure({
    required this.reason,
    super.message = "Impossible de traiter ce document.",
    super.cause,
    super.label = "DocumentFailure",
  });

  /// Raison de l'échec, exploitable par la couche présentation.
  final DocumentFailureReason reason;
}

/// Raison précise d'un refus d'authentification.
///
/// La couche présentation choisit le message localisé à partir de cette
/// raison ; le [Failure.message] générique n'est qu'un repli.
enum AuthFailureReason {
  /// Un compte existe déjà avec cette adresse email.
  emailAlreadyInUse,

  /// Les identifiants fournis ne correspondent à aucun compte.
  invalidCredential,

  /// L'adresse email n'a pas un format accepté par le fournisseur.
  invalidEmail,

  /// L'adresse email doit être confirmée avant d'ouvrir une session.
  emailNotConfirmed,

  /// Le mot de passe ne respecte pas la politique minimale du fournisseur.
  weakPassword,

  /// Le nouveau mot de passe est identique à l'ancien.
  passwordUnchanged,

  /// Le compte a été désactivé par un administrateur.
  userDisabled,

  /// Trop de tentatives ont été envoyées en peu de temps.
  tooManyRequests,

  /// L'élève a fermé la feuille de connexion sans choisir de compte.
  cancelled,

  /// Le code de réinitialisation est invalide ou a déjà été utilisé.
  invalidActionCode,

  /// Le code de réinitialisation a expiré.
  expiredActionCode,

  /// Cause non identifiée — ne doit pas masquer une raison précise.
  unknown,
}

/// Le service d'authentification a refusé l'opération.
final class AuthFailure extends Failure {
  const AuthFailure({
    required this.reason,
    super.message = "L'authentification a échoué.",
    super.cause,
    super.label = "AuthFailure",
  });

  /// Raison du refus, exploitable par la couche présentation.
  final AuthFailureReason reason;
}

/// L'appareil ne peut pas exécuter la fonctionnalité demandée.
///
/// Utilisé notamment lorsque l'IA on-device n'est pas supportée par la
/// plateforme, la version d'Android, l'architecture ou la mémoire disponible.
final class UnsupportedFailure extends Failure {
  const UnsupportedFailure({
    super.message =
        "Cette fonctionnalité n'est pas disponible sur cet appareil.",
    super.cause,
    super.label = "UnsupportedFailure",
  });
}

/// Aucune autre cause identifiée — ne doit pas masquer une erreur précise.
final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = "Une erreur inconnue est survenue.",
    super.cause,
    super.label = "UnknownFailure",
  });
}
