import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/candidate_reviews_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../domain/models/place_activity.dart';
import 'follow_events.dart';

/// Capa dos locais nas listas (Perto, Quero ir, listas, busca...): a foto de
/// avaliação mais recente do usuário ou de quem ele segue, as mesmas fotos
/// que a ficha do local mostra. Sem nenhuma, a lista usa a foto do catálogo.
///
/// Os pedidos de vários cards no mesmo quadro viram uma leitura só (em lote,
/// `placeId in` × `authorId in`). O resultado fica em cache por [ttl]; trocar
/// de conta ou de quem segue limpa tudo.
class PlaceCoverStore extends ChangeNotifier {
  PlaceCoverStore({
    required AuthRepository auth,
    required UserRepository users,
    required ReviewRepository reviews,
    FollowEvents? followEvents,
    this.ttl = const Duration(minutes: 2),
    DateTime Function()? clock,
  }) : _auth = auth,
       _users = users,
       _reviews = reviews,
       _followEvents = followEvents,
       _clock = clock ?? DateTime.now {
    _uid = auth.currentUserId;
    _auth.addListener(_sessionChanged);
    _followEvents?.addListener(clear);
  }

  final AuthRepository _auth;
  final UserRepository _users;
  final ReviewRepository _reviews;
  final FollowEvents? _followEvents;
  final DateTime Function() _clock;
  final Duration ttl;

  String? _uid;
  final Map<String, ({Review? cover, DateTime at})> _covers = {};
  final Set<String> _pending = {};
  final Set<String> _loading = {};
  bool _scheduled = false;
  int _generation = 0;

  /// Capa já conhecida de [placeId]; desconhecida (ou vencida) agenda a
  /// leitura e avisa quando chegar. Pode ser chamado durante o build.
  Review? coverFor(String placeId) {
    final hit = _covers[placeId];
    final fresh = hit != null && _clock().difference(hit.at) < ttl;
    if (!fresh && !_loading.contains(placeId)) {
      _pending.add(placeId);
      if (!_scheduled) {
        _scheduled = true;
        scheduleMicrotask(_flush);
      }
    }
    return hit?.cover;
  }

  /// Esquece tudo (ex.: nova avaliação com foto, mudou quem segue).
  void clear() {
    _generation++;
    _covers.clear();
    _pending.clear();
    _loading.clear();
    notifyListeners();
  }

  void _sessionChanged() {
    if (_auth.currentUserId == _uid) return;
    _uid = _auth.currentUserId;
    clear();
  }

  Future<void> _flush() async {
    _scheduled = false;
    final uid = _uid;
    final repo = _reviews;
    final ids = _pending.toList()..sort();
    _pending.clear();
    if (uid == null || ids.isEmpty || repo is! CandidateReviewsRepository) {
      return;
    }
    final generation = _generation;
    _loading.addAll(ids);
    try {
      final following = await _users.getFollowing(uid);
      final authors = {uid, ...following}.toList()..sort();
      final found = await (repo as CandidateReviewsRepository)
          .reviewsForCandidates(ids, authors);
      if (generation != _generation || _isDisposed) return;
      final best = <String, Review>{};
      for (final r in found) {
        if (!r.hasPhoto || !authors.contains(r.authorId)) continue;
        final current = best[r.placeId];
        if (current == null || r.createdAt.isAfter(current.createdAt)) {
          best[r.placeId] = r;
        }
      }
      final at = _clock();
      var changed = false;
      for (final id in ids) {
        final cover = best[id];
        if (_covers[id]?.cover?.id != cover?.id) changed = true;
        _covers[id] = (cover: cover, at: at);
      }
      if (changed) notifyListeners();
    } on Object {
      // Falha: fica sem capa de avaliação; tenta de novo no próximo pedido.
    } finally {
      if (generation == _generation) _loading.removeAll(ids);
    }
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _auth.removeListener(_sessionChanged);
    _followEvents?.removeListener(clear);
    super.dispose();
  }
}
