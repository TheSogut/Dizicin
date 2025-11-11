import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

class GuessSeriesScreen extends StatefulWidget {
  @override
  _GuessSeriesScreenState createState() => _GuessSeriesScreenState();
}

class _GuessSeriesScreenState extends State<GuessSeriesScreen>
    with TickerProviderStateMixin {
  int remainingGuesses = 8;
  Map<String, dynamic>? targetSeries;
  List<Map<String, dynamic>> guessedSeriesList = [];
  List<Map<String, dynamic>> featureStatusList = [];
  List<List<AnimationController>> _animationControllersList = [];
  List<List<Animation<Offset>>> _animationsList = [];
  List<Map<String, dynamic>> results = [];

  final TextEditingController _searchController = TextEditingController();
  final LayerLink _searchFieldLink = LayerLink();
  bool isSearching = false;
  bool get _showOverlay => isSearching || results.isNotEmpty;
  bool gameOver = false;
  bool isLoadingGuess = false;
  bool isLoadingPoster = true;

  Uint8List? cachedPoster;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    fetchRandomSeriesDetail();
  }

  Future<void> fetchRandomSeriesDetail() async {
    setState(() {
      isLoadingPoster = true;
    });
    final resId = await ApiService.get("search/random-id", withAuth: true);
    if (resId.statusCode == 200) {
      final int seriesId = jsonDecode(resId.body);
      final resDetail = await ApiService.get(
        "series/$seriesId/game-detail",
        withAuth: true,
      );
      if (resDetail.statusCode == 200) {
        final data = jsonDecode(resDetail.body);
        setState(() {
          targetSeries = data;
          cachedPoster = decodeBase64Image(
            data["poster"] ?? data["coverPhoto"],
          );
          isLoadingPoster = false;
        });
      }
    }
  }

  void onSearchChanged(String query) {
    if (gameOver) return;
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(Duration(milliseconds: 300), () async {
      if (query.length < 2) {
        setState(() {
          results = [];
          isSearching = false;
        });
        return;
      }

      setState(() => isSearching = true);

      final res = await ApiService.get(
        "search/series",
        queryParams: {"q": query},
        withAuth: true,
      );

      if (res.statusCode == 200 && !gameOver) {
        final List data = jsonDecode(res.body);
        setState(() {
          results = data.cast<Map<String, dynamic>>();
          isSearching = false;
        });
      } else {
        setState(() => isSearching = false);
      }
    });
  }

  Future<void> onSelectSeries(Map<String, dynamic> series) async {
    if (gameOver) return;
    setState(() {
      remainingGuesses--;
      results = [];
      _searchController.clear();
      isLoadingGuess = true;
    });

    final res = await ApiService.get(
      "series/${series["id"]}/game-detail",
      withAuth: true,
    );

    if (res.statusCode == 200) {
      final guessed = jsonDecode(res.body);

      final targetRes = await ApiService.get(
        "series/${targetSeries!["id"]}/game-detail",
        withAuth: true,
      );

      if (targetRes.statusCode == 200) {
        final target = jsonDecode(targetRes.body);

        Map<String, dynamic> featureStatus = {
          "Kanal": guessed["channelName"] == target["channelName"],
          "Başlama Yılı":
              guessed["startYear"] == target["startYear"]
                  ? true
                  : ((guessed["startYear"] - target["startYear"]).abs() == 1
                      ? "up"
                      : null),
          "Sezon Sayısı":
              guessed["seasonCount"] == target["seasonCount"]
                  ? true
                  : ((guessed["seasonCount"] - target["seasonCount"]).abs() == 1
                      ? "up"
                      : null),
          "Yapım Şirketi":
              guessed["productionCompanyName"] ==
              target["productionCompanyName"],
          "IMDb":
              guessed["imdbRating"] == target["imdbRating"]
                  ? true
                  : ((guessed["imdbRating"] - target["imdbRating"]).abs() < 0.5
                      ? "up"
                      : null),
        };

        setState(() {
          guessedSeriesList.insert(0, guessed);
          featureStatusList.insert(0, featureStatus);
          isLoadingGuess = false;
        });

        _runAnimations(0);

        if (guessed["title"] == targetSeries!["title"] ||
            remainingGuesses <= 0) {
          gameOver = true;
          Future.delayed(Duration(milliseconds: 300), () {
            _showGameOverDialog();
          });
        }
      } else {
        setState(() => isLoadingGuess = false);
      }
    } else {
      setState(() => isLoadingGuess = false);
    }
  }

  void _runAnimations(int index) {
    List<AnimationController> controllers = [];
    List<Animation<Offset>> animations = [];
    final featureKeys = featureStatusList[index].keys.toList();

    for (int i = 0; i < featureKeys.length; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 500),
      );

      final animation = Tween<Offset>(
        begin: Offset(0, -1),
        end: Offset(0, 0),
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

      controllers.add(controller);
      animations.add(animation);

      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) controller.forward();
      });
    }

    _animationControllersList.insert(0, controllers);
    _animationsList.insert(0, animations);
  }

  Uint8List? decodeBase64Image(String? base64String) {
    if (base64String == null || base64String.isEmpty) return null;
    try {
      final cleaned =
          base64String.contains(",")
              ? base64String.split(",").last
              : base64String;
      return base64Decode(cleaned);
    } catch (e) {
      print("Base64 decode error: $e");
      return null;
    }
  }

  Color getFeatureColor(dynamic status) {
    if (status == null) return Colors.grey.shade800;
    if (status == true) return Colors.green;
    if (status == "up") return Colors.orange;
    return Colors.grey.shade800;
  }

  String getFeatureKey(String feature) {
    switch (feature) {
      case "Kanal":
        return "channelName";
      case "Başlama Yılı":
        return "startYear";
      case "Sezon Sayısı":
        return "seasonCount";
      case "Yapım Şirketi":
        return "productionCompanyName";
      case "IMDb":
        return "imdbRating";
      default:
        return "";
    }
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text("Oyun Bitti!"),
            content: Text("Yeni oyuna başlamak ister misiniz?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: Text("Menüye Dön"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _resetGame();
                },
                child: Text("Yeni Oyun"),
              ),
            ],
          ),
    );
  }

  void _resetGame() {
    setState(() {
      remainingGuesses = 8;
      guessedSeriesList.clear();
      featureStatusList.clear();
      _animationControllersList.forEach(
        (list) => list.forEach((c) => c.dispose()),
      );
      _animationControllersList.clear();
      _animationsList.clear();
      gameOver = false;
      cachedPoster = null;
      isLoadingPoster = true;
    });
    fetchRandomSeriesDetail();
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: CompositedTransformTarget(
        link: _searchFieldLink,
        child: TextField(
          enabled: !gameOver && !isLoadingGuess,
          controller: _searchController,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: "Dizi ara...",
            prefixIcon: Icon(Icons.search),
            suffixIcon:
                _showOverlay
                    ? IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          results = [];
                          isSearching = false;
                        });
                      },
                    )
                    : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchOverlay() {
    if (!_showOverlay) return SizedBox.shrink();
    final screenHeight = MediaQuery.of(context).size.height;
    final maxOverlayHeight = screenHeight * 0.5;

    return CompositedTransformFollower(
      link: _searchFieldLink,
      showWhenUnlinked: false,
      offset: const Offset(0, 56 + 4),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: BoxConstraints(maxHeight: maxOverlayHeight),
          child:
              isSearching
                  ? Center(child: CircularProgressIndicator())
                  : ListView.separated(
                    shrinkWrap: true,
                    itemCount: results.length,
                    separatorBuilder: (_, __) => Divider(height: 1),
                    itemBuilder: (context, index) {
                      final r = results[index];
                      return ListTile(
                        leading: CircleAvatar(child: Icon(Icons.tv)),
                        title: Text(r["title"] ?? "Bilinmeyen Dizi"),
                        onTap: () => onSelectSeries(r),
                      );
                    },
                  ),
        ),
      ),
    );
  }

  Widget buildFeatureRow(
    Map<String, dynamic> guessed,
    Map<String, dynamic> featureStatus,
    List<Animation<Offset>> animations,
  ) {
    final features = featureStatus.keys.toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:
          features.asMap().entries.map((entry) {
            final i = entry.key;
            final feature = entry.value;
            final status = featureStatus[feature];
            final guessedValue = guessed[getFeatureKey(feature)];

            Widget content;
            if (feature == "Kanal" || feature == "Yapım Şirketi") {
              final imgData =
                  guessed[feature == "Kanal"
                      ? "channelLogo"
                      : "productionCompanyLogo"];
              final decoded = decodeBase64Image(imgData);
              content =
                  decoded != null
                      ? Image.memory(
                        decoded,
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                      )
                      : Icon(Icons.tv, size: 40);
            } else {
              content = Text(
                guessedValue != null ? guessedValue.toString() : "?",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              );
            }

            return Expanded(
              child: SlideTransition(
                position:
                    animations.length > i
                        ? animations[i]
                        : AlwaysStoppedAnimation(Offset(0, 0)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: getFeatureColor(status),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(child: content),
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 30,
                      child: Text(
                        feature,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    double blurSigma = 12 * (remainingGuesses / 8);
    if (blurSigma < 0) blurSigma = 0;

    return Scaffold(
      appBar: AppBar(title: Text("Bulanık Afişten Diziyi Tahmin Et")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  isLoadingPoster
                      ? SizedBox(
                        height: 250,
                        width: 160,
                        child: Center(child: CircularProgressIndicator()),
                      )
                      : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            ImageFiltered(
                              imageFilter: ImageFilter.blur(
                                sigmaX: blurSigma,
                                sigmaY: blurSigma,
                              ),
                              child: Image.memory(
                                cachedPoster!,
                                height: 250,
                                width: 160,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "$remainingGuesses Hak",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  SizedBox(height: 16),
                  _buildSearchField(),
                  SizedBox(height: 16),
                  if (isLoadingGuess)
                    Center(child: CircularProgressIndicator())
                  else
                    Column(
                      children:
                          guessedSeriesList.asMap().entries.map((entry) {
                            final index = entry.key;
                            final guessed = entry.value;
                            final featureStatus = featureStatusList[index];
                            final animations =
                                _animationsList.length > index
                                    ? _animationsList[index]
                                        .cast<Animation<Offset>>()
                                    : <Animation<Offset>>[];

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  guessed["title"] ?? "",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 12),
                                buildFeatureRow(
                                  guessed,
                                  featureStatus,
                                  animations,
                                ),
                                SizedBox(height: 24),
                              ],
                            );
                          }).toList(),
                    ),
                ],
              ),
            ),
            _buildSearchOverlay(),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationControllersList.forEach(
      (list) => list.forEach((c) => c.dispose()),
    );
    _debounce?.cancel();
    super.dispose();
  }
}
