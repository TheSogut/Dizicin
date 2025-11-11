import 'dart:convert';
import 'package:dizicin_new/services/api_service.dart';

Future<List<Map<String, String>>> fetchAwards({
  int? seriesId,
  int? actorId,
  int? staffId,
  int? movieId,
}) async {
  String endpoint;

  if (actorId != null) {
    endpoint = "actor/$actorId/awards";
  } else if (seriesId != null) {
    endpoint = "series/$seriesId/awards";
  } else if (staffId != null) {
    endpoint = "staff/$staffId/awards";
  } else if (movieId != null) {
    endpoint = "movies/$movieId/awards";
  } else {
    throw ArgumentError(
      "seriesId, actorId, staffId veya movieId parametrelerinden en az biri verilmelidir.",
    );
  }

  // Token otomatik eklenecek
  final res = await ApiService.get(endpoint, withAuth: true);

  if (res.statusCode == 200) {
    final List<dynamic> data = jsonDecode(res.body);
    return data.map<Map<String, String>>((award) {
      final date = DateTime.tryParse(award['awardDate']?.toString() ?? '');
      return {
        "name": award['awardName']?.toString() ?? "-",
        "year": date != null ? date.year.toString() : "-",
      };
    }).toList();
  } else {
    throw Exception("Ödüller alınamadı (Status: ${res.statusCode})");
  }
}
