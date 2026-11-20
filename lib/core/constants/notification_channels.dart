/// Canaux de notification Android.
///
/// Les identifiants sont conservés par l'OS : les renommer crée de nouveaux
/// canaux. Le préfixe `eloquent_` évite toute collision avec les canaux d'une
/// autre application installée sur le même appareil.
class NotificationChannel {
  NotificationChannel._();

  /// Informations générales : bienvenue, mise à jour du compte.
  static const String generalId = "eloquent_general";

  /// Rappels planifiés (révision, session de guidage).
  static const String remindersId = "eloquent_reminders";

  /// Alertes nécessitant une attention immédiate.
  static const String alertsId = "eloquent_alerts";

  /// Fin de traitement différé (OCR, génération d'un résumé ou d'un quiz).
  static const String processingId = "eloquent_processing";

  static const String generalName = "Notifications générales";
  static const String remindersName = "Rappels";
  static const String alertsName = "Alertes importantes";
  static const String processingName = "Traitements";

  static const String generalDescription =
      "Informations générales et mises à jour";
  static const String remindersDescription =
      "Rappels personnalisés et planifiés";
  static const String alertsDescription =
      "Alertes critiques nécessitant une attention immédiate";
  static const String processingDescription =
      "Fin des analyses différées (OCR, transcription)";
}

/// Identifiants des notifications affichées par l'application.
///
/// Les identifiants inférieurs à 100 sont réservés aux notifications
/// ponctuelles, la plage 100–9999 aux rappels planifiés, et 10000 et au-delà
/// aux notifications de fin de traitement.
class NotificationId {
  NotificationId._();

  /// Notification de bienvenue, affichée à la fin de l'accueil.
  static const int welcome = 1;

  /// Notification de mise à jour du compte (profil, abonnement).
  static const int accountUpdate = 2;

  /// Notification de fin de traitement, agrégée par lot.
  static const int queueDone = 10000;

  /// Identifiant d'un rappel planifié, dérivé de l'entité concernée.
  static int forReminder(int entityId) => 100 + (entityId % 9900);
}
