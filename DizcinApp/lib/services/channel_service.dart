import 'dart:convert';
import 'package:dizicin_new/models/channel_model.dart';
import 'package:dizicin_new/services/api_service.dart';

Future<ChannelDetail> fetchChannelDetail(int channelId) async {

  final response = await ApiService.get("channel/$channelId", withAuth: true);

  if (response.statusCode == 200) {
    return ChannelDetail.fromJson(jsonDecode(response.body));
  } else {
    throw Exception("Kanal bilgisi alınamadı");
  }
}