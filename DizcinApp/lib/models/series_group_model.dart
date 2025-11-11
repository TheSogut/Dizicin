import 'package:dizicin_new/models/series_model.dart';

class SeriesGroupModel {
  final String status; // "İzledikleri"
  final int statusId; // 1,2,3,4
  final List<SeriesModel> items;

  SeriesGroupModel({
    required this.status,
    required this.statusId,
    required this.items,
  });

  factory SeriesGroupModel.fromJson(Map<String, dynamic> json) {
    final list =
        (json['items'] as List<dynamic>? ?? [])
            .map((e) => SeriesModel.fromJson(e as Map<String, dynamic>))
            .toList();
    return SeriesGroupModel(
      status: json['status'] as String? ?? '',
      statusId: json['statusId'] as int? ?? 0,
      items: list,
    );
  }
}
