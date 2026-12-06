import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/clothing_card.dart';
import '../widgets/empty_state.dart';
import 'sell_screen.dart';

enum _ListingFilter { all, active, sold }

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  _ListingFilter _filter = _ListingFilter.all;

  void _openForm([ClothingItem? item]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SellScreen(item: item)),
    );
  }

  Future<void> _delete(ClothingItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('"${item.title}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await appState.deleteItem(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Listing deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('New listing'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final items = appState.myItems.where((i) {
            switch (_filter) {
              case _ListingFilter.all:
                return true;
              case _ListingFilter.active:
                return !i.isSold;
              case _ListingFilter.sold:
                return i.isSold;
            }
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SegmentedButton<_ListingFilter>(
                  segments: const [
                    ButtonSegment(value: _ListingFilter.all, label: Text('All')),
                    ButtonSegment(value: _ListingFilter.active, label: Text('Active')),
                    ButtonSegment(value: _ListingFilter.sold, label: Text('Sold')),
                  ],
                  selected: {_filter},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _filter = s.first),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No listings here',
                        message: 'Items you put up for sale or swap will appear here.',
                        action: OutlinedButton(
                          onPressed: () => _openForm(),
                          child: const Text('Create listing'),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) => _MyListingTile(
                          item: items[index],
                          onEdit: () => _openForm(items[index]),
                          onDelete: () => _delete(items[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MyListingTile extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MyListingTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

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
                child: SizedBox(width: 72, height: 72, child: ItemImage(item: item)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('${item.priceLabel} · ${item.type.label}',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                    const SizedBox(height: 6),
                    StatusBadge(
                      text: item.isSold ? 'Sold' : 'Active',
                      color: item.isSold ? Colors.grey.shade600 : primary,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Listing actions',
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'status':
                      appState.setSold(item, !item.isSold);
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                    value: 'status',
                    child: Text(item.isSold ? 'Mark as active' : 'Mark as sold'),
                  ),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
