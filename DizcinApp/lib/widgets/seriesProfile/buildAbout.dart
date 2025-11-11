import 'package:dizicin_new/screens/actor_profile_screen.dart';
import 'package:dizicin_new/screens/channel_profile_screen.dart';
import 'package:dizicin_new/screens/producer_profile_screen.dart';
import 'package:dizicin_new/screens/staff_profile_screen.dart';
import 'package:dizicin_new/services/award_service.dart';
import 'package:dizicin_new/services/genre_service.dart';
import 'package:dizicin_new/widgets/seriesProfile/buildGenres.dart';
import 'package:dizicin_new/widgets/seriesProfile/buildHorizontalList.dart';
import 'package:dizicin_new/widgets/shared/buildRewards.dart';
import 'package:flutter/material.dart';

Widget buildAbout(BuildContext context, int seriesId) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Oyuncular
      buildHorizontalList(
        title: "Oyuncular",
        apiUrl: "actor/series/$seriesId/actors",
        context: context,
        onItemTap: (person) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActorDetailScreen(actorId: person.id),
            ),
          );
        },
      ),

      // Dizi Ekibi
      buildHorizontalList(
        title: "Dizi Ekibi",
        apiUrl: "series/$seriesId/staff",
        context: context,
        onItemTap: (person) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StaffProfileScreen(staffId: person.id),
            ),
          );
        },
      ),

      // Türler
      FutureBuilder<List<String>>(
        future: fetchGenres(seriesId: seriesId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return buildGenres(snapshot.data!);
        },
      ),

      // Kanal ve Yapım Şirketi
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: buildHorizontalList(
              title: "Kanal",
              apiUrl: "series/$seriesId/channel",
              context: context,
              onItemTap: (person) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChannelDetailScreen(channelId: person.id),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: buildHorizontalList(
              title: "Yapım Şirketi",
              apiUrl: "series/$seriesId/company",
              context: context,
              onItemTap: (person) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProducerProfileScreen(companyId: person.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Ödüller
      FutureBuilder<List<Map<String, String>>>(
        future: fetchAwards(seriesId: seriesId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Ödül verisi alınamadı: ${snapshot.error}",
                style: const TextStyle(color: Colors.white70),
              ),
            );
          }
          return buildAwards(snapshot.data ?? []);
        },
      ),
    ],
  );
}
