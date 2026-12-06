import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/clothing_item.dart';
import '../screens/listing_details_screen.dart';
import '../services/app_state.dart';

class ClothingCard extends StatelessWidget {
  final ClothingItem item;

  const ClothingCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final isFavorite = appState.isFavorite(item.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openListing(context, item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ItemImage(item: item),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 20,
                          color: isFavorite ? Colors.redAccent : Colors.black54,
                        ),
                        onPressed: () => appState.toggleFavorite(item.id),
                      ),
                    ),
                  ),
                  if (item.isSold)
                    const Positioned(top: 10, left: 10, child: StatusBadge(text: 'SOLD')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.priceLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    '${item.brand} · ${item.size}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void openListing(BuildContext context, ClothingItem item) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ListingDetailsScreen(itemId: item.id)),
  );
}

/// Shows the listing photo, or a simple placeholder when there is no
/// image URL or the image fails to load.
class ItemImage extends StatelessWidget {
  final ClothingItem item;

  const ItemImage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return networkOrPlaceholder(item.imageUrl, item.category);
  }
}

Widget networkOrPlaceholder(String url, String category) {
  final placeholder = _Placeholder(category: category);
  if (url.trim().isEmpty) return placeholder;

  return Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => placeholder,
    loadingBuilder: (context, child, progress) {
      if (progress == null) return child;
      return Container(color: const Color(0xFFEDEAE3));
    },
  );
}

class _Placeholder extends StatelessWidget {
  final String category;

  const _Placeholder({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      color: const Color(0xFFEDEAE3),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcons[category] ?? Icons.checkroom, size: 40, color: color),
          const SizedBox(height: 4),
          Text('No photo', style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;

  const StatusBadge({super.key, required this.text, this.color = Colors.black87});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
