import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/clothing_card.dart';
import '../widgets/empty_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final favorites = appState.favoriteItems;

          if (favorites.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'No favorites yet',
              message: 'Tap the heart on any listing to save it here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = favorites[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => openListing(context, item),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                              width: 80, height: 80, child: ItemImage(item: item)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('${item.brand} · ${item.size}',
                                  style: TextStyle(
                                      color: Colors.grey.shade600, fontSize: 12)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(item.priceLabel,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  if (item.isSold) ...[
                                    const SizedBox(width: 8),
                                    const StatusBadge(text: 'SOLD'),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove from favorites',
                          icon: const Icon(Icons.favorite, color: Colors.redAccent),
                          onPressed: () {
                            appState.toggleFavorite(item.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(
                                content: const Text('Removed from favorites'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () => appState.toggleFavorite(item.id),
                                ),
                              ));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
