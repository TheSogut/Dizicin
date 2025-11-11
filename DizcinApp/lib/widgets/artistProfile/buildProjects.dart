import 'package:dizicin_new/screens/movie_profile_screen.dart';
import 'package:dizicin_new/screens/serie_profile_screen.dart';
import 'package:dizicin_new/widgets/seriesProfile/buildHorizontalList.dart';
import 'package:flutter/material.dart';

Widget buildProjects(
  BuildContext context, {
  int? actorId,
  int? staffId,
  int? channelId,
  int? companyId,
}) {
  String endpoint = '';
  String endpoint2 = '';

  if (actorId != null) {
    endpoint = "actor/$actorId/series";
    endpoint2 = "actor/$actorId/movies";
  } else if (staffId != null) {
    endpoint = "staff/$staffId/series";
    endpoint2 = "staff/$staffId/movies";
  } else if (channelId != null) {
    endpoint = "channel/$channelId/series";
  } else if (companyId != null) {
    endpoint = "channel/company/$companyId/series";
    endpoint2 = "channel/company/$companyId/movies";
  }

  // ApiService.baseUrl ile tam URL oluştur
  final fullUrl = "$endpoint";
  final fullUrl2 = "$endpoint2";

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      buildHorizontalList(
        title: "Diziler",
        apiUrl: fullUrl, // Tam URL
        context: context,
        onItemTap: (serie) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SeriesDetailScreen(seriesId: serie.id),
            ),
          );
        },
      ),
      buildHorizontalList(
        title: "Filmler",
        apiUrl: fullUrl2, // Tam URL
        context: context,
        onItemTap: (movie) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MovieDetailScreen(movieId: movie.id),
            ),
          );
        },
      ),
    ],
  );
}
