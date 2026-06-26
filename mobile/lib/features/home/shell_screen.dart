import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../chat/chat_list_screen.dart';
import '../events/events_screen.dart';
import '../map/map_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Shell con bottom navigation: Home · Mappa · Profilo.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});
  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;
  static const _pages = [HomeScreen(), EventsScreen(), ChatListScreen(), MapScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Bagliore di tramonto caldo dietro a tutto (vibe estiva).
          const Positioned(top: -120, left: -80, right: -80, height: 420, child: _SunsetGlow()),
          IndexedStack(index: _index, children: _pages),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primary.withValues(alpha: 0.22),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_bar_outlined),
            selectedIcon: Icon(Icons.local_bar, color: AppTheme.primary),
            label: 'Stasera'),
          NavigationDestination(
            icon: Icon(Icons.celebration_outlined),
            selectedIcon: Icon(Icons.celebration, color: AppTheme.primary),
            label: 'Eventi'),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble, color: AppTheme.primary),
            label: 'Chat'),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map, color: AppTheme.primary),
            label: 'Mappa'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppTheme.primary),
            label: 'Profilo'),
        ],
      ),
    );
  }
}

/// Alone caldo di tramonto: corallo→magenta che sfuma nello sfondo.
class _SunsetGlow extends StatelessWidget {
  const _SunsetGlow();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: [Color(0x335FA8D8), Color(0x22F7AF9D), Color(0x00F7AF9D)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}
