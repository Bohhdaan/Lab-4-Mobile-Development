import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing_item.dart';
import '../models/swap_offer.dart';

class StorageService {
  static const _itemsKey = 'items';
  static const _favoritesKey = 'favorites';
  static const _swapsKey = 'swap_offers';
  static const _usernameKey = 'username';
  static const _bioKey = 'bio';
  static const _showSoldKey = 'show_sold';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<ClothingItem>?> loadItems() async {
    final raw = (await _prefs).getString(_itemsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list.map((e) => ClothingItem.fromJson(e)).toList();
  }

  Future<void> saveItems(List<ClothingItem> items) async {
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await (await _prefs).setString(_itemsKey, raw);
  }

  Future<List<SwapOffer>?> loadSwapOffers() async {
    final raw = (await _prefs).getString(_swapsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list.map((e) => SwapOffer.fromJson(e)).toList();
  }

  Future<void> saveSwapOffers(List<SwapOffer> offers) async {
    final raw = jsonEncode(offers.map((e) => e.toJson()).toList());
    await (await _prefs).setString(_swapsKey, raw);
  }

  Future<Set<String>> loadFavorites() async {
    return ((await _prefs).getStringList(_favoritesKey) ?? []).toSet();
  }

  Future<void> saveFavorites(Set<String> ids) async {
    await (await _prefs).setStringList(_favoritesKey, ids.toList());
  }

  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await _prefs;
    return {
      'username': prefs.getString(_usernameKey),
      'bio': prefs.getString(_bioKey),
      'showSold': prefs.getBool(_showSoldKey),
    };
  }

  Future<void> saveSettings({
    required String username,
    required String bio,
    required bool showSold,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_bioKey, bio);
    await prefs.setBool(_showSoldKey, showSold);
  }

  Future<void> clearAll() async {
    await (await _prefs).clear();
  }
}
