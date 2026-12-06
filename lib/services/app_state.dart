import 'package:flutter/foundation.dart';

import '../data/sample_data.dart';
import '../models/clothing_item.dart';
import '../models/swap_offer.dart';
import 'storage_service.dart';

/// Holds all app data in memory and saves every change to SharedPreferences.
/// Screens listen to it with ListenableBuilder.
class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<ClothingItem> items = [];
  Set<String> favoriteIds = {};
  List<SwapOffer> swapOffers = [];
  String username = 'anna_rewear';
  String bio = 'Student from Lublin. I love vintage jackets and sneakers.';
  bool showSoldItems = false;

  Future<void> load() async {
    final savedItems = await _storage.loadItems();
    if (savedItems == null) {
      items = buildSampleItems();
      swapOffers = buildSampleSwapOffers(items);
      favoriteIds = {'s1', 's4', 's8'};
      await _storage.saveItems(items);
      await _storage.saveSwapOffers(swapOffers);
      await _storage.saveFavorites(favoriteIds);
    } else {
      items = savedItems;
      swapOffers = await _storage.loadSwapOffers() ?? [];
      favoriteIds = await _storage.loadFavorites();
    }

    final settings = await _storage.loadSettings();
    username = settings['username'] ?? username;
    bio = settings['bio'] ?? bio;
    showSoldItems = settings['showSold'] ?? showSoldItems;
    notifyListeners();
  }

  // ---- Listings ----

  /// Listings shown on Home and Explore.
  List<ClothingItem> get marketItems {
    final list = items.where((i) => showSoldItems || !i.isSold).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<ClothingItem> get myItems {
    final list = items.where((i) => i.isMine).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<ClothingItem> get mySwappableItems =>
      myItems.where((i) => !i.isSold).toList();

  ClothingItem? getItem(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  String sellerOf(ClothingItem item) => item.isMine ? username : item.sellerName;

  Future<void> addItem(ClothingItem item) async {
    items.add(item);
    notifyListeners();
    await _storage.saveItems(items);
  }

  Future<void> updateItem(ClothingItem updated) async {
    final index = items.indexWhere((i) => i.id == updated.id);
    if (index == -1) return;
    items[index] = updated;
    notifyListeners();
    await _storage.saveItems(items);
  }

  Future<void> setSold(ClothingItem item, bool sold) async {
    await updateItem(item.copyWith(isSold: sold));
  }

  Future<void> deleteItem(String id) async {
    items.removeWhere((i) => i.id == id);
    favoriteIds.remove(id);
    notifyListeners();
    await _storage.saveItems(items);
    await _storage.saveFavorites(favoriteIds);
  }

  // ---- Favorites ----

  bool isFavorite(String id) => favoriteIds.contains(id);

  List<ClothingItem> get favoriteItems =>
      items.where((i) => favoriteIds.contains(i.id)).toList();

  Future<void> toggleFavorite(String id) async {
    if (!favoriteIds.remove(id)) {
      favoriteIds.add(id);
    }
    notifyListeners();
    await _storage.saveFavorites(favoriteIds);
  }

  // ---- Swap offers ----

  List<SwapOffer> get sortedSwapOffers {
    final list = [...swapOffers];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  bool hasPendingOffer(String requestedItemId) => swapOffers.any((o) =>
      o.requestedItemId == requestedItemId && o.status == SwapStatus.pending);

  Future<void> proposeSwap({
    required ClothingItem offered,
    required ClothingItem requested,
    String message = '',
  }) async {
    swapOffers.add(SwapOffer(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      offeredItemId: offered.id,
      offeredTitle: offered.title,
      offeredImage: offered.imageUrl,
      requestedItemId: requested.id,
      requestedTitle: requested.title,
      requestedImage: requested.imageUrl,
      sellerName: requested.sellerName,
      message: message,
      date: DateTime.now(),
    ));
    notifyListeners();
    await _storage.saveSwapOffers(swapOffers);
  }

  Future<void> cancelSwapOffer(String id) async {
    swapOffers.removeWhere((o) => o.id == id);
    notifyListeners();
    await _storage.saveSwapOffers(swapOffers);
  }

  // ---- Profile & settings ----

  Future<void> updateSettings({
    String? username,
    String? bio,
    bool? showSoldItems,
  }) async {
    this.username = username ?? this.username;
    this.bio = bio ?? this.bio;
    this.showSoldItems = showSoldItems ?? this.showSoldItems;
    notifyListeners();
    await _storage.saveSettings(
      username: this.username,
      bio: this.bio,
      showSold: this.showSoldItems,
    );
  }

  Future<void> resetDemoData() async {
    await _storage.clearAll();
    username = 'anna_rewear';
    bio = 'Student from Lublin. I love vintage jackets and sneakers.';
    showSoldItems = false;
    await load();
  }
}

final appState = AppState();
