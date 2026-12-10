import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/highlight.dart';
import '../repositories/sponsorship_repository.dart';

/// `placeHighlights/{placeId}`: `{placeId, ownerId, paidAt, amountCents}`.
/// `paidAt` é a hora do servidor; o Destaque vale até
/// `paidAt + Highlight.duration`.
class FirestoreSponsorshipRepository
    implements SponsorshipRepository, HighlightCheckoutRepository {
  FirestoreSponsorshipRepository(this.db);
  final FirebaseFirestore db;

  static const timeout = Duration(seconds: 10);

  CollectionReference<Map<String, dynamic>> get _highlights =>
      db.collection('placeHighlights');

  static SponsoredSlot? _slot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final placeId = d?['placeId'];
    final paidAt = d?['paidAt'];
    if (placeId is! String || placeId != doc.id || paidAt is! Timestamp) {
      return null;
    }
    final start = paidAt.toDate();
    return SponsoredSlot(doc.id, placeId, start, start.add(Highlight.duration));
  }

  @override
  Future<List<SponsoredSlot>> current(DateTime now) async {
    final since = Timestamp.fromDate(now.subtract(Highlight.duration));
    final snap = await _highlights
        .where('paidAt', isGreaterThan: since)
        .limit(50)
        .get()
        .timeout(timeout);
    return [
      for (final doc in snap.docs) ?_slot(doc),
    ].where((slot) => slot.active(now)).toList();
  }

  @override
  Future<SponsoredSlot?> highlightOf(String placeId) async {
    final doc = await _highlights.doc(placeId).get().timeout(timeout);
    return doc.exists ? _slot(doc) : null;
  }

  @override
  Future<void> activate(String placeId, {required String ownerId}) =>
      _highlights
          .doc(placeId)
          .set({
            'placeId': placeId,
            'ownerId': ownerId,
            'paidAt': FieldValue.serverTimestamp(),
            'amountCents': Highlight.priceCents,
          })
          .timeout(timeout);
}
