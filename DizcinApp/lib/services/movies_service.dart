import 'dart:convert';
import 'package:dizicin_new/models/series_group_model.dart';
import 'package:dizicin_new/models/series_model.dart';
import 'package:dizicin_new/services/api_service.dart';

class MovieService {
  /// Kullanıcının filmlerini getirir (opsiyonel olarak statusId veya statusName ile filtrelenebilir)
  Future<List<SeriesModel>> getUserFilms({
    required int userId,
    int? statusId,
    String? statusName,
  }) async {
    final params = <String, String>{};
    if (statusId != null) params['status'] = statusId.toString();
    if (statusName != null) params['status'] = statusName;

    final res = await ApiService.get(
      "user/$userId/films",
      queryParams: params.isEmpty ? null : params,
      withAuth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Series fetch failed: ${res.statusCode}');
    }

    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => SeriesModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Kullanıcının filmlerini gruplu şekilde getirir
  Future<List<SeriesGroupModel>> getUserFilmsGrouped(int userId) async {
    final res = await ApiService.get(
      "user/$userId/films/grouped",
      withAuth: true,
    );

    if (res.statusCode != 200) {
      throw Exception('Grouped series fetch failed: ${res.statusCode}');
    }

    final data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => SeriesGroupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
