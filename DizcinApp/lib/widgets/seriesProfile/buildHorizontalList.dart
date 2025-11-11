import 'dart:convert';
import 'package:dizicin_new/models/person_model.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

Widget buildHorizontalList({
  required String title,
  required String apiUrl,
  required BuildContext context,
  required void Function(PersonModel person) onItemTap,
}) {
  return FutureBuilder<List<PersonModel>>(
    future: fetchPeople(apiUrl),
    builder: (context, snapshot) {
      // Yükleniyor
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const SizedBox();
      }

      // Hata veya null veri
      final people = snapshot.data ?? [];
      if (people.isEmpty) {
        // Eğer veri yoksa boş widget dön
        return const SizedBox.shrink();
      }

      // Veri varsa listeyi göster
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Antonio',
              ),
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: people.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (context, index) {
                final person = people[index];
                return GestureDetector(
                  onTap: () => onItemTap(person),
                  child: Container(
                    width: 120,
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image:
                                  (person.image != null &&
                                          person.image!.isNotEmpty)
                                      ? MemoryImage(base64Decode(person.image!))
                                      : const AssetImage(
                                            "assets/images/poster_sample.jpg",
                                          )
                                          as ImageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          person.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          person.role ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    },
  );
}

Future<List<PersonModel>> fetchPeople(String endpoint) async {
  try {
    final response = await ApiService.get(endpoint);

    if (response.statusCode == 200) {
      debugPrint(response.body);
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => PersonModel.fromJson(e)).toList();
    } else {
      // API yoksa veya hata varsa boş liste dön
      return [];
    }
  } catch (_) {
    // Exception varsa boş liste dön
    return [];
  }
}
