import 'dart:convert';
import 'package:dizicin_new/models/actor_model.dart';
import 'package:dizicin_new/services/api_service.dart';

Future<ActorDetail> fetchActorDetail(int actorId) async {
  // withAuth: true → token otomatik eklenecek
  final res = await ApiService.get("actor/$actorId", withAuth: true);

  if (res.statusCode == 200) {
    return ActorDetail.fromJson(jsonDecode(res.body));
  } else {
    throw Exception("Oyuncu detayları alınamadı: ${res.statusCode}");
  }
}