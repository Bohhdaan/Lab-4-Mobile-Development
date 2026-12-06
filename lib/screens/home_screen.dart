import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/category_selector.dart';
import '../widgets/clothing_card.dart';
import '../widgets/search_bar.dart';
import 'explore_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onOpenTab;

  const HomeScreen({super.key, required this.onOpenTab});

  void _openExplore(BuildContext context, {String? category, String? query}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExploreScreen(initialCategory: category, initialQuery: query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final items = appState.marketItems.where((i) => !i.isSold).toList();
            final recent = items.take(6).toList();
            final featured = items
                .where((i) => i.condition == 'Like new' || i.condition == 'New with tags')
                .take(6)
                .toList();
            final popular = [...items]..sort((a, b) => b.likes.compareTo(a.likes));

            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      Icon(Icons.recycling, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      const Text(
                        'ReWear',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ReWearSearchBar(
                    hint: 'Search jackets, Nike, Levi\'s...',
                    onSubmitted: (text) {
                      if (text.trim().isNotEmpty) _openExplore(context, query: text.trim());
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _WelcomeCard(
                  username: appState.username,
                  onSell: () => onOpenTab(2),
                  onBrowse: () => onOpenTab(1),
                ),
                const _SectionTitle('Categories'),
                CategoryButtons(onTap: (c) => _openExplore(context, category: c)),
                _SectionTitle('Featured', onSeeAll: () => onOpenTab(1)),
                _HorizontalItems(items: featured),
                _SectionTitle('Recently added', onSeeAll: () => onOpenTab(1)),
                _HorizontalItems(items: recent),
                _SectionTitle('Popular now', onSeeAll: () => onOpenTab(1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                    children: popular.take(4).map((i) => ClothingCard(item: i)).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OutlinedButton.icon(
                    onPressed: () => onOpenTab(1),
                    icon: const Icon(Icons.grid_view),
                    label: Text('Browse all ${items.length} listings'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final String username;
  final VoidCallback onSell;
  final VoidCallback onBrowse;

  const _WelcomeCard({
    required this.username,
    required this.onSell,
    required this.onBrowse,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi, $username!',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'Give your clothes a second life',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Buy, sell or swap pre-loved fashion with people near you.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: primary,
                ),
                onPressed: onSell,
                child: const Text('Sell an item'),
              ),
              const SizedBox(width: 10),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: onBrowse,
                child: const Text('Explore'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionTitle(this.title, {this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
        ],
      ),
    );
  }
}

class _HorizontalItems extends StatelessWidget {
  final List<ClothingItem> items;

  const _HorizontalItems({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text('Nothing here yet.'),
      );
    }
    return SizedBox(
      height: 240,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SizedBox(
          width: 160,
          child: ClothingCard(item: items[index]),
        ),
      ),
    );
  }
}
