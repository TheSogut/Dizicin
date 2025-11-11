import 'dart:convert';
import 'package:dizicin_new/services/api_service.dart';

/// Belirli bir diziye ait reytingleri sezon bazında gruplar
Future<Map<String, List<Map<String, String>>>> fetchRatingsBySeries(
  int seriesId,
) async {
  final res = await ApiService.get("ratings/series/$seriesId", withAuth: true);

  if (res.statusCode == 200) {
    final List<dynamic> data = jsonDecode(res.body);

    final Map<String, List<Map<String, String>>> seasonRatings = {};
    for (var item in data) {
      final seasonName = "${item['seasonNumber']}. Sezon";
      seasonRatings.putIfAbsent(seasonName, () => []);
      seasonRatings[seasonName]!.add({
        "episode": "${item['episodeNumber']}. Bölüm",
        "total": item['total']?.toString() ?? "-",
        "ab": item['ab']?.toString() ?? "-",
        "abc1": item['abc1']?.toString() ?? "-",
      });
    }

    return seasonRatings;
  } else {
    throw Exception("Reytingler alınamadı (Status: ${res.statusCode})");
  }
}

/// Belirli bir tarihe ait reytingleri getirir
Future<List<Map<String, dynamic>>> fetchRatingsByDate(String date) async {
  final res = await ApiService.get("ratings/date/$date", withAuth: true);

  if (res.statusCode == 200) {
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  } else {
    throw Exception(
      "Tarihe göre reytingler alınamadı (Status: ${res.statusCode})",
    );
  }
}
