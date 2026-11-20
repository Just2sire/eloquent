import "package:app_links/app_links.dart";

/// Source des liens entrants qui ouvrent l'application.
abstract interface class DeepLinkService {
  /// Lien qui a lancé l'application, ou `null` au démarrage normal.
  Future<Uri?> getInitialLink();

  /// Liens reçus pendant que l'application est déjà lancée.
  Stream<Uri> get linkStream;
}

/// Implémentation basée sur `app_links`.
class AppLinksDeepLinkService implements DeepLinkService {
  AppLinksDeepLinkService({AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks();

  final AppLinks _appLinks;

  @override
  Future<Uri?> getInitialLink() => _appLinks.getInitialLink();

  @override
  Stream<Uri> get linkStream => _appLinks.uriLinkStream;
}
