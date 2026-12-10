import '../../domain/highlight.dart';

/// Destaque ativo de um local: começa no pagamento e dura
/// [Highlight.duration].
class SponsoredSlot {
  const SponsoredSlot(this.id, this.placeId, this.startsAt, this.endsAt);
  final String id, placeId;
  final DateTime startsAt, endsAt;
  bool active(DateTime now) => !now.isBefore(startsAt) && now.isBefore(endsAt);
}

/// Destaques ativos agora (feed de amigos e Perto).
abstract class SponsorshipRepository {
  Future<List<SponsoredSlot>> current(DateTime now);
}

/// Contratação do Destaque pelo titular. O pagamento ainda é simulado: o
/// botão de pagar ativa direto.
abstract class HighlightCheckoutRepository {
  /// Destaque do local (ativo ou vencido); `null` se nunca foi contratado.
  Future<SponsoredSlot?> highlightOf(String placeId);

  /// Ativa por [Highlight.duration] a partir de agora. Só o titular
  /// verificado consegue (Rules); renovar só depois de vencer.
  Future<void> activate(String placeId, {required String ownerId});
}
