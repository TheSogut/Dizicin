import 'package:dizicin_new/screens/games/guess_series_screen.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';

class GameSelectionScreen extends StatelessWidget {
  final List<_GameItem> games = [
    _GameItem(
      title: "Bulanık Afişten Diziyi Tahmin Et",
      description: "Bulanık afişe bakarak diziyi bul.",
      icon: Icons.movie_filter,
      color: Colors.deepPurple,
      page: GuessSeriesScreen(),
    ),
    // _GameItem(
    //   title: "3 Diziden Oyuncuyu Bul",
    //   description: "Verilen dizilerde oynamış oyuncuyu seç.",
    //   icon: Icons.person_search,
    //   color: Colors.teal,
    //   page: GuessSeriesScreen(),
    // ),
    // _GameItem(
    //   title: "3 Oyuncudan Diziyi Bul",
    //   description: "Oyuncuların oynadığı diziyi tahmin et.",
    //   icon: Icons.tv,
    //   color: Colors.orange,
    //   page: GuessSeriesScreen(),
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mini Games"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.9,
          ),
          itemCount: games.length,
          itemBuilder: (context, index) {
            final game = games[index];
            return _buildGameCard(context, game);
          },
        ),
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, _GameItem game) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => game.page));
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: game.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: game.color.withOpacity(0.3)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(game.icon, size: 48, color: game.color),
            const SizedBox(height: 12),

            /// Başlık
            Expanded(
              child: AutoSizeText(
                game.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: game.color,
                ),
                maxLines: 2,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(height: 8),

            /// Açıklama
            Expanded(
              child: AutoSizeText(
                game.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                maxLines: 3,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Widget page;

  _GameItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.page,
  });
}
