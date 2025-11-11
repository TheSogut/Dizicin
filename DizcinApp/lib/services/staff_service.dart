import 'dart:convert';
import 'package:dizicin_new/models/staff_model.dart';
import 'package:dizicin_new/services/api_service.dart';

Future<StaffDetail> fetchStaffDetail(int staffId) async {
  // Token otomatik eklenecek
  final res = await ApiService.get("staff/$staffId", withAuth: true);

  if (res.statusCode == 200) {
    return StaffDetail.fromJson(jsonDecode(res.body));
  } else {
    throw Exception("Personel detayları alınamadı (Status: ${res.statusCode})");
  }
}
