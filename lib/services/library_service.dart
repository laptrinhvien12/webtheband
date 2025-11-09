import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/anime.dart';
import 'auth_service.dart';

class HistoryEntry {
  final String id;
  final int ts; // epoch millis
  const HistoryEntry(this.id, this.ts);

  Map<String, dynamic> toJson() => {
    'id': id,
    'ts': ts,
  };
  factory HistoryEntry.fromJson(
    Map<String, dynamic> j,
  ) => HistoryEntry(
    j['id'] as String,
    (j['ts'] as num).toInt(),
  );
}

class LibraryService extends ChangeNotifier {
  static final LibraryService _inst =
      LibraryService._internal();
  factory LibraryService() => _inst;
  // Listen for auth changes so we load the correct per-user data
  LibraryService._internal() {
    auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    // reload storage for the new current user (fire-and-forget)
    init();
  }

  final Set<String> _favorites = <String>{};
  final Set<String> _downloads =
      <String>{}; // DEMO: chỉ lưu id
  final Set<String> _watchlist = <String>{};
  final List<HistoryEntry> _history =
      <HistoryEntry>[];

  // ==== getters
  List<String> get favorites =>
      _favorites.toList();
  List<String> get downloads =>
      _downloads.toList();
  List<String> get watchlist => _watchlist.toList();
  List<HistoryEntry> get historyEntries =>
      List<HistoryEntry>.unmodifiable(_history);

  // ==== init
  Future<void> init() async {
    final sp =
        await SharedPreferences.getInstance();

    // favorites (per-user)
    final favKey = _userKey('lib_favorites');
    final favList = sp.getStringList(favKey) ?? const <String>[];
    _favorites
      ..clear()
      ..addAll(favList);
    // If there is an old global favorites list and the per-user list is empty,
    // migrate it to the per-user key (one-time convenience for existing installs).
    if (_favorites.isEmpty) {
      final oldFav = sp.getStringList('lib_favorites');
      if (oldFav != null && oldFav.isNotEmpty && auth.user != null) {
        _favorites.addAll(oldFav);
        await sp.setStringList(favKey, _favorites.toList());
      }
    }

    // downloads
    final downKey = _userKey('lib_downloads');
    final downList = sp.getStringList(downKey) ?? const <String>[];
    _downloads
      ..clear()
      ..addAll(downList);
    if (_downloads.isEmpty) {
      final oldDown = sp.getStringList('lib_downloads');
      if (oldDown != null && oldDown.isNotEmpty && auth.user != null) {
        _downloads.addAll(oldDown);
        await sp.setStringList(downKey, _downloads.toList());
      }
    }

    // watchlist (per-user)
    final watchKey = _userKey('lib_watchlist');
    final watchList = sp.getStringList(watchKey) ?? const <String>[];
    _watchlist
      ..clear()
      ..addAll(watchList);
    // migrate old global watchlist if exists (unlikely)
    if (_watchlist.isEmpty) {
      final oldWatch = sp.getStringList('lib_watchlist');
      if (oldWatch != null && oldWatch.isNotEmpty && auth.user != null) {
        _watchlist.addAll(oldWatch);
        await sp.setStringList(watchKey, _watchlist.toList());
      }
    }

    // history
    _history.clear();
  final histKey = _userKey('lib_history');
  final hRaw = sp.getString(histKey);
    if (hRaw != null && hRaw.isNotEmpty) {
      try {
        final arr =
            jsonDecode(hRaw) as List<dynamic>;
        for (final e in arr) {
          _history.add(
            HistoryEntry.fromJson(
              e as Map<String, dynamic>,
            ),
          );
        }
      } catch (_) {
        /* ignore malformed */
      }
    }
    // migrate old global history if per-user history is empty
    if (_history.isEmpty) {
      final oldRaw = sp.getString('lib_history');
      if (oldRaw != null && oldRaw.isNotEmpty && auth.user != null) {
        try {
          final arr = jsonDecode(oldRaw) as List<dynamic>;
          for (final e in arr) {
            _history.add(HistoryEntry.fromJson(e as Map<String, dynamic>));
          }
          await sp.setString(histKey, jsonEncode(_history.map((e) => e.toJson()).toList()));
        } catch (_) {}
      }
    }
    notifyListeners();
  }

  // ==== favorites
  bool isFavorite(String id) =>
      _favorites.contains(id);

  Future<void> toggleFavorite(String id) async {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    await _saveFavorites();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final sp =
        await SharedPreferences.getInstance();
    final favKey = _userKey('lib_favorites');
    await sp.setStringList(favKey, _favorites.toList());
  }

  // ==== downloads (offline DEMO)
  bool isDownloaded(String id) =>
      _downloads.contains(id);

  Future<void> addDownload(String id) async {
    _downloads.add(id);
    await _saveDownloads();
    notifyListeners();
  }

  Future<void> removeDownload(String id) async {
    _downloads.remove(id);
    await _saveDownloads();
    notifyListeners();
  }

  Future<void> _saveDownloads() async {
    final sp =
        await SharedPreferences.getInstance();
    final downKey = _userKey('lib_downloads');
    await sp.setStringList(downKey, _downloads.toList());
  }

  // ==== watchlist
  bool isInWatchlist(String id) => _watchlist.contains(id);

  Future<void> toggleWatchlist(String id) async {
    if (_watchlist.contains(id)) {
      _watchlist.remove(id);
    } else {
      _watchlist.add(id);
    }
    await _saveWatchlist();
    notifyListeners();
  }

  Future<void> _saveWatchlist() async {
    final sp = await SharedPreferences.getInstance();
    final watchKey = _userKey('lib_watchlist');
    await sp.setStringList(watchKey, _watchlist.toList());
  }

  // ==== history
  int get historyCount => _history.length;

  Future<void> addToHistory(String id) async {
    // bỏ entry cũ nếu trùng id, thêm bản mới cuối danh sách
    _history.removeWhere((e) => e.id == id);
    _history.add(
      HistoryEntry(
        id,
        DateTime.now().millisecondsSinceEpoch,
      ),
    );

    // giới hạn tối đa
    const maxKeep = 200;
    if (_history.length > maxKeep) {
      _history.removeRange(
        0,
        _history.length - maxKeep,
      );
    }
    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final sp =
        await SharedPreferences.getInstance();
    final arr = _history
        .map((e) => e.toJson())
        .toList();
    final histKey = _userKey('lib_history');
    await sp.setString(histKey, jsonEncode(arr));
  }

  // Helper to scope keys by current user (use 'guest' when not logged in)
  String _userKey(String base) {
    final u = auth.user?.email ?? 'guest';
    // normalize to avoid special chars in keys
    final norm = u.replaceAll(RegExp(r"[^a-z0-9@._-]"), '_');
    return base + '_' + norm;
  }

  // ==== helpers: map id -> Anime
  Map<String, Anime> buildIndex(
    List<Anime> all,
  ) => {for (final a in all) a.id: a};

  List<Anime> mapIdsToAnimes(
    List<String> ids,
    List<Anime> all,
  ) {
    final byId = buildIndex(all);
    final out = <Anime>[];
    for (final id in ids) {
      final a = byId[id];
      if (a != null) out.add(a);
    }
    return out;
  }
  /// Lịch sử (mới → cũ) kèm timestamp
  /// Returns a list of LibraryHistoryItem where each item pairs the Anime
  /// object and its corresponding HistoryEntry. Ordered by newest first.
  List<LibraryHistoryItem> historyWithMeta(
    List<Anime> all,
  ) {
    final byId = buildIndex(all);
    final ordered = List<HistoryEntry>.from(_history)
      ..sort((a, b) => b.ts.compareTo(a.ts));
    final out = <LibraryHistoryItem>[];
    for (final e in ordered) {
      final a = byId[e.id];
      if (a != null) out.add(LibraryHistoryItem(anime: a, entry: e));
    }
    return out;
  }
}

/// Helper class representing a history entry together with its Anime model.
class LibraryHistoryItem {
  final Anime anime;
  final HistoryEntry entry;
  LibraryHistoryItem({required this.anime, required this.entry});
}

final library = LibraryService();
