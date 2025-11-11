import 'package:dizicin_new/screens/actor_profile_screen.dart';
import 'package:dizicin_new/screens/producer_profile_screen.dart';
import 'package:dizicin_new/screens/staff_profile_screen.dart';
import 'package:dizicin_new/services/award_service.dart';
import 'package:dizicin_new/services/genre_service.dart';
import 'package:dizicin_new/widgets/seriesProfile/buildGenres.dart';
import 'package:dizicin_new/widgets/seriesProfile/buildHorizontalList.dart';
import 'package:dizicin_new/widgets/shared/buildRewards.dart';
import 'package:flutter/material.dart';

Widget buildAbout(BuildContext context, int movieId) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Oyuncular
      buildHorizontalList(
        title: "Oyuncular",
        apiUrl: "actor/movie/$movieId/actors",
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
        apiUrl: "movies/$movieId/staff",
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
        future: fetchGenres(movieId: movieId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return buildGenres(snapshot.data!);
        },
      ),

      // Yapım Şirketi
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: buildHorizontalList(
              title: "Yapım Şirketi",
              apiUrl: "movies/$movieId/company",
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
        future: fetchAwards(movieId: movieId),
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
