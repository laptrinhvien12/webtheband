import 'package:flutter/material.dart';
import '../services/library_service.dart';
import '../models/anime.dart';
import '../data/anime_repository.dart';
// genres mapping is handled by AppLocalizations.genre()
import '../l10n/app_localizations.dart';

class UserActivityScreen extends StatelessWidget {
  static const route = '/activity';
  const UserActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).translate('activity_title')),
      ),
      body: FutureBuilder<List<Anime>>(
        future: AnimeRepository.loadAnimes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          final animes = snapshot.data ?? [];
          final animeMap = {for (var a in animes) a.id: a};

          // Lấy số lượng anime đã xem và yêu thích
          final watchedCount = library.historyEntries.map((e) => e.id).toSet().length;
          final favoriteCount = library.favorites.length;

          // Thống kê thể loại xem nhiều nhất
          final genreCount = <String, int>{};
          for (var entry in library.historyEntries) {
            final anime = animeMap[entry.id];
            if (anime != null) {
              for (var genre in anime.genres) {
                genreCount[genre] = (genreCount[genre] ?? 0) + 1;
              }
            }
          }

          // Sắp xếp thể loại theo số lần xem
          final sortedGenres = genreCount.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatCard(
                icon: Icons.movie,
                title: AppLocalizations.of(context).translate('total_watched'),
                value: watchedCount.toString(),
              ),
              const SizedBox(height: 16),
              _StatCard(
                icon: Icons.favorite,
                title: AppLocalizations.of(context).translate('total_favorites'),
                value: favoriteCount.toString(),
              ),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context).translate('top_genres'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...sortedGenres.take(5).map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _GenreStatRow(
                  genre: e.key,
                  count: e.value,
                  total: library.historyEntries.length,
                ),
              )),
              if (sortedGenres.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      AppLocalizations.of(context).translate('no_watched'),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreStatRow extends StatelessWidget {
  final String genre;
  final int count;
  final int total;

  const _GenreStatRow({
    required this.genre,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total > 0 ? (count * 100 / total).toStringAsFixed(1) : '0';
    
        return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(AppLocalizations.of(context).genre(genre)),
        ),
        Expanded(
          flex: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: total > 0 ? count / total : 0,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                // show count and percent — numbers are universal; rest localized
                '$count • $percent%',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}