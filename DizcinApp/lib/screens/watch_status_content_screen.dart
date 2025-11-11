import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dizicin_new/services/api_service.dart';

class WatchStatusContentScreen extends StatelessWidget {
  final int userId;
  final String type; // "series" veya "movies"
  final int statusId;
  final String statusName;

  const WatchStatusContentScreen({
    super.key,
    required this.userId,
    required this.type,
    required this.statusId,
    required this.statusName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(statusName)),
      body: FutureBuilder(
        future: ApiService.get(
          "watchstatus/$type?userId=$userId&statusId=$statusId",
          withAuth: true,
        ).then((res) {
          debugPrint(res.body);
          if (res.statusCode == 200) {
            final decoded = jsonDecode(res.body) as List<dynamic>;
            return decoded;
          }
          return <dynamic>[];
        }),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(
              child: Text(
                "Bu kategoride içerik bulunamadı",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final posterBase64 = item["poster"];
              final typeName = type == "series" ? "Dizi" : "Film";

              final imageProvider =
                  posterBase64 != null && posterBase64.isNotEmpty
                      ? MemoryImage(base64Decode(posterBase64))
                      : const AssetImage("assets/images/poster_sample.jpg")
                          as ImageProvider;

              // Tarih formatı
              String dateText = "";
              if (type == "series") {
                final start = item["startDate"] ?? "?";
                final end = item["endDate"] ?? "Devam Ediyor";
                dateText = "$start - $end";
              } else if (type == "movies") {
                dateText = item["releaseDate"] ?? "?";
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["title"],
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
