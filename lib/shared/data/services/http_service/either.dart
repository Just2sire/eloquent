/// Représente une valeur qui peut être absente d'un côté ou de l'autre.
///
/// Un Either est soit un [Left] (échec), soit un [Right] (succès). Il permet
/// de remonter une erreur de façon explicite et composable, sans exception
/// implicite ni `try/catch` éparpillé dans les couches supérieures.
sealed class Either<L, R> {
  const Either();

  /// Vrai si cet Either porte un échec.
  bool get isLeft => this is Left<L, R>;

  /// Vrai si cet Either porte une valeur de succès.
  bool get isRight => this is Right<L, R>;

  /// Réduit cet Either à une valeur unique en appliquant la branche
  /// correspondante. Pattern-matching exhaustif sans `if` sur le type.
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    final result = switch (this) {
      Left<L, R>(:final left) => onLeft(left),
      Right<L, R>(:final right) => onRight(right),
    };
    return result;
  }

  /// La valeur de succès, ou `null` si cet Either est un échec.
  R? get rightOrNull => switch (this) {
    Left<L, R>() => null,
    Right<L, R>(:final right) => right,
  };

  /// L'erreur, ou `null` si cet Either est un succès.
  L? get leftOrNull => switch (this) {
    Left<L, R>(:final left) => left,
    Right<L, R>() => null,
  };
}

/// Le côté gauche d'un [Either] : l'échec.
final class Left<L, R> extends Either<L, R> {
  const Left(this.left);

  /// La valeur d'échec transportée.
  final L left;

  @override
  String toString() => "Left($left)";
}

/// Le côté droit d'un [Either] : le succès.
final class Right<L, R> extends Either<L, R> {
  const Right(this.right);

  /// La valeur de succès transportée.
  final R right;

  @override
  String toString() => "Right($right)";
}
