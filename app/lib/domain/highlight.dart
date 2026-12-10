import 'dart:math';

/// Destaque pago pelo titular (simulado por enquanto): R$ 99,90 por 30 dias.
/// Sem regra de quantidade ou nota de avaliações: pagou, aparece.
abstract final class Highlight {
  static const int priceCents = 9990;
  static const Duration duration = Duration(days: 30);
  static const String priceLabel = 'R\$ 99,90';

  /// No máximo quantos destaques entram no feed de amigos por carga.
  static const int maxInFeed = 3;
}

/// Posições sorteadas para [ads] anúncios numa lista de [items] cards: cada
/// posição `p` quer dizer "antes do card `p`" (`p == items` = no fim).
/// Sem repetir posição; ordenadas.
List<int> pickHighlightPositions(int items, int ads, Random random) {
  if (items <= 0 || ads <= 0) return const [];
  final slots = List.generate(items + 1, (i) => i)..shuffle(random);
  return (slots.take(min(ads, slots.length)).toList()..sort());
}

/// Junta [items] e [ads] nas [positions] de [pickHighlightPositions].
List<Object> interleaveHighlights<T extends Object, A extends Object>(
  List<T> items,
  List<A> ads,
  List<int> positions,
) {
  final out = <Object>[];
  var ad = 0;
  for (var i = 0; i <= items.length; i++) {
    while (ad < ads.length && ad < positions.length && positions[ad] == i) {
      out.add(ads[ad++]);
    }
    if (i < items.length) out.add(items[i]);
  }
  return out;
}
