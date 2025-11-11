import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dizicin_new/models/genre_content_model.dart';
import 'package:dizicin_new/services/api_service.dart';

class GenreDetailScreen extends StatelessWidget {
  final String genreName;
  final String type; // "series" veya "movies"

  const GenreDetailScreen({
    super.key,
    required this.genreName,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(genreName), backgroundColor: Colors.black),
      body: FutureBuilder(
        future: ApiService.get(
          "genrecontent/$type?genre=$genreName",
          withAuth: true,
        ).then((res) {
          if (res.statusCode == 200) {
            final decoded = jsonDecode(res.body) as List<dynamic>;
            return GenreContentModel.fromList(decoded);
          }
          return <GenreContentModel>[];
        }),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final genres = snapshot.data!;
          if (genres.isEmpty || genres.first.items.isEmpty) {
            return const Center(
              child: Text(
                "Bu türde içerik bulunamadı",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final items = genres.first.items;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final imageProvider =
                  item.poster != null && item.poster!.isNotEmpty
                      ? MemoryImage(base64Decode(item.poster!))
                      : const AssetImage("assets/images/poster_sample.jpg")
                          as ImageProvider;

              // Tarih formatı
              String dateText = "";
              if (item.type == "Dizi") {
                final start =
                    item.startDate != null ? "${item.startDate!.year}" : "?";
                final end =
                    item.endDate != null
                        ? "${item.endDate!.year}"
                        : "Devam Ediyor";
                dateText = "$start - $end";
              } else if (item.type == "Film") {
                dateText =
                    item.releaseDate != null
                        ? "${item.releaseDate!.year}"
                        : "?";
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Poster
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image(
                        image: imageProvider,
                        width: 100,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Bilgiler
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dateText,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
