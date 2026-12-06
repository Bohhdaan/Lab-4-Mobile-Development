import 'package:flutter/material.dart';

import '../models/swap_offer.dart';
import '../services/app_state.dart';
import '../widgets/clothing_card.dart';
import '../widgets/empty_state.dart';
import 'listing_details_screen.dart';

String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

Color statusColor(SwapStatus status) {
  switch (status) {
    case SwapStatus.pending:
      return Colors.orange.shade700;
    case SwapStatus.accepted:
      return Colors.green.shade700;
    case SwapStatus.declined:
      return Colors.red.shade700;
  }
}

class MySwapOffersScreen extends StatelessWidget {
  const MySwapOffersScreen({super.key});

  void _showDetails(BuildContext context, SwapOffer offer) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Swap proposal',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  StatusBadge(text: offer.status.label, color: statusColor(offer.status)),
                ],
              ),
              const SizedBox(height: 12),
              _DetailLine('You offer', offer.offeredTitle),
              _DetailLine('You want', offer.requestedTitle),
              _DetailLine('Seller', offer.sellerName),
              _DetailLine('Sent on', formatDate(offer.date)),
              if (offer.message.isNotEmpty) _DetailLine('Message', offer.message),
              const SizedBox(height: 8),
              Text(_statusText(offer.status),
                  style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: appState.getItem(offer.requestedItemId) == null
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ListingDetailsScreen(
                                      itemId: offer.requestedItemId),
                                ),
                              );
                            },
                      child: const Text('View item'),
                    ),
                  ),
                  if (offer.status == SwapStatus.pending) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                        onPressed: () {
                          appState.cancelSwapOffer(offer.id);
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Swap proposal withdrawn')),
                          );
                        },
                        child: const Text('Withdraw'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusText(SwapStatus status) {
    switch (status) {
      case SwapStatus.pending:
        return 'Waiting for the seller to respond.';
      case SwapStatus.accepted:
        return 'The seller accepted! Arrange the exchange in messages.';
      case SwapStatus.declined:
        return 'The seller declined this offer. Try offering a different item.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Swap Offers')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final offers = appState.sortedSwapOffers;
          if (offers.isEmpty) {
            return const EmptyState(
              icon: Icons.swap_horiz,
              title: 'No swap offers yet',
              message: 'Open a listing marked "Swap" and tap "Propose swap".',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: offers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final offer = offers[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showDetails(context, offer),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('To ${offer.sellerName}',
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            const Spacer(),
                            StatusBadge(
                              text: offer.status.label,
                              color: statusColor(offer.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _OfferSide(
                                label: 'Offered',
                                title: offer.offeredTitle,
                                imageUrl: offer.offeredImage,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.swap_horiz),
                            ),
                            Expanded(
                              child: _OfferSide(
                                label: 'Requested',
                                title: offer.requestedTitle,
                                imageUrl: offer.requestedImage,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(formatDate(offer.date),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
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

class _OfferSide extends StatelessWidget {
  final String label;
  final String title;
  final String imageUrl;

  const _OfferSide({required this.label, required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: networkOrPlaceholder(imageUrl, ''),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
