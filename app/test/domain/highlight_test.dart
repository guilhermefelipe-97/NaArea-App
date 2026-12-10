import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:naarea/domain/highlight.dart';

void main() {
  test('preço e duração do Destaque', () {
    expect(Highlight.priceCents, 9990);
    expect(Highlight.priceLabel, 'R\$ 99,90');
    expect(Highlight.duration, const Duration(days: 30));
  });

  test('posições sorteadas: distintas, ordenadas e dentro da lista', () {
    for (var seed = 0; seed < 20; seed++) {
      final p = pickHighlightPositions(4, 3, Random(seed));
      expect(p, hasLength(3));
      expect(p.toSet(), hasLength(3));
      expect([...p]..sort(), p);
      expect(p.every((i) => i >= 0 && i <= 4), isTrue);
    }
    expect(pickHighlightPositions(1, 5, Random(1)), hasLength(2));
    expect(pickHighlightPositions(0, 2, Random(1)), isEmpty);
  });

  test('sorteio muda com a semente (não é fixo)', () {
    final all = {
      for (var seed = 0; seed < 30; seed++)
        pickHighlightPositions(6, 1, Random(seed)).single,
    };
    expect(all.length, greaterThan(2));
  });

  test('intercala anúncios antes dos cards indicados', () {
    expect(interleaveHighlights(['a', 'b', 'c'], ['X', 'Y'], [0, 2]), [
      'X',
      'a',
      'b',
      'Y',
      'c',
    ]);
    expect(interleaveHighlights(['a'], ['X'], [1]), ['a', 'X']);
    expect(interleaveHighlights(['a'], <String>[], const []), ['a']);
  });
}
