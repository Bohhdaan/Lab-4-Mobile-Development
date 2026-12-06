import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/clothing_card.dart';
import 'propose_swap_screen.dart';
import 'sell_screen.dart';

class ListingDetailsScreen extends StatelessWidget {
  final String itemId;

  const ListingDetailsScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final item = appState.getItem(itemId);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This listing is no longer available.')),
          );
        }
        return _DetailsView(item: item);
      },
    );
  }
}

class _DetailsView extends StatelessWidget {
  final ClothingItem item;

  const _DetailsView({required this.item});

  void _contactSeller(BuildContext context) {
    final controller = TextEditingController(
      text: 'Hi! Is "${item.title}" still available?',
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Message to ${item.sellerName}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(controller: controller, maxLines: 3),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('Send message'),
                onPressed: () {
                  if (controller.text.trim().isEmpty) return;
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Message sent to ${item.sellerName} (demo)'),
                  ));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = appState.isFavorite(item.id);
    final primary = Theme.of(context).colorScheme.primary;
    final pendingSwap = appState.hasPendingOffer(item.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.redAccent : null),
            onPressed: () => appState.toggleFavorite(item.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ItemImage(item: item),
                if (item.isSold)
                  const Positioned(
                    top: 12,
                    left: 12,
                    child: StatusBadge(text: 'SOLD'),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.brand.toUpperCase(),
                    style: TextStyle(
                        color: Colors.grey.shade600,
                        letterSpacing: 1,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(item.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(item.priceLabel,
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800, color: primary)),
                    const SizedBox(width: 12),
                    StatusBadge(text: item.type.label, color: primary),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        _InfoRow(label: 'Size', value: item.size),
                        _InfoRow(label: 'Category', value: item.category),
                        _InfoRow(label: 'Condition', value: item.condition),
                        _InfoRow(label: 'Listing type', value: item.type.label),
                        _InfoRow(label: 'Status', value: item.isSold ? 'Sold' : 'Active'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Description',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  item.description.isEmpty ? 'No description.' : item.description,
                  style: const TextStyle(height: 1.4),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: primary.withValues(alpha: 0.15),
                      child: Text(appState.sellerOf(item)[0].toUpperCase(),
                          style: TextStyle(color: primary)),
                    ),
                    title: Text(appState.sellerOf(item)),
                    subtitle: Text(item.isMine
                        ? 'This is your listing'
                        : 'Seller from ${item.sellerCity}'),
                  ),
                ),
                const SizedBox(height: 20),
                if (item.isMine)
                  _OwnerActions(item: item)
                else ...[
                  if (item.canBeSwapped)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.swap_horiz),
                        label: Text(pendingSwap ? 'Swap already proposed' : 'Propose swap'),
                        onPressed: pendingSwap
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProposeSwapScreen(requested: item),
                                  ),
                                ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Contact seller'),
                      onPressed: () => _contactSeller(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerActions extends StatelessWidget {
  final ClothingItem item;

  const _OwnerActions({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SellScreen(item: item)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            icon: Icon(item.isSold ? Icons.replay : Icons.check),
            label: Text(item.isSold ? 'Mark active' : 'Mark as sold'),
            onPressed: () => appState.setSold(item, !item.isSold),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
