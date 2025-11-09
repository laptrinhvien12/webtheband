import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/anime.dart';

class AnimeRepository {
  /// Xóa anime theo id, bao gồm cả custom và gốc
  static Future<void> deleteAnime(String id) async {
    await deleteAnimeById(id);
    await removeCustomAnime(id);
  }
  // SharedPreferences keys for admin overrides
  static const _kRemoved = 'admin_removed_animes';
  static const _kCustom = 'admin_custom_animes'; // map id->json
  /// Notifier bumped when admin changes data (add/edit/delete) so UI can refresh immediately
  static final ValueNotifier<int> changeNotifier = ValueNotifier<int>(0);

  /// Load the base list from assets and apply admin overrides (removals and custom items)
  static Future<List<Anime>> loadAnimes() async {
    final raw = await rootBundle.loadString('assets/data/animes.json');
    final list = jsonDecode(raw) as List;
    final base = list.map((e) => Anime.fromJson(e)).toList();

    final prefs = await SharedPreferences.getInstance();
    final removed = prefs.getStringList(_kRemoved) ?? <String>[];
    final customMapJson = prefs.getString(_kCustom);
    final customMap = <String, dynamic>{};
    if (customMapJson != null && customMapJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(customMapJson) as Map<String, dynamic>;
        customMap.addAll(decoded);
      } catch (_) {}
    }

    // Start with base but filter removed
    final filtered = base.where((a) => !removed.contains(a.id)).toList();

    // Apply custom overrides (replace if id matches), then add any custom-only items
    final customAnimes = <Anime>[];
    for (final entry in customMap.entries) {
      try {
        final obj = entry.value as Map<String, dynamic>;
        customAnimes.add(Anime.fromJson(obj));
      } catch (_) {}
    }

    // Remove any base items that have a custom override id (we'll replace below)
    final customIds = customAnimes.map((e) => e.id).toSet();
    final merged = filtered.where((a) => !customIds.contains(a.id)).toList();

    // Add custom items at the beginning so admin-added appear first
    merged.insertAll(0, customAnimes);

    return merged;
  }

  /// Permanently (for the app) mark an anime as removed. Returns true on success.
  static Future<bool> deleteAnimeById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final removed = prefs.getStringList(_kRemoved) ?? <String>[];
    if (!removed.contains(id)) removed.add(id);
    final ok = await prefs.setStringList(_kRemoved, removed);
    if (ok) changeNotifier.value++;
    return ok;
  }

  /// Add or update a custom anime (persisted). If id is empty, it will be used as given.
  static Future<bool> addOrUpdateAnime(Anime anime) async {
    final prefs = await SharedPreferences.getInstance();
    final customJson = prefs.getString(_kCustom);
    Map<String, dynamic> customMap = {};
    if (customJson != null && customJson.isNotEmpty) {
      try {
        customMap = Map<String, dynamic>.from(jsonDecode(customJson) as Map);
      } catch (_) {
        customMap = {};
      }
    }
    customMap[anime.id] = anime.toJson();
    final ok = await prefs.setString(_kCustom, jsonEncode(customMap));
    if (ok) changeNotifier.value++;
    return ok;
  }

  /// Completely remove a custom anime entry (if previously added/edited by admin).
  static Future<bool> removeCustomAnime(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final customJson = prefs.getString(_kCustom);
    if (customJson == null || customJson.isEmpty) return false;
    try {
      final customMap = Map<String, dynamic>.from(jsonDecode(customJson) as Map);
      if (customMap.containsKey(id)) {
        customMap.remove(id);
        final ok = await prefs.setString(_kCustom, jsonEncode(customMap));
        if (ok) changeNotifier.value++;
        return ok;
      }
    } catch (_) {}
    return false;
  }
}
