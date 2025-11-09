import 'package:flutter/material.dart';
import '../data/anime_repository.dart';
import '../models/anime.dart';

import 'admin_users_tab.dart';

class AdminMoviesScreen extends StatefulWidget {
  const AdminMoviesScreen({super.key});

  @override
  State<AdminMoviesScreen> createState() => _AdminMoviesScreenState();
}

class _AdminMoviesScreenState extends State<AdminMoviesScreen> with SingleTickerProviderStateMixin {
  late Future<List<Anime>> _future;
  final List<Anime> _animes = [];
  final List<Anime> _filteredAnimes = [];
  final TextEditingController _searchCtrl = TextEditingController();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
    _searchCtrl.addListener(_onSearchChanged);
    // Listen for changes to refresh the list
    AnimeRepository.changeNotifier.addListener(() {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    AnimeRepository.changeNotifier.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    _future = AnimeRepository.loadAnimes();
    final list = await _future;
    if (!mounted) return;
    setState(() {
      _animes.clear();
      _animes.addAll(list);
      // initialize filtered view
      _applyFilter(_searchCtrl.text);
    });
  }

  void _onSearchChanged() {
    if (!mounted) return;
    setState(() => _applyFilter(_searchCtrl.text));
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    _filteredAnimes.clear();
    if (q.isEmpty) {
      _filteredAnimes.addAll(_animes);
      return;
    }
    for (final a in _animes) {
  final title = a.title.toLowerCase();
  final desc = a.description.toLowerCase();
      final genres = a.genres.join(' ').toLowerCase();
      if (title.contains(q) || desc.contains(q) || genres.contains(q)) {
        _filteredAnimes.add(a);
      }
    }
  }

  void _addAnime() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final posterCtrl = TextEditingController();
    final trailerCtrl = TextEditingController();
    final genresCtrl = TextEditingController();
    
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thêm anime'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
              ),
              TextField(
                controller: posterCtrl,
                decoration: const InputDecoration(labelText: 'Poster URL'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 3,
              ),
              TextField(
                controller: genresCtrl,
                decoration: const InputDecoration(
                  labelText: 'Genres (phân tách bởi dấu phẩy)',
                  hintText: 'action, adventure, fantasy',
                ),
              ),
              TextField(
                controller: trailerCtrl,
                decoration: const InputDecoration(labelText: 'Trailer URL'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Thêm'),
          ),
        ],
      ),
    );

    if (res == true && mounted) {
      final newAnime = Anime(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleCtrl.text,
        posterUrl: posterCtrl.text.isNotEmpty
            ? posterCtrl.text
            : 'https://via.placeholder.com/300x450.png?text=Không+có+ảnh',
        description: descCtrl.text,
        genres: genresCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        trailerUrl: trailerCtrl.text,
      );
      await AnimeRepository.addOrUpdateAnime(newAnime);
      await _load();
    }
  }

  void _editAnime(int index) async {
    final a = _animes[index];
    final titleCtrl = TextEditingController(text: a.title);
    final descCtrl = TextEditingController(text: a.description);
    final posterCtrl = TextEditingController(text: a.posterUrl);
    final genresCtrl = TextEditingController(text: a.genres.join(', '));
    final trailerCtrl = TextEditingController(text: a.trailerUrl);
    
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sửa anime'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
              ),
              TextField(
                controller: posterCtrl,
                decoration: const InputDecoration(labelText: 'Poster URL'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 3,
              ),
              TextField(
                controller: genresCtrl,
                decoration: const InputDecoration(
                  labelText: 'Genres (phân tách bởi dấu phẩy)',
                  hintText: 'action, adventure, fantasy',
                ),
              ),
              TextField(
                controller: trailerCtrl,
                decoration: const InputDecoration(labelText: 'Trailer URL'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (res == true && mounted) {
      final updated = Anime(
        id: a.id,
        title: titleCtrl.text,
        posterUrl: posterCtrl.text.isNotEmpty
            ? posterCtrl.text
            : 'https://via.placeholder.com/300x450.png?text=Không+có+ảnh',
        description: descCtrl.text,
        genres: genresCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        trailerUrl: trailerCtrl.text,
        country: a.country,
        language: a.language,
      );
      await AnimeRepository.addOrUpdateAnime(updated);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý và Phim'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Phim'),
            Tab(text: 'Người dùng'),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 0 ? FloatingActionButton(
        onPressed: _addAnime,
        child: const Icon(Icons.add),
      ) : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab quản lý anime
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tiêu đề, thể loại hoặc mô tả...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => _searchCtrl.clear(),
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredAnimes.length,
                  itemBuilder: (context, index) {
                    final anime = _filteredAnimes[index];
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    anime.posterUrl,
                    width: 50,
                    height: 75,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 50,
                      height: 75,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                title: Text(anime.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (anime.genres.isNotEmpty)
                      Text(
                        anime.genres.join(', '),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editAnime(index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Xác nhận'),
                            content: const Text('Xóa phim này?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Hủy'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Xóa'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await AnimeRepository.deleteAnime(anime.id);
                          await _load();
                        }
                      },
                    ),
                  ],
                ),
              );
            },
                ),
              ),
            ],
          ),
          // Tab quản lý người dùng
          AdminUsersTab(),
        ],
      ),
    );
  }
}
