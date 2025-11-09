import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/anime.dart';
import '../services/library_service.dart';
import '../services/review_service.dart';
import '../services/auth_service.dart';
import '../l10n/app_localizations.dart';
import 'player_screen.dart';

class DetailsScreen extends StatefulWidget {
  static const String route = '/details';
  final Anime anime;
  const DetailsScreen({
    super.key,
    required this.anime,
  });

  @override
  State<DetailsScreen> createState() =>
      _DetailsScreenState();
}

class _DetailsScreenState
    extends State<DetailsScreen> {
  String _formatTs(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    final now = DateTime.now();
    final d = now.difference(dt);
    if (d.inMinutes < 1) return 'Vừa xong';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')}/${dt.year}';
  }

  @override
  void initState() {
    super.initState();
    // ghi lịch sử khi mở
    WidgetsBinding.instance.addPostFrameCallback((
      _,
    ) {
      library.addToHistory(widget.anime.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anime;

    return AnimatedBuilder(
      animation: library,
      builder: (context, _) {
        final isFav = library.isFavorite(a.id);
        final isOff = library.isDownloaded(a.id);
        final avg = reviewService.averageRating(a.id);
        final reviews = reviewService.reviewsForAnime(a.id);
        final userEmail = auth.user?.email;

        return Scaffold(
          appBar: AppBar(
            title: Text(a.title),
            actions: [
              IconButton(
                tooltip: isFav
                    ? AppLocalizations.of(
                        context,
                      ).translate(
                        'remove_favorite',
                      )
                    : AppLocalizations.of(
                        context,
                      ).translate('add_favorite'),
                icon: Icon(
                  isFav
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                onPressed: () =>
                    library.toggleFavorite(a.id),
              ),
            ],
          ),
          floatingActionButton:
              FloatingActionButton.extended(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    PlayerScreen.route,
                    arguments: a,
                  );
                },
                icon: const Icon(
                  Icons.play_arrow,
                ),
                label: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('watch_trailer'),
                ),
              ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Hero(
                      tag: a.id,
                      child: CachedNetworkImage(
                        imageUrl: a.posterUrl,
                        width: 120,
                        height: 170,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => const SizedBox(
                          width: 120,
                          height: 170,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => const SizedBox(
                          width: 120,
                          height: 170,
                          child: Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          a.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight:
                                    FontWeight
                                        .w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: -6,
                          children: [
                            for (final g
                                in a.genres)
                              Chip(
                                label: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).genre(g),
                                ),
                                visualDensity:
                                    VisualDensity
                                        .compact,
                              ),
                          ],
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Row(
                          children: [
                            FilledButton.icon(
                              onPressed: () => library
                                  .toggleFavorite(
                                    a.id,
                                  ),
                              icon: Icon(
                                isFav
                                    ? Icons
                                          .favorite
                                    : Icons
                                          .favorite_border,
                              ),
                              label: Text(
                                isFav
                                    ? AppLocalizations.of(
                                        context,
                                      ).translate(
                                        'favorited_label',
                                      )
                                    : AppLocalizations.of(
                                        context,
                                      ).translate(
                                        'favorite_label',
                                      ),
                              ),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            OutlinedButton.icon(
                              onPressed: () =>
                                  isOff
                                  ? library
                                        .removeDownload(
                                          a.id,
                                        )
                                  : library
                                        .addDownload(
                                          a.id,
                                        ),
                              icon: Icon(
                                isOff
                                    ? Icons
                                          .download_done
                                    : Icons
                                          .download_for_offline_outlined,
                              ),
                              label: Text(
                                isOff
                                    ? AppLocalizations.of(
                                        context,
                                      ).translate(
                                        'remove_offline',
                                      )
                                    : AppLocalizations.of(
                                        context,
                                      ).translate(
                                        'download_offline',
                                      ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: library.isInWatchlist(a.id) ? 'Remove from watchlist' : 'Add to watchlist',
                              icon: Icon(library.isInWatchlist(a.id) ? Icons.bookmark : Icons.bookmark_border),
                              onPressed: () => library.toggleWatchlist(a.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Ratings & reviews
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ratings & Reviews', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  // stars
                                  for (var i = 1; i <= 5; i++)
                                    Icon(
                                      i <= avg.round() ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                      size: 18,
                                    ),
                                  const SizedBox(width: 8),
                                  Text(avg > 0 ? avg.toStringAsFixed(1) : '—'),
                                  const SizedBox(width: 6),
                                  Text('(${reviews.length})', style: TextStyle(color: Colors.grey[600])),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // user submit
                      if (userEmail != null) _ReviewForm(animeId: a.id, existing: reviewService.userReview(a.id, userEmail)),
                      if (userEmail == null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text('Đăng nhập để gửi đánh giá và bình luận.'),
                        ),
                      const SizedBox(height: 8),
                      // list reviews
                      ...reviews.map((r) => ListTile(
                            dense: true,
                            leading: CircleAvatar(child: Text(r.userEmail.isNotEmpty ? r.userEmail[0].toUpperCase() : '?')),
                            title: Row(children: [Text(r.userEmail), const SizedBox(width: 8), for (var i=0;i<r.rating;i++) Icon(Icons.star, size:14, color: Colors.amber)]),
                            subtitle: Text(r.comment),
                            trailing: Text(_formatTs(r.ts)),
                          )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(
                  context,
                ).translate('overview'),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(a.description),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(
                      context,
                      PlayerScreen.route,
                      arguments: a,
                    ),
                icon: const Icon(
                  Icons.play_circle_outline,
                ),
                label: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('play_trailer'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewForm extends StatefulWidget {
  final String animeId;
  final dynamic existing; // Review?
  const _ReviewForm({required this.animeId, this.existing});

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  int _rating = 5;
  late TextEditingController _ctrl;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing as dynamic;
    _rating = ex?.rating ?? 5;
    _ctrl = TextEditingController(text: ex?.comment ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await reviewService.addOrUpdateReview(widget.animeId, _rating, _ctrl.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cảm ơn đánh giá của bạn.')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('Your rating:'),
            const SizedBox(width: 8),
            for (var i = 1; i <= 5; i++)
              IconButton(
                icon: Icon(i <= _rating ? Icons.star : Icons.star_border, color: Colors.amber),
                onPressed: () => setState(() => _rating = i),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _ctrl,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Viết bình luận (tuỳ chọn)'),
          maxLines: 3,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Gửi'),
          ),
        ),
      ],
    );
  }
}
