import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'dashboard_screen.dart';
import 'scanner_screen.dart';
import 'community_screen.dart';
import 'weather_screen.dart';
import 'profile_screen.dart';

class MainContainer extends StatefulWidget {
  @override
  _MainContainerState createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    DashboardScreen(),
    ScannerScreen(),
    CommunityScreen(),
    WeatherScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
        ),
        child: Theme(
          data: ThemeData(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            backgroundColor: AppColors.backgroundDark,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.neonGreen,
            unselectedItemColor: AppColors.textDim,
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: [
              BottomNavigationBarItem(icon: Text('🏠', style: TextStyle(fontSize: 22)), activeIcon: Text('🏠', style: TextStyle(fontSize: 28)), label: 'Ana Ekran'),
              BottomNavigationBarItem(icon: Text('📸', style: TextStyle(fontSize: 22)), activeIcon: Text('📸', style: TextStyle(fontSize: 28)), label: 'Tara'),
              BottomNavigationBarItem(icon: Text('🌍', style: TextStyle(fontSize: 22)), activeIcon: Text('🌍', style: TextStyle(fontSize: 28)), label: 'Topluluk'),
              BottomNavigationBarItem(icon: Text('⛅', style: TextStyle(fontSize: 22)), activeIcon: Text('⛅', style: TextStyle(fontSize: 28)), label: 'Hava'),
              BottomNavigationBarItem(icon: Text('🧑‍🌾', style: TextStyle(fontSize: 22)), activeIcon: Text('🧑‍🌾', style: TextStyle(fontSize: 28)), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}

