import 'dart:convert';
import 'package:dizicin_new/models/genre_content_model.dart';
import 'package:dizicin_new/widgets/search/buildGenreList.dart';
import 'package:flutter/material.dart';
import 'package:dizicin_new/models/search_result_model.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/screens/movie_profile_screen.dart';
import 'package:dizicin_new/screens/serie_profile_screen.dart';
import 'package:dizicin_new/screens/others_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Arama state
  List<SearchResultModel> results = [];
  bool isSearching = false;

  // Türler state
  List<GenreContentModel> seriesGenres = [];
  List<GenreContentModel> movieGenres = [];
  bool isLoadingGenres = true;

  // Arama overlay'i arama kutusuna hizalamak için
  final LayerLink _searchFieldLink = LayerLink();
  // Overlay açık mı?
  bool get _showOverlay => isSearching || results.isNotEmpty;

  @override
  void initState() {
    super.initState();
    loadGenres();
  }

  Future<void> loadGenres() async {
    try {
      final seriesRes = await ApiService.get(
        "genrecontent/series",
        withAuth: true,
      );
      final movieRes = await ApiService.get(
        "genrecontent/movies",
        withAuth: true,
      );

      List<GenreContentModel> seriesData = [];
      List<GenreContentModel> movieData = [];

      if (seriesRes.statusCode == 200) {
        final decoded = jsonDecode(seriesRes.body) as List<dynamic>;
        seriesData =
            GenreContentModel.fromList(
              decoded,
            ).where((g) => g.items.isNotEmpty).toList();
      }

      if (movieRes.statusCode == 200) {
        final decoded = jsonDecode(movieRes.body) as List<dynamic>;
        movieData =
            GenreContentModel.fromList(
              decoded,
            ).where((g) => g.items.isNotEmpty).toList();
      }

      setState(() {
        seriesGenres = seriesData;
        movieGenres = movieData;
        isLoadingGenres = false;
      });
    } catch (_) {
      setState(() => isLoadingGenres = false);
    }
  }

  void onSearchChanged(String query) async {
    if (query.length < 2) {
      setState(() {
        results = [];
        isSearching = false;
      });
      return;
    }

    setState(() => isSearching = true);

    final response = await ApiService.get("search?q=$query", withAuth: true);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      results = SearchResultModel.fromList(data);
    }

    setState(() => isSearching = false);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      results = [];
      isSearching = false;
    });
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: CompositedTransformTarget(
        link: _searchFieldLink,
        child: TextField(
          controller: _searchController,
          onChanged: onSearchChanged,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Dizi, film veya kullanıcı ara...",
            hintStyle: const TextStyle(color: Colors.white54),
            prefixIcon: const Icon(Icons.search, color: Colors.white),
            suffixIcon:
                _showOverlay
                    ? IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: _clearSearch,
                    )
                    : null,
            filled: true,
            fillColor: Colors.grey[850],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabContentWrapper(Widget child) {
    // Tab içeriğini dikey kaydırılabilir yapıyoruz (overflow çözümü)
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12, left: 16, right: 16, bottom: 16),
      physics: const BouncingScrollPhysics(),
      child: child,
    );
  }

  Widget _buildGenresTabs() {
    if (isLoadingGenres) {
      return const Center(child: CircularProgressIndicator());
    }

    if (seriesGenres.isEmpty && movieGenres.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text(
            "İçerik bulunamadı",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [Tab(text: "Diziler"), Tab(text: "Filmler")],
          ),
          // TabBarView alanını Expanded ile kısıtlayıp,
          // her tab içinde SingleChildScrollView ile dikey kaydırma sağlıyoruz.
          Expanded(
            child: TabBarView(
              children: [
                seriesGenres.isNotEmpty
                    ? _tabContentWrapper(
                      buildGenreHorizontalLists(
                        genres: seriesGenres,
                        context: context,
                        type: "series",
                        onItemTap: (item) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => SeriesDetailScreen(seriesId: item.id),
                            ),
                          );
                        },
                      ),
                    )
                    : _tabContentWrapper(
                      const Center(
                        child: Text(
                          "Dizi bulunamadı",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                movieGenres.isNotEmpty
                    ? _tabContentWrapper(
                      buildGenreHorizontalLists(
                        genres: movieGenres,
                        context: context,
                        type: "movies",
                        onItemTap: (item) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => MovieDetailScreen(movieId: item.id),
                            ),
                          );
                        },
                      ),
                    )
                    : _tabContentWrapper(
                      const Center(
                        child: Text(
                          "Film bulunamadı",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchOverlay() {
    if (!_showOverlay) return const SizedBox.shrink();

    final screenHeight = MediaQuery.of(context).size.height;
    final maxOverlayHeight = screenHeight * 0.6;

    return CompositedTransformFollower(
      link: _searchFieldLink,
      showWhenUnlinked: false,
      // Arama kutusunun hemen altına 8px boşlukla koy
      offset: const Offset(0, 56 + 8),
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          // Arama kutusuyla aynı yatay boşluğu yakalamak için margin
          margin: const EdgeInsets.symmetric(horizontal: 16),
          constraints: BoxConstraints(maxHeight: maxOverlayHeight),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.98),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child:
              isSearching
                  ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                  : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: results.length,
                    separatorBuilder:
                        (_, __) =>
                            const Divider(height: 1, color: Colors.white10),
                    itemBuilder: (context, index) {
                      final r = results[index];
                      final imageProvider =
                          r.image != null
                              ? MemoryImage(base64Decode(r.image!))
                              : const AssetImage("assets/images/pp.jpg")
                                  as ImageProvider;
                      return ListTile(
                        leading: CircleAvatar(backgroundImage: imageProvider),
                        title: Text(
                          r.title,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          r.type,
                          style: const TextStyle(color: Colors.white54),
                        ),
                        onTap: () {
                          debugPrint("Arama sonucu tipi: ${r.type}");
                          if (r.type == "Kullanıcı") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => OthersProfileScreen(userId: r.id),
                              ),
                            );
                          } else if (r.type == "Film") {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => MovieDetailScreen(movieId: r.id),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => SeriesDetailScreen(seriesId: r.id),
                              ),
                            );
                          }
                        },
                        onLongPress: () {
                          debugPrint("UZUN BASMA: ${r.title}");
                        },
                      );
                    },
                  ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // Arka plan içerik kaydırılabilir ve overlay üstte
      body: SafeArea(
        child: Stack(
          children: [
            // Arka plan: Arama alanı + sekmeli içerik
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchField(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 8,
                      left: 0,
                      right: 0,
                    ),
                    child: _buildGenresTabs(),
                  ),
                ),
              ],
            ),
            // Overlay: Arama sonuçları (içeriği itmeden)
            _buildSearchOverlay(),
          ],
        ),
      ),
    );
  }
}
