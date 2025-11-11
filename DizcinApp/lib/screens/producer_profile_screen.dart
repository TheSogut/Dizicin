import 'dart:convert';

import 'package:dizicin_new/models/channel_model.dart';
import 'package:dizicin_new/services/company_service.dart';
import 'package:flutter/material.dart';
import '../services/channel_service.dart';
import '../widgets/channelProfile/buildAbout.dart';
import '../widgets/seriesProfile/buildStatsBox.dart';
import '../widgets/artistProfile/buildProjects.dart';

class ProducerProfileScreen extends StatefulWidget {
  final int? channelId;
  final int? companyId;

  const ProducerProfileScreen({super.key, this.channelId, this.companyId});

  @override
  State<ProducerProfileScreen> createState() => _ProducerProfileScreen();
}

class _ProducerProfileScreen extends State<ProducerProfileScreen> {
  String selectedTab = "projects";
  late Future<ChannelDetail> _channelFuture;

  @override
  void initState() {
    super.initState();
    if (widget.channelId != null) {
      _channelFuture = fetchChannelDetail(widget.channelId!);
    } else if (widget.companyId != null) {
      _channelFuture = fetchCompanyDetail(widget.companyId!);
    }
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
        title: FutureBuilder<ChannelDetail>(
          future: _channelFuture,
          builder: (context, snapshot) {
            return Text(
              snapshot.hasData ? snapshot.data!.channelName : "Yükleniyor...",
              style: const TextStyle(color: Colors.white, fontFamily: 'Oswald'),
            );
          },
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<ChannelDetail>(
        future: _channelFuture,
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
                "Kanal bulunamadı",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final channel = snapshot.data!;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Kapak ve logo
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image:
                              channel.coverPhoto != null
                                  ? MemoryImage(
                                    base64Decode(channel.coverPhoto!),
                                  )
                                  : const AssetImage("assets/images/cover.jpg")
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
                              channel.profilePhoto != null
                                  ? MemoryImage(
                                    base64Decode(channel.profilePhoto!),
                                  )
                                  : const AssetImage(
                                        "assets/images/director.jpg",
                                      )
                                      as ImageProvider,
                          width: 100,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                // Kanal adı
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
                                channel.channelName.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontFamily: 'Antonio',
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (channel.foundationDate != null)
                                Text(
                                  "Kuruluş: ${channel.foundationDate!.day.toString().padLeft(2, '0')}/"
                                  "${channel.foundationDate!.month.toString().padLeft(2, '0')}/"
                                  "${channel.foundationDate!.year}",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              if (channel.period != null)
                                Text(
                                  "Dönem: ${channel.period}",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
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
                      const SizedBox(height: 10),

                      // İstatistikler
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          buildStatsBox(channel.seriesCount.toString(), "Dizi"),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Takip butonu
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

                      // Sekmeler
                      _buildTabs(),

                      const SizedBox(height: 20),

                      if (selectedTab == "projects")
                        buildProjects(context, channelId: channel.id),
                      if (selectedTab == "about")
                        buildAbout(text: channel.about ?? "Bilgi bulunamadı."),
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

  Widget _buildTabs() {
    final tabs = ["about", "projects"];
    final labels = ["Yapım Şirketi\nHakkında", "Yapımları"];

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
                textAlign: TextAlign.center,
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
