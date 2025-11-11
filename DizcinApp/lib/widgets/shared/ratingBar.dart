import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import 'dart:convert';

Future<int?> fetchMyRating({int? movieId, int? serieId}) async {
  String url =
      movieId != null
          ? "movie/$movieId/my-rating"
          : serieId != null
          ? "series/$serieId/my-rating"
          : "";

  final res = await ApiService.get(url, withAuth: true);
  if (res.statusCode == 200 && res.body.isNotEmpty) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is int) {
        return decoded;
      } else if (decoded is String) {
        return int.tryParse(decoded);
      } else if (decoded is Map && decoded['rating'] != null) {
        return decoded['rating'] as int;
      }
    } catch (e) {
      debugPrint("Parse hatası: $e");
    }
  }
  return null;
}

void showRatingDialog(
  BuildContext context, {
  int? movieId,
  int? serieId,
  VoidCallback? onRated,
}) async {
  // Önce mevcut puanı çek
  final myRating = await fetchMyRating(movieId: movieId, serieId: serieId);
  double selectedRating = (myRating ?? 5).toDouble();

  String url =
      movieId != null
          ? "movie/$movieId/rate"
          : serieId != null
          ? "series/$serieId/rate"
          : "";

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.black,
        title: const Text("Puan Ver", style: TextStyle(color: Colors.white)),
        content: RatingBar.builder(
          initialRating: selectedRating,
          minRating: 1,
          maxRating: 10,
          direction: Axis.horizontal,
          allowHalfRating: false,
          itemCount: 10,
          itemPadding: const EdgeInsets.symmetric(horizontal: 2.0),
          itemBuilder:
              (context, _) => const Icon(Icons.star, color: Colors.amber),
          onRatingUpdate: (rating) {
            selectedRating = rating;
          },
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiService.post(url, {
                "rating": selectedRating.toInt(),
              }, withAuth: true);
              Navigator.pop(context);
              if (onRated != null)
                onRated(); // 🔹 Puan verildikten sonra callback
            },
            child: const Text("Kaydet", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
}
