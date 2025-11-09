import 'package:flutter/material.dart';
import '../data/anime_repository.dart';
import '../data/genres.dart';
import '../models/anime.dart';
import '../widgets/anime_card.dart';
import 'details_screen.dart';
import '../l10n/app_localizations.dart';
import '../services/settings_service.dart';

class GenresScreen extends StatefulWidget {
  static const route = '/genres';

  /// Có thể truyền thể loại ban đầu (không bắt buộc)
  final String? initialGenre;

  const GenresScreen({
    super.key,
    this.initialGenre,
  });

  @override
  State<GenresScreen> createState() =>
      _GenresScreenState();
}

class _GenresScreenState
    extends State<GenresScreen> {
  late Future<List<Anime>> _future;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _future = AnimeRepository.loadAnimes();
    _selected = widget.initialGenre;
    // Lắng nghe sự thay đổi ngôn ngữ
    settings.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    // Khi ngôn ngữ thay đổi, cần rebuild lại toàn bộ UI
    setState(() {
      // Cập nhật lại tên thể loại đang chọn sang ngôn ngữ mới
      if (_selected != null) {
        final currentGenres = Genres.getCurrentGenres();
        final oldGenres = settings.localeCode == 'en' ? Genres.vietnameseGenres : Genres.englishGenres;
        // Tìm index của thể loại hiện tại trong danh sách cũ
        final index = oldGenres.indexOf(_selected!);
        if (index >= 0) {
          // Cập nhật thành tên thể loại trong ngôn ngữ mới
          _selected = currentGenres[index];
        }
      }
      // Force rebuild để cập nhật danh sách thể loại
      _future = AnimeRepository.loadAnimes();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Nếu bạn điều hướng bằng onGenerateRoute và truyền arguments là String
    // thì có thể lấy ở đây (ưu tiên constructor trước):
    final arg = ModalRoute.of(
      context,
    )?.settings.arguments;
    if (_selected == null && arg is String) {
      _selected = arg;
    }

    return FutureBuilder<List<Anime>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context).translate('genres')),
            ),
            body: Center(
              child: Text(
                'Lỗi tải dữ liệu: ${snap.error}',
              ),
            ),
          );
        }

        final all = snap.data ?? const <Anime>[];
        final genres = _uniqueGenres(all);

        // Nếu đã chọn -> hiển thị danh sách phim theo thể loại
        if (_selected != null) {
          final selectedGenre = _selected!;
          // Lấy index của thể loại được chọn
          final selectedIndex = Genres.getCurrentGenres().indexOf(selectedGenre);
          // Lấy danh sách thể loại ở cả hai ngôn ngữ
          final enGenres = Genres.englishGenres;
          final viGenres = Genres.vietnameseGenres;
          
          final filtered = all.where((a) {
            // Kiểm tra nếu anime có thể loại được chọn (ở cả 2 ngôn ngữ)
            return a.genres.any((g) {
              if (selectedIndex == 0) return true; // "All" hoặc "Tất cả"
              return g == enGenres[selectedIndex] || g == viGenres[selectedIndex];
            });
          }).toList();

          return Scaffold(
            appBar: AppBar(
              title: Text(
                "${AppLocalizations.of(context).translate('genres')}: $_selected (${filtered.length})",
              ),
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                ),
                onPressed: () => setState(
                  () => _selected = null,
                ),
              ),
            ),
            body: Padding(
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
          );
        }

        // Mặc định: hiển thị lưới thể loại
        final isDark =
            Theme.of(context).brightness ==
            Brightness.dark;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).translate('genres')),
          ),
          body: Padding(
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
                  onTap: () => setState(
                    () => _selected = g,
                  ),
                  borderRadius:
                      BorderRadius.circular(12),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(
                            12,
                          ),
                      color: isDark
                          ? Colors.white
                                .withOpacity(0.08)
                          : Colors.black,
                      border: Border.all(
                        color: isDark
                            ? Colors.white24
                            : Colors.black87,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        g,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight:
                              FontWeight.w600,
                        ),
                        textAlign:
                            TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  List<String> _uniqueGenres(List<Anime> all) {
    // Get genres based on current locale
    return Genres.getCurrentGenres();
  }
}
