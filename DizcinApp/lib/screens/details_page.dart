import 'package:dizicin_new/screens/game_selection_screen.dart';
import 'package:dizicin_new/screens/home_screen.dart';
import 'package:dizicin_new/screens/search_screen.dart';
import 'package:dizicin_new/screens/tv_screen.dart';
import 'package:dizicin_new/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';

class CustomBottomNavExample extends StatefulWidget {
  const CustomBottomNavExample({Key? key}) : super(key: key);

  @override
  State<CustomBottomNavExample> createState() => _CustomBottomNavExampleState();
}

class _CustomBottomNavExampleState extends State<CustomBottomNavExample> {
  int _selectedIndex = 0;

  final List<Widget?> _pages = List.filled(5, null);

  Widget _getPage(int index) {
    if (_pages[index] == null) {
      switch (index) {
        case 0:
          _pages[index] = HomeScreen();
          break;
        case 1:
          _pages[index] = GameSelectionScreen();
          break;
        case 2:
          _pages[index] = const SearchScreen();
          break;
        case 3:
          _pages[index] = TVPage();
          break;
        case 4:
          _pages[index] = ProfileScreen();
          break;
      }
    }
    return _pages[index]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(
        index: _selectedIndex,
        children: List.generate(_pages.length, (index) => _getPage(index)),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF4A0E0E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.home, 0),
            _buildNavItem(Icons.sports_esports, 1),
            _buildNavItem(Icons.search, 2),
            _buildNavItem(Icons.tv_rounded, 3),
            _buildNavItem(Icons.person, 4),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    final bool isActive = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
      },
      child: Icon(
        icon,
        color: isActive ? Colors.white : Colors.white70,
        size: 30,
      ),
    );
  }
}
