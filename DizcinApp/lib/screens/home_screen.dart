import 'dart:convert';
import 'package:dizicin_new/widgets/news/news_feed.dart';
import 'package:dizicin_new/widgets/news/news_model.dart';
import 'package:flutter/material.dart';
import 'package:dizicin_new/models/post_model.dart';
import 'package:dizicin_new/screens/share_post_screen.dart';
import 'package:dizicin_new/widgets/shared/customDrawer.dart';
import 'package:dizicin_new/widgets/shared/buildPosts.dart';
import 'package:dizicin_new/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  String selectedMenu = "En Yeniler";
  bool filmsSelected = true;
  bool seriesSelected = true;
  bool newsSelected = true;

  List<dynamic> feed = []; // hem Post hem News
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchFeed("latest"); // ilk yüklemede en yeniler
  }

  /// API'den feed çekme
  Future<void> fetchFeed(String type) async {
    setState(() => isLoading = true);

    // Backend'deki filter parametresine karşılık gelen değerleri belirle
    String filter = "new";
    if (type == "popular") filter = "popular";
    if (type == "following") filter = "following";

    // İsteği gönder
    final res = await ApiService.get(
      "feed?filter=$filter&page=1&pageSize=10", // page ve pageSize opsiyonel olarak değiştirilebilir
      withAuth: true,
    );

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      setState(() {
        feed = data;
      });
    }

    setState(() => isLoading = false);
  }

  /// Yenileme
  Future<void> refreshFeed() async {
    if (selectedMenu == "En Yeniler") {
      await fetchFeed("latest");
    } else if (selectedMenu == "En Popülerler") {
      await fetchFeed("popular");
    } else if (selectedMenu == "Takip Edilenler") {
      await fetchFeed("following");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      drawer: CustomDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Dizicin",
          style: TextStyle(fontFamily: 'AbrilFatface', fontSize: 25),
        ),
        centerTitle: true,
        leading: Builder(
          builder:
              (context) => IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: refreshFeed,
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                  children: [
                    _buildFilterBar(),
                    ...feed
                        .where((item) {
                          if (item["type"] == "movie" && !filmsSelected)
                            return false;
                          if (item["type"] == "series" && !seriesSelected)
                            return false;
                          if (item["type"] == "news" && !newsSelected)
                            return false;
                          return true;
                        })
                        .map((item) {
                          if (item["type"] == "news") {
                            return NewsFeed(
                              initialNews: [
                                News.fromJson(item),
                              ], // API’ye gitmeden direkt gösterir
                            );
                          } else {
                            return BuildPost(
                              initialPosts: [PostModel.fromJson(item)],
                            );
                          }
                        })
                        .toList(),
                  ],
                ),
      ),

      // 🔹 Sağ alt köşedeki gönderi ekleme butonu
      floatingActionButton: SizedBox(
        width: 50,
        height: 50,
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF4A0E0E),
          shape: const CircleBorder(),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SharePostScreen()),
            );
          },
          child: const Icon(Icons.add_circle, size: 30, color: Colors.white),
        ),
      ),
    );
  }

  /// Filtre bar (dropdown + butonlar)
  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Dropdown
          Expanded(
            flex: 2,
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                dropdownColor: Colors.black,
                value: selectedMenu,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                underline: const SizedBox(),
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Antonio',
                  fontSize: 12,
                ),
                items: const [
                  DropdownMenuItem(
                    value: "En Yeniler",
                    child: Text("EN YENİLER"),
                  ),
                  DropdownMenuItem(
                    value: "En Popülerler",
                    child: Text("EN POPÜLERLER"),
                  ),
                  DropdownMenuItem(
                    value: "Takip Edilenler",
                    child: Text("TAKİP EDİLENLER"),
                  ),
                ],
                onChanged: (value) async {
                  if (value == null) return;
                  setState(() => selectedMenu = value);

                  if (value == "En Yeniler") {
                    await fetchFeed("latest");
                  } else if (value == "En Popülerler") {
                    await fetchFeed("popular");
                  } else if (value == "Takip Edilenler") {
                    await fetchFeed("following");
                  }
                },
              ),
            ),
          ),

          const SizedBox(width: 6),
          Expanded(
            child: _filterButton(
              label: "FİLMLER",
              selected: filmsSelected,
              onTap: () => setState(() => filmsSelected = !filmsSelected),
              minWidth: 70,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _filterButton(
              label: "DİZİLER",
              selected: seriesSelected,
              onTap: () => setState(() => seriesSelected = !seriesSelected),
              minWidth: 70,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _filterButton(
              label: "HABERLER",
              selected: newsSelected,
              onTap: () => setState(() => newsSelected = !newsSelected),
              minWidth: 70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterButton({
    required String label,
    required bool selected,
    required double minWidth,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        minimumSize: Size(minWidth, 45),
        side: BorderSide(
          color: selected ? Colors.red.shade700 : Colors.white,
          width: selected ? 3 : 1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Oswald',
          fontSize: 12,
        ),
      ),
    );
  }
}
