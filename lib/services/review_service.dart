import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class Review {
  final String id; // composite id: animeId|userEmail
  final String animeId;
  final String userEmail;
  final int rating; // 1..5
  final String comment;
  final int ts;

  Review({
    required this.id,
    required this.animeId,
    required this.userEmail,
    required this.rating,
    required this.comment,
    required this.ts,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'animeId': animeId,
        'userEmail': userEmail,
        'rating': rating,
        'comment': comment,
        'ts': ts,
      };

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        id: j['id'] as String,
        animeId: j['animeId'] as String,
        userEmail: j['userEmail'] as String,
        rating: (j['rating'] as num).toInt(),
        comment: j['comment'] as String,
        ts: (j['ts'] as num).toInt(),
      );
}

class ReviewService extends ChangeNotifier {
  static final ReviewService _inst = ReviewService._internal();
  factory ReviewService() => _inst;

  ReviewService._internal();

  final List<Review> _reviews = [];

  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('reviews') ?? '';
    _reviews.clear();
    if (raw.isNotEmpty) {
      try {
        final arr = jsonDecode(raw) as List<dynamic>;
        for (final e in arr) {
          _reviews.add(Review.fromJson(e as Map<String, dynamic>));
        }
      } catch (_) {
        // ignore malformed
      }
    }
    notifyListeners();
  }

  List<Review> reviewsForAnime(String animeId) {
    final out = _reviews.where((r) => r.animeId == animeId).toList();
    out.sort((a, b) => b.ts.compareTo(a.ts));
    return out;
  }

  double averageRating(String animeId) {
    final list = _reviews.where((r) => r.animeId == animeId).toList();
    if (list.isEmpty) return 0.0;
    final sum = list.fold<int>(0, (p, e) => p + e.rating);
    return sum / list.length;
  }

  Review? userReview(String animeId, String userEmail) {
    try {
      return _reviews.firstWhere((r) => r.animeId == animeId && r.userEmail == userEmail);
    } catch (_) {
      return null;
    }
  }

  Future<void> addOrUpdateReview(String animeId, int rating, String comment) async {
    final email = auth.user?.email ?? 'guest';
    final key = '$animeId|$email';
    final now = DateTime.now().millisecondsSinceEpoch;
    final existingIndex = _reviews.indexWhere((r) => r.id == key);
    if (existingIndex >= 0) {
      _reviews[existingIndex] = Review(
        id: key,
        animeId: animeId,
        userEmail: email,
        rating: rating,
        comment: comment,
        ts: now,
      );
    } else {
      _reviews.add(Review(
        id: key,
        animeId: animeId,
        userEmail: email,
        rating: rating,
        comment: comment,
        ts: now,
      ));
    }
    await _save();
    notifyListeners();
  }

  Future<void> deleteReview(String id) async {
    _reviews.removeWhere((r) => r.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    final arr = _reviews.map((r) => r.toJson()).toList();
    await sp.setString('reviews', jsonEncode(arr));
  }
}

final reviewService = ReviewService();
