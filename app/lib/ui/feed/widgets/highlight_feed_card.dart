import 'package:flutter/material.dart';

import '../../../domain/models/place.dart';
import '../../owner/highlight_tag.dart';
import '../../saved/saved_places_store.dart';
import '../../core/save_button.dart';
import 'feed_card.dart' show placeSubtitle;
import 'place_photo.dart';
import 'package:provider/provider.dart';

/// Card de um local em Destaque (pago) no feed de amigos: mesmo formato dos
/// cards, com o selo discreto "Destaque".
class HighlightFeedCard extends StatelessWidget {
  const HighlightFeedCard({super.key, required this.place, this.onTap});
  final Place place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = placeSubtitle(place.neighborhood, place.category);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Semantics(
        container: true,
        button: true,
        label: 'Destaque: abrir ${place.name}',
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).width.clamp(0, 320) * 0.5,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlacePhoto(place: place),
                    const Positioned(
                      top: 10,
                      right: 10,
                      child: HighlightTag(onDark: true),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(place.name, style: theme.textTheme.titleMedium),
                          if (subtitle.isNotEmpty)
                            Text(subtitle, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    if (place.inCatalog &&
                        context.watch<SavedPlacesStore?>() != null)
                      SaveButton(placeId: place.id),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
