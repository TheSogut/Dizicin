import 'dart:convert';

import 'package:dizicin_new/models/actor_model.dart';
import 'package:dizicin_new/services/award_service.dart';
import 'package:dizicin_new/widgets/artistProfile/buildProjects.dart';
import 'package:dizicin_new/widgets/news/news_feed.dart';
import 'package:dizicin_new/widgets/shared/buildRewards.dart';
import 'package:dizicin_new/widgets/shared/notificationButton.dart';
import 'package:flutter/material.dart';
import '../services/actor_service.dart';

class ActorDetailScreen extends StatefulWidget {
  final int? actorId;
  final int? staffId;

  const ActorDetailScreen({super.key, this.actorId, this.staffId});

  @override
  State<ActorDetailScreen> createState() => _ActorDetailScreenState();
}

class _ActorDetailScreenState extends State<ActorDetailScreen> {
  String selectedTab = "projects";
  late Future<ActorDetail> _actorFuture;

  // Tab içeriklerini cachelemek için
  Widget? _projectsTab;
  Widget? _newsTab;
  Widget? _rewardsTab;

  @override
  void initState() {
    super.initState();
    _actorFuture = fetchActorDetail(widget.actorId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: FutureBuilder<ActorDetail>(
          future: _actorFuture,
          builder: (context, snapshot) {
            return Text(
              snapshot.hasData ? snapshot.data!.fullName : "Yükleniyor...",
              style: const TextStyle(color: Colors.white, fontFamily: 'Oswald'),
            );
          },
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<ActorDetail>(
        future: _actorFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Hata: ${snapshot.error}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                "Veri bulunamadı",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final actor = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Kapak ve profil fotoğrafı
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              actor.coverPhoto != null
                                  ? MemoryImage(base64Decode(actor.coverPhoto!))
                                  : const AssetImage(
                                        "assets/images/default_cover.jpg",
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
                              actor.profilePhoto != null
                                  ? MemoryImage(
                                    base64Decode(actor.profilePhoto!),
                                  )
                                  : const AssetImage(
                                        "assets/images/default_profile.jpg",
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
                      child: NotificationButton(actorId: widget.actorId),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                // İsim ve doğum tarihi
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
                                actor.fullName,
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
                                    actor.birthDate != null
                                        ? "${actor.birthDate!.day.toString().padLeft(2, '0')}/${actor.birthDate!.month.toString().padLeft(2, '0')}/${actor.birthDate!.year}"
                                        : "-",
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

                // Biyografi + istatistikler + buton + sekmeler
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
                              "Biyografi",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              actor.biography ??
                                  "Biyografi bilgisi bulunamadı.",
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
                          buildStatsBox(actor.age.toString(), "Yaş"),
                          buildStatsBox(actor.seriesCount.toString(), "Dizi"),
                          buildStatsBox(actor.movieCount.toString(), "Film"),
                          buildStatsBox("0", "Takipçi"),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {},
                            child: const Text(
                              "Takip Listeme Ekle",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildTabs(),
                      const SizedBox(height: 20),

                      // İçerik
                      _buildTabContent(actor),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent(ActorDetail actor) {
    switch (selectedTab) {
      case "projects":
        _projectsTab ??=
            (widget.actorId != null)
                ? buildProjects(context, actorId: widget.actorId)
                : buildProjects(context, staffId: widget.staffId);
        return _projectsTab!;
      case "news":
        _newsTab ??=
            (widget.actorId != null)
                ? NewsFeed(actorId: widget.actorId)
                : NewsFeed(staffId: widget.staffId);
        return _newsTab!;
      case "rewards":
        _rewardsTab ??= FutureBuilder<List<Map<String, String>>>(
          future:
              widget.actorId != null
                  ? fetchAwards(actorId: widget.actorId!)
                  : fetchAwards(staffId: widget.staffId!),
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
        );
        return _rewardsTab!;
      default:
        return const SizedBox();
    }
  }

  Widget buildStatsBox(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    final tabs = ["rewards", "projects", "news"];
    final labels = ["Ödüller", "Oynadığı Yapımlar", "Haberler"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(tabs.length, (index) {
        final key = tabs[index];
        final label = labels[index];
        final active = selectedTab == key;

        return GestureDetector(
          onTap: () => setState(() => selectedTab = key),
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
