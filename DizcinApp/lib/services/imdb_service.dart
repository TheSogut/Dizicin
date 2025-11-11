import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ImdbService {
  static Future<Map<String, dynamic>?> fetchRating(String imdbId) async {
    final url = Uri.parse("https://api.imdbapi.dev/titles/$imdbId");

    final res = await http.get(url);
    debugPrint(imdbId);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data["rating"] != null) {
        return {
          "rating": data["rating"]["aggregateRating"],
          "votes": data["rating"]["voteCount"],
        };
      }
    }
    return null;
  }
}
