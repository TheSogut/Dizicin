import 'dart:convert';
import 'package:dizicin_new/models/series_detail.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/imdb_service.dart';
import 'package:dizicin_new/services/seriesrating_service.dart';
import 'package:dizicin_new/widgets/news/news_feed.dart';
import 'package:dizicin_new/widgets/shared/notificationButton.dart';
import 'package:dizicin_new/widgets/shared/ratingBar.dart';
import 'package:dizicin_new/widgets/shared/watchStatusButon.dart';
import 'package:flutter/material.dart';
import '../widgets/seriesProfile/buildAbout.dart';
import '../widgets/shared/buildPosts.dart';
import '../widgets/seriesProfile/buildRatingBox.dart';
import '../widgets/shared/buildRatings.dart';
import '../widgets/seriesProfile/buildStatsBox.dart';

class SeriesDetailScreen extends StatefulWidget {
  final int seriesId;

  const SeriesDetailScreen({super.key, required this.seriesId});

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  String selectedTab = "posts";
  late Future<SeriesDetail> futureSeries;
  String? currentStatus;

  @override
  void initState() {
    super.initState();
    futureSeries = fetchSeriesDetail(widget.seriesId);
    _loadWatchStatus();
  }

  Future<void> _loadWatchStatus() async {
    final status = await fetchWatchStatus(widget.seriesId);
    setState(() {
      currentStatus = status;
    });
  }

  Future<SeriesDetail> fetchSeriesDetail(int id) async {
    final res = await ApiService.get("series/$id", withAuth: true);
    if (res.statusCode == 200) {
      return SeriesDetail.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Dizi bilgisi alınamadı (Status: ${res.statusCode})");
    }
  }

  Future<String?> fetchWatchStatus(int seriesId) async {
    try {
      final res = await ApiService.get(
        "series/$seriesId/watch-status",
        withAuth: true,
      );
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body);

        if (decoded is Map<String, dynamic>) {
          return decoded["statusName"] as String?;
        } else if (decoded is String) {
          // Backend düz string dönerse
          return decoded;
        }
      }
      return null;
    } catch (e) {
      debugPrint("Durum çekme hatası: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>> fetchRatingSummary(int serieId) async {
    final res = await ApiService.get("series/$serieId/rating-summary");
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return {"average": 0, "totalVotes": 0};
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SeriesDetail>(
      future: futureSeries,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                "Hata: ${snapshot.error}",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final series = snapshot.data!;
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              series.title,
              style: const TextStyle(color: Colors.white, fontFamily: 'Oswald'),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              series.coverPhoto != null
                                  ? MemoryImage(
                                    base64Decode(series.coverPhoto!),
                                  )
                                  : const AssetImage(
                                        "assets/images/post_sample.jpg",
                                      )
                                      as ImageProvider,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      bottom: -60,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image(
                          image:
                              series.poster != null
                                  ? MemoryImage(base64Decode(series.poster!))
                                  : const AssetImage(
                                        "assets/images/poster_sample.jpg",
                                      )
                                      as ImageProvider,
                          width: 100,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 20,
                      child: NotificationButton(seriesId: widget.seriesId),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                Transform.translate(
                  offset: const Offset(0, -55),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(width: 115),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                series.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontFamily: 'Antonio',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month,
                                    size: 13,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    series.releaseInfo,
                                    style: const TextStyle(
                                      fontFamily: 'Oswald',
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Dizi Özeti",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              series.description ?? "Henüz özet eklenmemiş.",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          buildStatsBox(series.channel, "Kanal"),
                          buildStatsBox("${series.seasonCount ?? 0}", "Sezon"),
                          buildStatsBox("${series.episodeCount ?? 0}", "Bölüm"),
                          buildStatsBox("0", "Gönderi"),
                          buildStatsBox("0", "İzleyen"),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // 🔹 WatchStatusButton entegre edildi
                      WatchStatusButton(
                        seriesId: widget.seriesId,
                        initialStatus: currentStatus,
                        onStatusChanged: (newStatus) {
                          setState(() {
                            currentStatus = newStatus;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.only(left: 20, bottom: 10),
                        child: const Text(
                          "RATINGS",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontFamily: 'Oswald',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          // IMDb Puanı
                          Expanded(
                            child: FutureBuilder<Map<String, dynamic>?>(
                              future: ImdbService.fetchRating(series.imdbId!),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return buildRatingBox(
                                    icon: Image.asset(
                                      "assets/images/imdb.png",
                                      height: 24,
                                    ),
                                    value: "...",
                                    subtitle: "Yükleniyor",
                                  );
                                }

                                if (!snapshot.hasData ||
                                    snapshot.data == null) {
                                  return buildRatingBox(
                                    icon: Image.asset(
                                      "assets/images/imdb.png",
                                      height: 24,
                                    ),
                                    value: "N/A",
                                    subtitle: "Oy yok",
                                  );
                                }

                                final rating = snapshot.data!["rating"];
                                final votes = snapshot.data!["votes"];

                                String formatVotes(int v) {
                                  if (v >= 1000000)
                                    return "${(v / 1000000).toStringAsFixed(1)}M votes";
                                  if (v >= 1000)
                                    return "${(v / 1000).toStringAsFixed(1)}K votes";
                                  return "$v votes";
                                }

                                return buildRatingBox(
                                  icon: Image.asset(
                                    "assets/images/imdb.png",
                                    height: 24,
                                  ),
                                  value: "${rating.toString()}/10",
                                  subtitle: formatVotes(votes),
                                );
                              },
                            ),
                          ),

                          // Ortalama Puan
                          Expanded(
                            child: FutureBuilder<Map<String, dynamic>>(
                              future: fetchRatingSummary(series.id),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return buildRatingBox(
                                    icon: Icon(
                                      Icons.star,
                                      color: Colors.red.shade700,
                                      size: 24,
                                    ),
                                    value: "...",
                                    subtitle: "Yükleniyor",
                                  );
                                }
                                final avg = snapshot.data!["average"];
                                final votes = snapshot.data!["totalVotes"];
                                return buildRatingBox(
                                  icon: Icon(
                                    Icons.star,
                                    color: Colors.red.shade700,
                                    size: 24,
                                  ),
                                  value: "${avg.toStringAsFixed(1)}/10",
                                  subtitle: "$votes Votes",
                                );
                              },
                            ),
                          ),

                          // Oy Ver Butonu
                          Expanded(
                            child: FutureBuilder<int?>(
                              future: fetchMyRating(serieId: series.id),
                              builder: (context, snapshot) {
                                final myRating = snapshot.data;

                                return GestureDetector(
                                  onTap: () {
                                    showRatingDialog(
                                      context,
                                      serieId: series.id,
                                      onRated: () {
                                        setState(
                                          () {},
                                        ); // hem my-rating hem ortalama puan yenilenir
                                      },
                                    );
                                  },
                                  child: buildRatingBox(
                                    icon: Icon(
                                      Icons.star_border,
                                      color: Colors.red.shade700,
                                      size: 24,
                                    ),
                                    value:
                                        myRating != null
                                            ? "$myRating/10"
                                            : "Oy Ver",
                                    subtitle: "",
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      _buildTabs(),

                      const SizedBox(height: 20),

                      if (selectedTab == "posts")
                        BuildPost(seriesId: widget.seriesId),
                      if (selectedTab == "about")
                        buildAbout(context, widget.seriesId),
                      if (selectedTab == "news")
                        NewsFeed(seriesId: widget.seriesId),
                      if (selectedTab == "ratings")
                        FutureBuilder<Map<String, List<Map<String, String>>>>(
                          future: fetchRatingsBySeries(widget.seriesId),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            return buildSeasonRatings(snapshot.data!);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabs() {
    final tabs = ["posts", "about", "news", "ratings"];
    final labels = ["Gönderiler", "Dizi Hakkında", "Haberler", "Reyting"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(tabs.length, (index) {
        final key = tabs[index];
        final label = labels[index];
        final active = selectedTab == key;

        return GestureDetector(
          onTap: () {
            setState(() => selectedTab = key);
          },
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white54,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(top: 4),
                height: 3,
                width: active ? 60 : 0,
                color: Colors.white,
              ),
            ],
          ),
        );
      }),
    );
  }
}
