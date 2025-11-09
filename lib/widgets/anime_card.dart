import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/anime.dart';
import '../services/library_service.dart';
import '../services/auth_service.dart';

// A very colorful, youthful card for anime posters. The card picks a
// vibrant gradient based on the anime id so the grid looks playful and
// varied without changing data files.

class AnimeCard extends StatefulWidget {
  final Anime anime;
  final VoidCallback? onTap;

  const AnimeCard({
    super.key,
    required this.anime,
    this.onTap,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  double _scale = 1.0;

  void _setPressed(bool pressed) {
    setState(() => _scale = pressed ? 0.96 : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: library,
      builder: (context, _) {
        final isFav = library.isFavorite(widget.anime.id);
        return GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) {
            _setPressed(false);
            widget.onTap?.call();
          },
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: _scale,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  // poster image
                  AspectRatio(
                    aspectRatio: 0.62,
                    child: Hero(
                      tag: widget.anime.id,
                      child: CachedNetworkImage(
                        imageUrl: widget.anime.posterUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: Colors.grey.shade100,
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey.shade900,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image, color: Colors.white54),
                        ),
                      ),
                    ),
                  ),

                  // subtle dark-red overlay near bottom for readability
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [
                            Color(0xAA6B0000), // semi-transparent deep red
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // bottom strip for title (muted, white text)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.anime.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),

                  // favorite button (muted red background)
                  if (!(auth.user?.email == 'admin'))
                    Positioned(
                      top: 10,
                      right: 10,
                      child: InkWell(
                        onTap: () => library.toggleFavorite(widget.anime.id),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isFav ? const Color(0xFFB71C1C) : Colors.black45,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
