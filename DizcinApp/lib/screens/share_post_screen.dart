import 'dart:async';
import 'dart:convert';
import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

class SharePostScreen extends StatefulWidget {
  final Map<String, dynamic>? postToEdit;

  const SharePostScreen({Key? key, this.postToEdit}) : super(key: key);

  @override
  State<SharePostScreen> createState() => _SharePostScreenState();
}

class _SharePostScreenState extends State<SharePostScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _thoughtsController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  String? selectedTitle;
  int? selectedId;
  String? selectedType;
  String? selectedPoster;
  String? selectedYear;

  bool isEditing = false;
  int? editingPostId;

  List<dynamic> searchResults = [];
  bool isLoading = false;
  Timer? _debounce;
  bool showDropdown = false;

  @override
  void initState() {
    super.initState();

    if (widget.postToEdit != null) {
      isEditing = true;
      editingPostId = widget.postToEdit!["id"];
      _thoughtsController.text = widget.postToEdit!["content"];
      selectedTitle = widget.postToEdit!["title"];
      selectedId = widget.postToEdit!["itemId"];
      selectedType = widget.postToEdit!["type"];
      selectedPoster = widget.postToEdit!["poster"];
    }

    _searchController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        if (_searchController.text.trim().isNotEmpty) {
          searchContent();
        } else {
          setState(() {
            searchResults.clear();
            showDropdown = false;
          });
        }
      });
    });
  }

  String _formatYear(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return "?";
    try {
      final date = DateTime.parse(dateStr.toString());
      return date.year.toString();
    } catch (_) {
      return "?";
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _thoughtsController.dispose();
    _searchFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> searchContent() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      isLoading = true;
      showDropdown = true;
    });

    try {
      final res = await ApiService.get(
        "posts/search",
        queryParams: {"query": query},
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);

        setState(() {
          searchResults = [];

          if (data["series"] != null) {
            searchResults.addAll(
              (data["series"] as List).map(
                (s) => {
                  "id": s["id"],
                  "title": s["title"] ?? "Bilinmiyor",
                  "poster": s["poster"],
                  "startDate": s["startDate"],
                  "endDate": s["endDate"],
                  "type": "series",
                },
              ),
            );
          }

          if (data["movies"] != null) {
            searchResults.addAll(
              (data["movies"] as List).map(
                (m) => {
                  "id": m["id"],
                  "title": m["title"] ?? "Bilinmiyor",
                  "poster": m["poster"],
                  "releaseDate": m["releaseDate"],
                  "type": "movie",
                },
              ),
            );
          }
        });
      }
    } catch (e) {
      debugPrint("Arama hatası: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _buildYear(dynamic item) {
    if (item["type"] == "series") {
      final start = _formatYear(item["startDate"]);
      final end =
          item["endDate"] != null ? _formatYear(item["endDate"]) : "Devam";
      return "$start - $end";
    } else if (item["type"] == "movie") {
      return _formatYear(item["releaseDate"]);
    }
    return "";
  }

  Future<void> savePost() async {
    final content = _thoughtsController.text.trim();
    if (content.isEmpty || selectedId == null || selectedType == null) return;

    final body = {
      "content": content,
      if (selectedType == "series") "seriesId": selectedId,
      if (selectedType == "movie") "movieId": selectedId,
    };

    try {
      late final res;
      if (isEditing && editingPostId != null) {
        res = await ApiService.put("posts/$editingPostId", body);
      } else {
        res = await ApiService.post("posts", body);
      }

      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? "Gönderi başarıyla güncellendi ✅"
                  : "Gönderi başarıyla paylaşıldı ✅",
            ),
          ),
        );

        setState(() {
          _thoughtsController.clear();
          selectedTitle = null;
          selectedId = null;
          selectedType = null;
          selectedPoster = null;
          selectedYear = null;
          searchResults.clear();
          isEditing = false;
          editingPostId = null;
        });
      }
    } catch (e) {
      debugPrint("Gönderi kaydetme hatası: $e");
    }
  }

  ImageProvider _buildPoster(String? poster) {
    if (poster != null && poster.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(poster));
      } catch (_) {}
    }
    return const AssetImage("assets/images/poster_sample.jpg");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(isEditing ? "Gönderiyi Düzenle" : "Gönderi Paylaş"),
        backgroundColor: const Color(0xFF4A0E0E),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap:
            () => setState(
              () => showDropdown = false,
            ), // boş yere basınca kapansın
        child: Stack(
          children: [
            // 📄 Asıl içerik
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 🔍 Arama kutusu
                  TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Dizi veya film ara...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: const BorderSide(color: Color(0xFF4A0E0E)),
                      ),
                      prefixIcon: const Icon(Icons.search, color: Colors.white),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    searchResults.clear();
                                    showDropdown = false;
                                  });
                                },
                              )
                              : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 🎬 Seçilen içerik kartı
                  if (selectedTitle != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image(
                              image: _buildPoster(selectedPoster),
                              width: 80,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedTitle!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  selectedType == "series" ? "Dizi" : "Film",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  selectedYear!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 💬 Düşünce girişi
                  TextField(
                    controller: _thoughtsController,
                    maxLines: 5,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Düşüncelerini yaz...",
                      hintStyle: const TextStyle(color: Colors.grey),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white24),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF4A0E0E)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: savePost,
                    icon: const Icon(Icons.send),
                    label: Text(isEditing ? "Güncelle" : "Paylaş"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A0E0E),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 📋 Dropdown sonuçları → input’un altına sabit
            if (showDropdown && (isLoading || searchResults.isNotEmpty))
              Positioned(
                left: 16,
                right: 16,
                top: 75, // input’un hemen altı
                child: Material(
                  color: Colors.grey.shade900,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  child:
                      isLoading
                          ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF4A0E0E),
                              ),
                            ),
                          )
                          : ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 300),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: searchResults.length,
                              itemBuilder: (context, index) {
                                final item = searchResults[index];
                                return ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image(
                                      image: _buildPoster(item["poster"]),
                                      width: 40,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  title: Text(
                                    item["title"],
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item["type"] == "series"
                                            ? "Dizi"
                                            : "Film",
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        _buildYear(item),
                                        style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    setState(() {
                                      selectedTitle = item["title"];
                                      selectedId = item["id"];
                                      selectedType = item["type"];
                                      selectedPoster = item["poster"];
                                      selectedYear = _buildYear(item);
                                      _searchController.clear();
                                      searchResults.clear();
                                      showDropdown = false;
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
