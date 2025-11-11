import 'dart:convert';
import 'package:dizicin_new/models/series_detail.dart';
import 'package:dizicin_new/services/api_service.dart';

class SeriesService {
  /// ID'ye göre dizi detayını getirir
  Future<SeriesDetail> fetchSeriesById(int id) async {
    // Token otomatik eklenecek
    final res = await ApiService.get("series/$id", withAuth: true);

    if (res.statusCode == 200) {
      return SeriesDetail.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Dizi detayları alınamadı (Status: ${res.statusCode})");
    }
  }
}
