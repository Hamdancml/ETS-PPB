import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'match_list_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';
import 'add_edit_match_screen.dart';
import '../utils/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _pages = const [
    DashboardScreen(),
    MatchListScreen(),
    AnalyticsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Match',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditMatchScreen(),
                ),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: kSurfaceColor,
        indicatorColor: kPrimaryColor.withOpacity(0.2),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: kPrimaryColor),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history, color: kPrimaryColor),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics, color: kPrimaryColor),
            label: 'Analisis',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: kPrimaryColor),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
