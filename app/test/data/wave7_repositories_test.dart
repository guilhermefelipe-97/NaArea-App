import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naarea/data/firebase/firestore_place_history_repository.dart';

void main() {
  final now = DateTime.utc(2026, 11, 4, 21);

  Future<void> addReview(
    FakeFirebaseFirestore db,
    String id, {
    String placeId = 'p',
    int? food = 4,
    int? service,
    required DateTime at,
    bool silent = false,
  }) => db.doc('reviews/$id').set({
    'authorId': 'a-$id',
    'authorName': 'Pessoa $id',
    'placeId': placeId,
    'placeName': 'Local',
    'food': food,
    'ambience': null,
    'service': service,
    'companion': null,
    if (silent) 'silent': true,
    'createdAt': Timestamp.fromDate(at),
  });

  group('histórico do local (F23/F26)', () {
    test('lê a janela inteira em páginas, inclusive silenciosas', () async {
      final db = FakeFirebaseFirestore();
      for (var i = 0; i < 7; i++) {
        await addReview(
          db,
          'r$i',
          at: now.subtract(Duration(days: i)),
          silent: i.isEven,
        );
      }
      await addReview(db, 'old', at: now.subtract(const Duration(days: 400)));
      await addReview(db, 'other', placeId: 'q', at: now);
      final repo = FirestorePlaceHistoryRepository(db, pageSize: 2);
      final reviews = await repo.reviewsSince(
        'p',
        now.subtract(const Duration(days: 365)),
      );
      expect(reviews.map((r) => r.id), [for (var i = 0; i < 7; i++) 'r$i']);
    });

    test('janela acima do limite de leitura falha em vez de truncar', () async {
      final db = FakeFirebaseFirestore();
      for (var i = 0; i < 5; i++) {
        await addReview(db, 'r$i', at: now.subtract(Duration(hours: i)));
      }
      final repo = FirestorePlaceHistoryRepository(
        db,
        pageSize: 2,
        maxPages: 2,
      );
      await expectLater(
        repo.reviewsSince('p', now.subtract(const Duration(days: 1))),
        throwsStateError,
      );
    });

    test('visitas do local a partir da data', () async {
      final db = FakeFirebaseFirestore();
      for (final (id, days) in [('v1', 1), ('v2', 40), ('v3', 500)]) {
        await db.doc('visits/$id').set({
          'authorId': 'a',
          'authorName': 'Ana',
          'placeId': 'p',
          'placeName': 'Local',
          'companion': null,
          'createdAt': Timestamp.fromDate(now.subtract(Duration(days: days))),
        });
      }
      final visits = await FirestorePlaceHistoryRepository(
        db,
      ).visitsSince('p', now.subtract(const Duration(days: 365)));
      expect(visits.map((v) => v.id), ['v1', 'v2']);
    });
  });
}
