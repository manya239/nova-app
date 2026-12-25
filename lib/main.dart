import 'package:flutter/material.dart';
import 'theme/nova_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovaApp());
}

class NovaApp extends StatelessWidget {
  const NovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOVA',
      debugShowCheckedModeBanner: false,
      theme: NovaTheme.darkTheme,
      home: const NovaShell(),
    );
  }
}

class NovaShell extends StatefulWidget {
  const NovaShell({super.key});

  @override
  State<NovaShell> createState() => _NovaShellState();
}

class _NovaShellState extends State<NovaShell> {
  int _currentIndex = 0;

    final _tabs = const [
      
    {'label': 'Home', 'icon': Icons.home_rounded, 'subtitle': 'Your World'},
    {'label': 'Explore', 'icon': Icons.explore_rounded, 'subtitle': 'Discover Trends'},
    {'label': 'Play', 'icon': Icons.sports_esports_rounded, 'subtitle': 'Your Playground'},
    {'label': 'Community', 'icon': Icons.groups_rounded, 'subtitle': 'Your Community'},
    {'label': 'Alerts', 'icon': Icons.notifications_rounded, 'subtitle': 'Activity Updates'},
    {'label': 'Profile', 'icon': Icons.person_rounded, 'subtitle': 'Account & Privacy'},
  ];

  @override
  Widget build(BuildContext context) {
    final active = _tabs[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: NovaTheme.accentPurple,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: NovaTheme.accentPurple,
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Text('NOVA'),
          ],
        ),
        actions: [
          if (_currentIndex == 0 || _currentIndex == 1)
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Search will be connected in Phase 3.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      active['icon'] as IconData,
                      size: 46,
                      color: NovaTheme.glowPurple,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      active['label'] as String,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      active['subtitle'] as String,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Phase 1 Shell Ready • Your World. Your Community. Your Playground.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: NovaTheme.mutedSilver, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: NovaTheme.surface,
          border: Border(
            top: BorderSide(color: NovaTheme.accentPurple.withOpacity(0.2)),
          ),
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: NovaTheme.surface,
          indicatorColor: NovaTheme.accentPurple.withOpacity(0.25),
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          destinations: _tabs
              .map(
                (t) => NavigationDestination(
                  icon: Icon(t['icon'] as IconData, color: NovaTheme.mutedSilver, size: 22),
                  selectedIcon: Icon(t['icon'] as IconData, color: NovaTheme.glowPurple, size: 24),
                  label: t['label'] as String,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
