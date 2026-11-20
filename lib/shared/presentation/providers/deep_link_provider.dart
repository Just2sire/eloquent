import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/services/deep_link_service.dart";

part "deep_link_provider.g.dart";

/// Source des liens entrants de l'application.
@Riverpod(keepAlive: true)
DeepLinkService deepLinkService(Ref ref) => AppLinksDeepLinkService();
