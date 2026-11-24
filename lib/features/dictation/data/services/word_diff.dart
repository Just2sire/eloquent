/// Opération d'un segment de diff entre le texte brut et le texte nettoyé.
enum DiffOp { kept, added, removed }

/// Fragment contigu du diff : un ou plusieurs mots partageant la même
/// opération.
class DiffSegment {
  const DiffSegment(this.text, this.op);

  final String text;
  final DiffOp op;

  @override
  bool operator ==(Object other) =>
      other is DiffSegment && other.text == text && other.op == op;

  @override
  int get hashCode => Object.hash(text, op);

  @override
  String toString() => "DiffSegment('$text', $op)";
}

/// Diff mot-à-mot entre [before] (brut) et [after] (nettoyé).
///
/// S'appuie sur la plus longue sous-séquence commune : les mots conservés sont
/// `kept`, ceux retirés du brut `removed`, ceux ajoutés par le nettoyage
/// `added`. La comparaison est sensible à la casse, pour qu'une majuscule
/// corrigée apparaisse comme une modification.
List<DiffSegment> wordDiff(String before, String after) {
  final a = _tokenize(before);
  final b = _tokenize(after);
  final n = a.length;
  final m = b.length;

  // Longueurs de LCS calculées depuis la fin.
  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] = a[i] == b[j]
          ? lcs[i + 1][j + 1] + 1
          : (lcs[i + 1][j] >= lcs[i][j + 1] ? lcs[i + 1][j] : lcs[i][j + 1]);
    }
  }

  final segments = <DiffSegment>[];
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (a[i] == b[j]) {
      _append(segments, a[i], DiffOp.kept);
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      _append(segments, a[i], DiffOp.removed);
      i++;
    } else {
      _append(segments, b[j], DiffOp.added);
      j++;
    }
  }
  while (i < n) {
    _append(segments, a[i++], DiffOp.removed);
  }
  while (j < m) {
    _append(segments, b[j++], DiffOp.added);
  }
  return segments;
}

List<String> _tokenize(String text) {
  return text
      .split(RegExp(r"\s+"))
      .where((word) => word.isNotEmpty)
      .toList(growable: false);
}

/// Fusionne un mot avec le segment précédent s'ils partagent l'opération.
void _append(List<DiffSegment> segments, String word, DiffOp op) {
  if (segments.isNotEmpty && segments.last.op == op) {
    final previous = segments.removeLast();
    segments.add(DiffSegment("${previous.text} $word", op));
  } else {
    segments.add(DiffSegment(word, op));
  }
}
