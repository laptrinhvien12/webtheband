import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/anime_repository.dart';
import '../models/anime.dart';
import '../widgets/anime_card.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import '../services/settings_service.dart';
import '../l10n/app_localizations.dart';
import 'details_screen.dart';
import 'admin_movies_screen.dart';
import 'user_activity_screen.dart';
import 'about_app_screen.dart';
import 'help_info_screen.dart';
import 'terms_of_service_screen.dart';
import 'privacy_policy_screen.dart';


class HomeScreen extends StatefulWidget {
  final Function(bool) onToggleTheme;
  final bool isDark;
  /// initial selected tab index (0..3). Use 3 to open Account (login) tab.
  final int initialIndex;
  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
    this.initialIndex = 0,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _index;
  late Future<List<Anime>> _future;
  String? _selectedGenre;

  @override
  void initState() {
    super.initState();
    _future = AnimeRepository.loadAnimes();
    _index = widget.initialIndex;
    // Listen for admin changes so the UI updates immediately
    AnimeRepository.changeNotifier.addListener(_onRepoChanged);
  }

  void _onRepoChanged() {
    if (!mounted) return;
    setState(() {
      _future = AnimeRepository.loadAnimes();
    });
  }

  @override
  void dispose() {
    AnimeRepository.changeNotifier.removeListener(_onRepoChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Anime>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).translate('app_title')),
            ),
            body: Center(
              child: Text(
                'Lỗi tải dữ liệu: ${snap.error}',
              ),
            ),
          );
        }

        final animes = snap.data ?? const <Anime>[];

        final isAdmin = auth.isLoggedIn && auth.user?.email == 'admin';
        final tabs = isAdmin
            ? [
                _HomeGrid(all: animes),
                _GenresTab(
                  all: animes,
                  selected: _selectedGenre,
                  onSelect: (g) => setState(() => _selectedGenre = g),
                  onClear: () => setState(() => _selectedGenre = null),
                ),
                AccountTab(
                  onToggleTheme: widget.onToggleTheme,
                  isDark: widget.isDark,
                  onLogin: () => setState(() => _index = 0),
                ),
              ]
            : [
                _HomeGrid(all: animes),
                _GenresTab(
                  all: animes,
                  selected: _selectedGenre,
                  onSelect: (g) => setState(() => _selectedGenre = g),
                  onClear: () => setState(() => _selectedGenre = null),
                ),
                _LibraryTab(all: animes),
                AccountTab(
                  onToggleTheme: widget.onToggleTheme,
                  isDark: widget.isDark,
                  onLogin: () => setState(() => _index = 0),
                ),
              ];

        return AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  'XemPhimVuiii',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                actions: [
                  if (auth.isLoggedIn && auth.user?.email == 'admin' && _index == 0)
                    IconButton(
                      icon: const Icon(Icons.edit),
                      tooltip: 'Quản lý phim',
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMoviesScreen())).then((_) {
                        if (!mounted) return;
                        setState(() {
                          _future = AnimeRepository.loadAnimes();
                        });
                      }),
                    ),
                ],
              ),
              // keep default scaffold body (no bright gradient) so the app
              // uses the theme scaffoldBackgroundColor (white for light mode)
              body: SafeArea(
                child: tabs[isAdmin && _index > 1 ? 2 : _index],
              ),
              // hide bottom navigation when not logged in so login form is full-screen
              bottomNavigationBar: auth.isLoggedIn
                  ? NavigationBar(
                      selectedIndex: _index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      destinations: isAdmin
                          ? [
                              NavigationDestination(
                                icon: Icon(Icons.home_outlined),
                                label: AppLocalizations.of(context).translate('home'),
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.category_outlined),
                                label: AppLocalizations.of(context).translate('genres'),
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.person_outline),
                                label: AppLocalizations.of(context).translate('account'),
                              ),
                            ]
                          : [
                              NavigationDestination(
                                icon: Icon(Icons.home_outlined),
                                label: AppLocalizations.of(context).translate('home'),
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.category_outlined),
                                label: AppLocalizations.of(context).translate('genres'),
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.bookmarks_outlined),
                                label: AppLocalizations.of(context).translate('library'),
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.person_outline),
                                label: AppLocalizations.of(context).translate('account'),
                              ),
                            ],
                    )
                  : null,
            );
          },
        );
      },
    );
  }
}

class _HomeGrid extends StatelessWidget {
  final List<Anime> all;
  const _HomeGrid({required this.all});

  @override
  Widget build(BuildContext context) {
    // group animes by genre
    final Map<String, List<Anime>> byGenre = {};
    for (final a in all) {
      for (final g in a.genres) {
        final key = g.trim();
        if (key.isEmpty) continue;
        byGenre.putIfAbsent(key, () => []).add(a);
      }
    }

    // sort genres by number of items (descending)
    final genres = byGenre.keys.toList()
      ..sort((a, b) => byGenre[b]!.length.compareTo(byGenre[a]!.length));

    final isLight = Theme.of(context).brightness == Brightness.light;

    return RefreshIndicator(
      onRefresh: () async {
        // trigger a lightweight reload; repository will update changeNotifier
        await AnimeRepository.loadAnimes();
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: genres.length + 1, // +1 for header (search + chips)
        itemBuilder: (context, idx) {
          if (idx == 0) {
            // header: search + chips
            final chipList = genres.take(8).toList();
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => showSearch(context: context, delegate: AnimeSearchDelegate(all: all)),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isLight ? Colors.orange.shade50 : Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isLight ? Colors.orange.shade200 : Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: isLight ? Colors.orange.shade800 : Colors.white70),
                          const SizedBox(width: 8),
                          Text('Tìm kiếm phim...', style: TextStyle(color: isLight ? Colors.orange.shade800 : Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final g in chipList)
                        ActionChip(
                          label: Text(g, style: TextStyle(color: isLight ? Colors.orange.shade900 : Colors.white)),
                          backgroundColor: isLight ? Colors.orange.shade100 : Colors.white10,
                          onPressed: () {
                            // open genre page
                            final items = byGenre[g] ?? [];
                            Navigator.push(context, MaterialPageRoute(builder: (_) {
                              return Scaffold(
                                appBar: AppBar(title: Text(g), backgroundColor: isLight ? Colors.red.shade900 : Colors.black87),
                                body: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: GridView.builder(
                                    itemCount: items.length,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 0.62,
                                    ),
                                    itemBuilder: (c, i) {
                                      final a = items[i];
                                      return AnimeCard(anime: a, onTap: () => Navigator.pushNamed(c, DetailsScreen.route, arguments: a));
                                    },
                                  ),
                                ),
                              );
                            }));
                          },
                        ),
                    ],
                  ),
                ],
              ),
            );
          }

          final idx2 = idx - 1;
          final genre = genres[idx2];
          final items = byGenre[genre]!;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        genre,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          // open a simple page showing all items for this genre
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) {
                              return Scaffold(
                                appBar: AppBar(
                                  title: Text(genre),
                                  backgroundColor: isLight ? Colors.red.shade900 : Colors.black87,
                                ),
                                body: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: GridView.builder(
                                    itemCount: items.length,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      childAspectRatio: 0.62,
                                    ),
                                    itemBuilder: (c, i) {
                                      final a = items[i];
                                      return AnimeCard(anime: a, onTap: () => Navigator.pushNamed(c, DetailsScreen.route, arguments: a));
                                    },
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                        child: Text('Xem tất cả', style: TextStyle(color: Colors.red.shade800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 240,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final a = items[i];
                      return SizedBox(
                        width: 140,
                        child: AnimeCard(
                          anime: a,
                          onTap: () => Navigator.pushNamed(context, DetailsScreen.route, arguments: a),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GenresTab extends StatelessWidget {
  final List<Anime> all;
  final String? selected;
  final ValueChanged<String> onSelect;
  final VoidCallback onClear;
  const _GenresTab({
    super.key,
    required this.all,
    required this.selected,
    required this.onSelect,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final set = <String>{};
    for (final a in all) {
      for (final g in a.genres) {
        final v = g.trim();
        if (v.isNotEmpty) set.add(v);
      }
    }
    final genres = set.toList()
      ..sort(
        (a, b) => a.toLowerCase().compareTo(
          b.toLowerCase(),
        ),
      );
    final isDark =
        Theme.of(context).brightness ==
        Brightness.dark;

    if (selected != null) {
      final key = selected!.toLowerCase();
      final filtered = all
          .where(
            (a) => a.genres.any(
              (g) =>
                  g.toLowerCase().contains(key),
            ),
          )
          .toList();
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              12,
              12,
              12,
              0,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                  ),
                  onPressed: onClear,
                ),
                Expanded(
                  child: Text(
                    '${AppLocalizations.of(context).translate('genres')}: ${AppLocalizations.of(context).genre(selected!)} (${filtered.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                itemCount: filtered.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                itemBuilder: (context, i) {
                  final a = filtered[i];
                  return AnimeCard(
                    anime: a,
                    onTap: () =>
                        Navigator.pushNamed(
                          context,
                          DetailsScreen.route,
                          arguments: a,
                        ),
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        itemCount: genres.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 3.8,
            ),
        itemBuilder: (context, i) {
          final g = genres[i];
          return InkWell(
            onTap: () => onSelect(g),
            borderRadius: BorderRadius.circular(
              12,
            ),
              child: Ink(
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(12),
                // Light mode: use a warm orange/peach background to match app accent
                color: isDark
                    ? Colors.white.withOpacity(
                        0.08,
                      )
                    : const Color(0xFFFFC371),
                border: Border.all(
                  color: isDark
                      ? Colors.white24
                      : const Color(0xFFB74E00),
                ),
              ),
              child: Center(
                child: Text(
                  g,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- THƯ VIỆN: GIỮ NGUYÊN LOGIC CỦA BẠN, ví dụ tối giản dưới đây ------------
// === Library Tab: Yêu thích · Lịch sử · Ngoại tuyến ==========================
class _LibraryTab extends StatelessWidget {
  final List<Anime> all;
  const _LibraryTab({required this.all});

  String _fmtSince(BuildContext context, int millis) {
    final dt =
        DateTime.fromMillisecondsSinceEpoch(
          millis,
        );
    final now = DateTime.now();
    final d = now.difference(dt);
    if (d.inMinutes < 1) return AppLocalizations.of(context).translate('just_now');
    if (d.inMinutes < 60)
      return AppLocalizations.of(context).translate('minutes_ago').replaceAll('{n}', d.inMinutes.toString());
    if (d.inHours < 24)
      return AppLocalizations.of(context).translate('hours_ago').replaceAll('{n}', d.inHours.toString());
    if (d.inDays < 7)
      return AppLocalizations.of(context).translate('days_ago').replaceAll('{n}', d.inDays.toString());
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: library,
      builder: (context, _) {
        final favs = library.mapIdsToAnimes(
          library.favorites,
          all,
        );
        final offs = library.mapIdsToAnimes(
          library.downloads,
          all,
        );
        final history = library.historyWithMeta(
          all,
        ); // [(anime, entry)]

        return DefaultTabController(
          length: 4,
          child: Column(
            children: [
              const SizedBox(height: 8),
              TabBar(
                isScrollable: true,
                tabs: [
                  Tab(
                    text: AppLocalizations.of(context).translate('favorites_tab') + ' (${favs.length})',
                  ),
                  Tab(
                    // Reuse the existing watchlist storage for a "Playlist" feature in UI
                    text: AppLocalizations.of(context).translate('watchlist_tab') + ' (${library.watchlist.length})',
                  ),
                  Tab(
                    text: AppLocalizations.of(context).translate('history_tab') + ' (${library.historyCount})',
                  ),
                  Tab(
                    text: AppLocalizations.of(context).translate('downloads_tab') + ' (${offs.length})',
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: TabBarView(
                  children: [
                    // 1) YÊU THÍCH – Grid + nút bỏ
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: favs.isEmpty
                          ? Center(
                              child: Text(
                                AppLocalizations.of(context).translate('no_favorites'),
                              ),
                            )
                          : GridView.builder(
                              itemCount: favs.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                              itemBuilder: (context, i) {
                                final a = favs[i];
                                return Stack(
                                  children: [
                                    AnimeCard(
                                      anime: a,
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        DetailsScreen.route,
                                        arguments: a,
                                      ),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 4,
                                      child: IconButton(
                                        tooltip: AppLocalizations.of(context).translate('remove_favorite'),
                                        icon: const Icon(
                                          Icons.favorite,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () => library.toggleFavorite(a.id),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),

                    // 2) DANH SÁCH PHÁT (playlist) – sử dụng library.watchlist
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: library.watchlist.isEmpty
                          ? Center(
                              child: Text(AppLocalizations.of(context).translate('no_playlist')),
                            )
                          : GridView.builder(
                              itemCount: library.watchlist.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.62,
                              ),
                              itemBuilder: (context, i) {
                                final a = library.mapIdsToAnimes(library.watchlist, all)[i];
                                return Stack(
                                  children: [
                                    AnimeCard(
                                      anime: a,
                                      onTap: () => Navigator.pushNamed(context, DetailsScreen.route, arguments: a),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 4,
                                      child: IconButton(
                                        tooltip: AppLocalizations.of(context).translate('remove_watchlist'),
                                        icon: const Icon(Icons.playlist_remove_outlined),
                                        onPressed: () => library.toggleWatchlist(a.id),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),

                    // 2) LỊCH SỬ – List + Xóa tất cả
                    Column(
                      children: [
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(
                                12,
                                8,
                                12,
                                0,
                              ),
                          child: Row(
                            children: [
                                            Expanded(
                                              child: Text(
                                                AppLocalizations.of(context).translate('recently_opened'),
                                                style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight
                                                          .w600,
                                                ),
                                              ),
                                            ),
                              TextButton.icon(
                                onPressed:
                                    library.historyCount ==
                                        0
                                    ? null
                                    : () => library
                                          .clearHistory(),
                                icon: const Icon(
                                  Icons
                                      .delete_sweep_outlined,
                                ),
                                label: Text(
                                  AppLocalizations.of(context).translate('clear_history'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: history.isEmpty
                              ? Center(
                                  child: Text(
                                    AppLocalizations.of(context).translate('no_history'),
                                  ),
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.symmetric(
                                        horizontal:
                                            8,
                                        vertical:
                                            6,
                                      ),
                                  itemCount:
                                      history
                                          .length,
                                  separatorBuilder:
                                      (_, __) =>
                                          const Divider(
                                            height:
                                                1,
                                          ),
                                  itemBuilder: (context, i) {
                                    final item = history[i];
                                    final a = item.anime;
                                    final e = item.entry;
                                    return ListTile(
                                      leading: CircleAvatar(
                                        backgroundImage: NetworkImage(a.posterUrl),
                                      ),
                                      title: Text(a.title),
                                      subtitle: Text(
                                        a.genres.map((g) => AppLocalizations.of(context).genre(g)).join(' · '),
                                      ),
                                      trailing: Text(
                                        _fmtSince(context, e.ts),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        DetailsScreen.route,
                                        arguments: a,
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),

                    // 3) NGOẠI TUYẾN – Grid + bỏ tải
                    Padding(
                      padding:
                          const EdgeInsets.all(
                            12,
                          ),
                      child: offs.isEmpty
                          ? Center(
                              child: Text(
                                AppLocalizations.of(context).translate('no_downloads'),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : GridView.builder(
                              itemCount:
                                  offs.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        3,
                                    mainAxisSpacing:
                                        12,
                                    crossAxisSpacing:
                                        12,
                                    childAspectRatio:
                                        0.62,
                                  ),
                              itemBuilder: (context, i) {
                                final a = offs[i];
                                return Stack(
                                  children: [
                                    AnimeCard(
                                      anime: a,
                                      onTap: () => Navigator.pushNamed(
                                        context,
                                        DetailsScreen
                                            .route,
                                        arguments:
                                            a,
                                      ),
                                    ),
                                    Positioned(
                                      right: 4,
                                      top: 4,
                                      child: IconButton(
                    tooltip: AppLocalizations.of(context).translate('remove_offline'),
                                        icon: const Icon(
                                          Icons
                                              .download_done,
                                        ),
                                        onPressed: () =>
                                            library.removeDownload(
                                              a.id,
                                            ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================ ACCOUNT TAB =====================================
class AccountTab extends StatelessWidget {
  final Function(bool) onToggleTheme;
  final bool isDark;
  final VoidCallback onLogin;
  const AccountTab({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        return auth.isLoggedIn
            ? _ProfileView(
                onToggleTheme: onToggleTheme,
                isDark: isDark,
              )
            : _AuthForm(onLogin: onLogin); // ⬅️ Login / Register
      },
    );
  }
}

class _ProfileView extends StatelessWidget {
  final Function(bool) onToggleTheme;
  final bool isDark;
  const _ProfileView({
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final user = auth.user!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          const CircleAvatar(
            radius: 34,
            child: Icon(Icons.person, size: 34),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).translate('hello', {'email': user.email}),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          // Button to view activity stats
          Card(
            child: ListTile(
              leading: const Icon(Icons.bar_chart),
              title: Text(AppLocalizations.of(context).translate('activity_title')),
              subtitle: Text(AppLocalizations.of(context).translate('activity_subtitle')),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.pushNamed(context, UserActivityScreen.route),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: Text(AppLocalizations.of(context).translate('dark_mode')),
              value: isDark,
              onChanged: (v) => onToggleTheme(v),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
          ),
          // language selection
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(AppLocalizations.of(context).translate('language')),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: DropdownButton<String>(
                  value: settings.localeCode ?? 'vi',
                  items: [
                    DropdownMenuItem(value: 'vi', child: Text(AppLocalizations.of(context).translate('vietnamese'))),
                    DropdownMenuItem(value: 'en', child: Text(AppLocalizations.of(context).translate('english'))),
                  ],
                  onChanged: (v) async {
                    await settings.setLocale(v);
                  },
                ),
              ),
            ),
          ),

          // About, Help, Terms & Privacy
          Card(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(AppLocalizations.of(context).translate('about_title')),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutAppScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(AppLocalizations.of(context).translate('help_title')),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpInfoScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(AppLocalizations.of(context).translate('terms_title')),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsOfServiceScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(AppLocalizations.of(context).translate('privacy_title')),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
                ),
              ],
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_reset),
              title: Text(AppLocalizations.of(context).translate('change_password')),
              onTap: () async => showDialog(context: context, builder: (_) => const _ChangePasswordDialog()),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.logout),
            label: Text(AppLocalizations.of(context).translate('logout')),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
    );
  }
}

// admin routes are direct pushes to screens above

// ---- Auth forms (Login/Register/Forgot/Change) --------------------------------
class _AuthForm extends StatefulWidget {
  final VoidCallback onLogin;
  const _AuthForm({required this.onLogin});
  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  bool _showRegister = false;
  @override
  Widget build(BuildContext context) {
    return _showRegister
        ? _RegisterForm(
            onSwitched: () => setState(() => _showRegister = false),
            onLogin: widget.onLogin,
          )
        : _LoginForm(
            onSwitched: () => setState(() => _showRegister = true),
            onLogin: widget.onLogin,
          );
  }
}

class _LoginForm extends StatefulWidget {
  final VoidCallback onSwitched;
  final VoidCallback onLogin;
  const _LoginForm({required this.onSwitched, required this.onLogin});
  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate())
      return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await auth.login(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
    if (err == null) {
      // notify parent (HomeScreen) to switch to Home tab
      widget.onLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 64,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppLocalizations.of(context).translate('enter_email')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context).translate('password_label'),
                  ),
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty)
                      ? AppLocalizations.of(context).translate('enter_password')
                      : null,
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading
                        ? null
                        : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child:
                                CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                          )
                        : Text(AppLocalizations.of(context).translate('login')),
                  ),
                ),
                const SizedBox(height: 8),
                // quick admin login removed per UX change
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _loading
                      ? null
                      : widget.onSwitched,
                  child: Text(AppLocalizations.of(context).translate('no_account')),
                ),
                TextButton(
                  onPressed: _loading
                      ? null
                      : () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled:
                                true,
                            useSafeArea: true,
                            builder: (_) =>
                                const _ForgotPasswordSheet(),
                          );
                        },
                  child: Text(AppLocalizations.of(context).translate('forgot_password')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  final VoidCallback onSwitched;
  final VoidCallback onLogin;
  const _RegisterForm({required this.onSwitched, required this.onLogin});
  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState
    extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate())
      return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await auth.register(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
    if (err == null) {
      // after successful register, go to Home tab
      widget.onLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 64,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  decoration:
                      const InputDecoration(
                        labelText: 'Email',
                      ),
                  validator: (v) =>
                      (v == null || v.isEmpty)
                      ? 'Vui lòng nhập email'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  decoration:
                      const InputDecoration(
                        labelText:
                            'Mật khẩu (≥ 4 ký tự)',
                      ),
                  obscureText: true,
                  validator: (v) =>
                      (v == null || v.length < 4)
                      ? 'Tối thiểu 4 ký tự'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  decoration:
                      const InputDecoration(
                        labelText:
                            'Nhập lại mật khẩu',
                      ),
                  obscureText: true,
                  validator: (v) =>
                      (v != _password.text)
                      ? 'Mật khẩu không khớp'
                      : null,
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading
                        ? null
                        : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child:
                                CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                          )
                        : const Text(
                            'Tạo tài khoản',
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _loading
                      ? null
                      : widget.onSwitched,
                  child: const Text(
                    'Đã có tài khoản? Đăng nhập',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog
    extends StatefulWidget {
  const _ChangePasswordDialog();
  @override
  State<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState
    extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate())
      return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await auth.changePassword(
      oldPassword: _old.text,
      newPassword: _new.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
    if (err == null && mounted)
      Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context).translate('change_password')),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _old,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).translate('old_password'),
              ),
              obscureText: true,
              validator: (v) =>
                  (v == null || v.isEmpty)
                  ? AppLocalizations.of(context).translate('enter_old_password')
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _new,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).translate('new_password_label'),
              ),
              obscureText: true,
              validator: (v) =>
                  (v == null || v.length < 4)
                  ? AppLocalizations.of(context).translate('min_4_chars')
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _confirm,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).translate('confirm_password_label'),
              ),
              obscureText: true,
              validator: (v) => (v != _new.text)
                  ? AppLocalizations.of(context).translate('passwords_not_match')
                  : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.red,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).translate('cancel')),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child:
                      CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                )
              : Text(AppLocalizations.of(context).translate('save')),
        ),
      ],
    );
  }
}

class _ForgotPasswordSheet
    extends StatefulWidget {
  const _ForgotPasswordSheet();
  @override
  State<_ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState
    extends State<_ForgotPasswordSheet> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPass = TextEditingController();

  bool _requested = false;
  bool _loading = false;
  String? _error;
  String? _demoCode;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPass.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final code = await auth.requestPasswordReset(
      _email.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (code != null && code.length == 6) {
        _requested = true;
        _demoCode = code; // DEMO: hiển thị code
      } else {
        _error = code ?? 'Không thể gửi mã';
      }
    });
  }

  Future<void> _reset() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await auth.resetPasswordWithCode(
      email: _email.text.trim(),
      code: _code.text.trim(),
      newPassword: _newPass.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
    if (err == null && mounted)
      Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(
      context,
    ).viewInsets;
    return Padding(
      padding: EdgeInsets.only(
        bottom: insets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context).translate('forgot_password'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
                TextField(
              controller: _email,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).translate('email_label'),
              ),
            ),
            if (!_requested) ...[
              const SizedBox(height: 12),
              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading
                      ? null
                      : _request,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                        )
                      : Text(AppLocalizations.of(context).translate('request_code')),
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              if (_demoCode != null)
                Text(
                  '${AppLocalizations.of(context).translate('verification_code_demo')} $_demoCode',
                  style: const TextStyle(
                    color: Colors.orange,
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('enter_verification_code'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPass,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('new_password_label'),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading
                      ? null
                      : _reset,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                        )
                      : Text(AppLocalizations.of(context).translate('reset_password_button')),
                ),
              ),
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// --- Search delegate -----------------------------------------------------------
class AnimeSearchDelegate
    extends SearchDelegate<Anime?> {
  final List<Anime> all;
  AnimeSearchDelegate({required this.all});

  @override
  List<Widget>? buildActions(
    BuildContext context,
  ) => [
    if (query.isNotEmpty)
      IconButton(
        onPressed: () => query = '',
        icon: const Icon(Icons.clear),
      ),
  ];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) =>
      _results(context);
  @override
  Widget buildSuggestions(BuildContext context) =>
      _results(context);

  Widget _results(BuildContext context) {
    final q = query.trim().toLowerCase();
    final items = q.isEmpty
        ? all
        : all.where((a) {
            final title = a.title.toLowerCase();
            final desc = a.description.toLowerCase();
            final genres = a.genres.join(' ').toLowerCase();
            return title.contains(q) || desc.contains(q) || genres.contains(q);
          }).toList();
    // sort by relevance: title matches first, then genre matches, then description
    if (q.isNotEmpty) {
      items.sort((a, b) {
        int score(Anime x) {
          final t = x.title.toLowerCase();
          final d = x.description.toLowerCase();
          final g = x.genres.join(' ').toLowerCase();
          if (t.contains(q)) return 100;
          if (g.contains(q)) return 50;
          if (d.contains(q)) return 10;
          return 0;
        }
        return score(b).compareTo(score(a));
      });
    }
    if (items.isEmpty)
      return Center(
        child: Text(AppLocalizations.of(context).translate('no_results')),
      );
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1),
      itemBuilder: (context, i) {
        final a = items[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(
              a.posterUrl,
            ),
          ),
          title: Text(a.title),
          subtitle: Text(a.genres.join(' · ')),
          onTap: () {
            close(context, a);
            Navigator.pushNamed(
              context,
              DetailsScreen.route,
              arguments: a,
            );
          },
        );
      },
    );
  }
}
