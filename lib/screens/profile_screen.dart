import 'package:flutter/material.dart';

import '../services/app_state.dart';
import 'my_listings_screen.dart';
import 'my_swap_offers_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final myItems = appState.myItems;
          final activeCount = myItems.where((i) => !i.isSold).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: primary.withValues(alpha: 0.15),
                  child: Icon(Icons.person, size: 48, color: primary),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text('@${appState.username}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(appState.bio,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade700)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _StatBox(label: 'Listings', value: myItems.length),
                  const SizedBox(width: 10),
                  _StatBox(label: 'Active', value: activeCount),
                  const SizedBox(width: 10),
                  _StatBox(label: 'Favorites', value: appState.favoriteIds.length),
                  const SizedBox(width: 10),
                  _StatBox(label: 'Swaps', value: appState.swapOffers.length),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.sell_outlined),
                      title: const Text('My Listings'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, const MyListingsScreen()),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: const Text('My Swap Offers'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, const MySwapOffersScreen()),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.settings_outlined),
                      title: const Text('Settings'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, const SettingsScreen()),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final int value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text('$value',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ),
      ),
    );
  }
}
