import 'dart:convert';
import 'package:dizicin_new/services/api_service.dart';

Future<List<String>> fetchGenres({int? seriesId, int? movieId}) async {
  String endpoint;

  if (seriesId != null) {
    endpoint = "genre/series/$seriesId";
  } else if (movieId != null) {
    endpoint = "genre/movie/$movieId";
  } else {
    throw ArgumentError(
      "seriesId veya movieId parametrelerinden en az biri verilmelidir.",
    );
  }

  final res = await ApiService.get(endpoint, withAuth: true);

  if (res.statusCode == 200) {
    final List<dynamic> data = jsonDecode(res.body);
    return data.map((g) => g['name']?.toString() ?? "-").toList();
  } else {
    throw Exception("Türler alınamadı (Status: ${res.statusCode})");
  }
}
