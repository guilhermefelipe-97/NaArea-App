import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naarea/ui/core/place_cover_store.dart';
import 'package:naarea/ui/feed/widgets/place_photo.dart';
import 'package:naarea/data/repositories/review_photo_repository.dart';
import 'package:naarea/ui/feed/widgets/review_photo.dart';
import 'package:provider/provider.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  test('capa = foto mais recente minha ou de quem sigo; ignora sem foto e '
      'de estranhos; uma leitura para vários locais', () async {
    final auth = FakeAuthRepository(uid: 'me');
    final users = FakeUserRepository()..followingByUser['me'] = {'ana'};
    final reviews = FakeReviewRepository()
      ..stored.addAll([
        review(
          id: 'old',
          authorId: 'ana',
          placeId: 'a',
          hasPhoto: true,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
        review(
          id: 'mine',
          authorId: 'me',
          placeId: 'a',
          hasPhoto: true,
          createdAt: DateTime.utc(2026, 2, 1),
        ),
        review(
          id: 'nophoto',
          authorId: 'ana',
          placeId: 'a',
          createdAt: DateTime.utc(2026, 3, 1),
        ),
        review(
          id: 'stranger',
          authorId: 'zé',
          placeId: 'b',
          hasPhoto: true,
          createdAt: DateTime.utc(2026, 3, 1),
        ),
      ]);
    final store = PlaceCoverStore(auth: auth, users: users, reviews: reviews);
    expect(store.coverFor('a'), isNull);
    expect(store.coverFor('b'), isNull);
    await pumpEventQueue();
    expect(store.coverFor('a')?.id, 'mine');
    expect(store.coverFor('b'), isNull);
    expect(reviews.candidateFetches, hasLength(1));
    store.dispose();
  });

  testWidgets('PlacePhoto sem foto do catálogo mostra a foto da avaliação', (
    tester,
  ) async {
    final reviews = FakeReviewRepository()
      ..stored.add(
        review(id: 'r1', authorId: 'me', placeId: 'x', hasPhoto: true),
      );
    final store = PlaceCoverStore(
      auth: FakeAuthRepository(uid: 'me'),
      users: FakeUserRepository(),
      reviews: reviews,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PlaceCoverStore>.value(value: store),
          Provider<ReviewPhotoRepository>.value(
            value: FakeReviewPhotoRepository(),
          ),
        ],
        child: MaterialApp(
          home: SizedBox(
            width: 200,
            height: 120,
            child: PlacePhoto(place: place(id: 'x')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byType(ReviewPhoto), findsOneWidget);
    expect(find.byKey(const Key('place-photo-fallback')), findsOneWidget);
  });
}
