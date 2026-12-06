import 'package:flutter/material.dart';

import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/clothing_card.dart';
import 'my_swap_offers_screen.dart';
import 'sell_screen.dart';

class ProposeSwapScreen extends StatefulWidget {
  final ClothingItem requested;

  const ProposeSwapScreen({super.key, required this.requested});

  @override
  State<ProposeSwapScreen> createState() => _ProposeSwapScreenState();
}

class _ProposeSwapScreenState extends State<ProposeSwapScreen> {
  final _messageController = TextEditingController();
  String? _selectedId;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _confirm(ClothingItem offered) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send swap proposal?'),
        content: Text(
          'You offer "${offered.title}" in exchange for '
          '"${widget.requested.title}" from ${widget.requested.sellerName}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    await appState.proposeSwap(
      offered: offered,
      requested: widget.requested,
      message: _messageController.text.trim(),
    );
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    messenger.showSnackBar(SnackBar(
      content: const Text('Swap proposal sent'),
      action: SnackBarAction(
        label: 'View',
        onPressed: () => navigator.push(
          MaterialPageRoute(builder: (_) => const MySwapOffersScreen()),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Propose swap')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final myItems = appState.mySwappableItems;
          ClothingItem? selected;
          for (final i in myItems) {
            if (i.id == _selectedId) selected = i;
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text('You want',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _SmallItemTile(item: widget.requested),
                    const SizedBox(height: 20),
                    const Text('Choose one of your items to offer',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    if (myItems.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Text('You have no active listings to offer.'),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SellScreen()),
                                ),
                                child: const Text('Create a listing'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ...myItems.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SmallItemTile(
                            item: item,
                            selected: item.id == _selectedId,
                            onTap: () => setState(() => _selectedId = item.id),
                          ),
                        )),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Add a message (optional)',
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Confirm proposal'),
                      onPressed: selected == null ? null : () => _confirm(selected!),
                    ),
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

class _SmallItemTile extends StatelessWidget {
  final ClothingItem item;
  final bool selected;
  final VoidCallback? onTap;

  const _SmallItemTile({required this.item, this.selected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? primary : Colors.black.withValues(alpha: 0.06),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(width: 64, height: 64, child: ItemImage(item: item)),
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
                    Text('${item.brand} · ${item.size} · ${item.condition}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    Text(item.priceLabel, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? primary : Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
