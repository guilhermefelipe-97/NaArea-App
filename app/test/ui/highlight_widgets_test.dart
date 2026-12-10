import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naarea/domain/models/place.dart';
import 'package:naarea/ui/feed/widgets/highlight_feed_card.dart';
import 'package:naarea/ui/nearby/nearby_view.dart';
import 'package:naarea/ui/nearby/nearby_view_model.dart';

const _place = Place(
  id: 'mangai',
  name: 'Mangai',
  category: 'Restaurante',
  neighborhood: 'Tirol',
  city: 'Natal',
);

void main() {
  testWidgets('card do feed: nome, bairro e selo Destaque; toque abre', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [HighlightFeedCard(place: _place, onTap: () => opened++)],
          ),
        ),
      ),
    );
    expect(find.text('Mangai'), findsOneWidget);
    expect(find.text('Tirol · Restaurante'), findsOneWidget);
    expect(find.byKey(const Key('highlight-tag')), findsOneWidget);
    expect(find.text('Destaque'), findsOneWidget);
    await tester.tap(find.text('Mangai'));
    expect(opened, 1);
  });

  testWidgets('Perto: só o item em destaque tem o selo', (tester) async {
    Widget tile(bool highlighted) => NearbyTile(
      item: NearbyItem(
        place: _place,
        distanceMeters: 120,
        highlighted: highlighted,
      ),
      saved: false,
    );
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: tile(true))));
    expect(find.byKey(const Key('highlight-tag')), findsOneWidget);
    expect(
      nearbySemanticsLabel(
        const NearbyItem(place: _place, distanceMeters: 120, highlighted: true),
        saved: false,
      ),
      contains('Destaque pago'),
    );
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: tile(false))));
    expect(find.byKey(const Key('highlight-tag')), findsNothing);
  });
}
