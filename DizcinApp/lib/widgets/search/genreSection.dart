import 'dart:convert';

import 'package:dizicin_new/models/genre_content_model.dart';
import 'package:flutter/material.dart';

Widget buildGenreSection({
  required String title,
  required Future<List<GenreContentModel>> future,
  required void Function(ContentItemModel item) onItemTap,
}) {
  return FutureBuilder<List<GenreContentModel>>(
    future: future,
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const CircularProgressIndicator();
      final genres = snapshot.data!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: genres.map((genre) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(genre.genre,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    TextButton(
                      onPressed: () {
                        // Tüm içerikleri göster
                      },
                      child: const Text("Tümünü Gör",
                          style: TextStyle(color: Colors.white70)),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: genre.items.length,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemBuilder: (context, index) {
                    final item = genre.items[index];
                    final imageProvider = item.poster != null
                        ? MemoryImage(base64Decode(item.poster!))
                        : const AssetImage("assets/images/poster_sample.jpg")
                            as ImageProvider;

                    return GestureDetector(
                      onTap: () => onItemTap(item),
                      child: Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 12),
                        child: Column(
                          children: [
                            Container(
                              height: 150,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              )
            ],
          );
        }).toList(),
      );
    },
  );
}
