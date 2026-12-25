import 'dart:async';
import 'dart:math';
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
  int _novaPoints = 120;

  // Your World (Home) state
  String _currentMood = 'Locked In';
  final List> _worldPosts = [
    {
      'author': '@manya',
      'tag': 'DROP',
      'time': '2m ago',
      'text': 'NOVA Phase 1 APK just booted on Android. Dark purple shell looks crisp.',
      'likes': '24',
    },
    {
      'author': '@kael',
      'tag': 'CLIP',
      'time': '18m ago',
      'text': 'Late night co-op queue open—who is down for a 10-second reflex run?',
      'likes': '41',
    },
  ];

  // Community state
  final List> _rooms = [
    {'name': 'Anime & Night Owls', 'members': 148, 'joined': true},
    {'name': 'Indie Builders Hub', 'members': 89, 'joined': false},
    {'name': 'Arcade High-Scores', 'members': 212, 'joined': false},
  ];
  final List> _messages = [
    {'sender': '@aria', 'text': 'Welcome to NOVA clubs. Drop your best sprint score.'},
    {'sender': '@devon', 'text': 'Testing the new playground tabs right now.'},
  ];

  // Alerts & Profile state
  final List<String> _alerts = [
    'Squad invite: Anime & Night Owls opened a new thread',
    'Playground milestone: 120 NOVA points unlocked',
    'Build #4 archived • Phase 2 interactive shell deployed',
  ];

  final List> _tabs = const [
    {'label': 'Home', 'navLabel': 'Home', 'icon': Icons.home_rounded},
    {'label': 'Explore', 'navLabel': 'Explore', 'icon': Icons.explore_rounded},
    {'label': 'Play', 'navLabel': 'Play', 'icon': Icons.sports_esports_rounded},
    {'label': 'Community', 'navLabel': 'Clubs', 'icon': Icons.groups_rounded},
    {'label': 'Alerts', 'navLabel': 'Alerts', 'icon': Icons.notifications_rounded},
    {'label': 'Profile', 'navLabel': 'Profile', 'icon': Icons.person_rounded},
  ];

  void _addPoints(int delta) {
    setState(() => _novaPoints += delta);
  }

  void _openCreatePostSheet() {
    final controller = TextEditingController();
    String selectedTag = 'DROP';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: NovaTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New World Drop', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['DROP', 'CLIP', 'POLL'].map((tag) {
                      final active = selectedTag == tag;
                      return ChoiceChip(
                        label: Text(tag),
                        selected: active,
                        onSelected: (_) => setSheetState(() => selectedTag = tag),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Share a thought, clip note, or vibe...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final text = controller.text.trim();
                        if (text.isEmpty) return;
                        setState(() {
                          _worldPosts.insert(0, {
                            'author': '@you',
                            'tag': selectedTag,
                            'time': 'just now',
                            'text': text,
                            'likes': '1',
                          });
                          _novaPoints += 15;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text('Post to Your World (+15 pts)'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _YourWorldTab(
          mood: _currentMood,
          points: _novaPoints,
          posts: _worldPosts,
          onMoodChanged: (m) => setState(() => _currentMood = m),
          onCreatePost: _openCreatePostSheet,
          onLikePost: (index) {
            setState(() {
              final current = int.tryParse(_worldPosts[index]['likes'] ?? '0') ?? 0;
              _worldPosts[index]['likes'] = '${current + 1}';
              _novaPoints += 2;
            });
          },
        );
      case 1:
        return _ExploreTab(
          onJumpToPlay: () => setState(() => _currentIndex = 2),
          onJumpToClubs: () => setState(() => _currentIndex = 3),
        );
      case 2:
        return _PlaygroundTab(
          points: _novaPoints,
          onScoreEarned: (pts) => _addPoints(pts),
        );
      case 3:
        return _CommunityTab(
          rooms: _rooms,
          messages: _messages,
          onToggleRoom: (i) {
            setState(() {
              final joined = _rooms[i]['joined'] as bool;
              _rooms[i]['joined'] = !joined;
              _rooms[i]['members'] = (_rooms[i]['members'] as int) + (joined ? -1 : 1);
              if (!joined) _novaPoints += 10;
            });
          },
          onSendMessage: (text) {
            setState(() {
              _messages.add({'sender': '@you', 'text': text});
              _novaPoints += 5;
            });
          },
        );
      case 4:
        return _AlertsTab(alerts: _alerts);
      default:
        return _ProfileTab(
          points: _novaPoints,
          mood: _currentMood,
          joinedClubs: _rooms.where((r) => r['joined'] == true).length,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  BoxShadow(color: NovaTheme.accentPurple, blurRadius: 10, spreadRadius: 1),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Text('NOVA'),
          ],
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: NovaTheme.accentPurple.withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_novaPoints PTS',
                style: const TextStyle(
                  color: NovaTheme.glowPurple,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          if (_currentIndex == 0 || _currentIndex == 1)
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Global search connects in Supabase phase.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(child: _buildCurrentTab()),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openCreatePostSheet,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Drop'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: NovaTheme.surface,
          border: Border(top: BorderSide(color: NovaTheme.accentPurple.withOpacity(0.2))),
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
                  label: t['navLabel'] as String,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _YourWorldTab extends StatelessWidget {
  final String mood;
  final int points;
  final List> posts;
  final ValueChanged<String> onMoodChanged;
  final VoidCallback onCreatePost;
  final ValueChanged<int> onLikePost;

  const _YourWorldTab({
    required this.mood,
    required this.points,
    required this.posts,
    required this.onMoodChanged,
    required this.onCreatePost,
    required this.onLikePost,
  });

  @override
  Widget build(BuildContext context) {
    final moods = ['Locked In', 'Chilling', 'Grinding', 'Co-Op Ready'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Your World', style: Theme.of(context).textTheme.headlineSmall),
                    Chip(label: Text('Mood: $mood')),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Personal radar, live vibe status, and instant drops.',
                  style: TextStyle(color: NovaTheme.mutedSilver),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: moods.map((m) {
                    return ChoiceChip(
                      label: Text(m),
                      selected: mood == m,
                      onSelected: (_) => onMoodChanged(m),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(posts.length, (i) {
          final p = posts[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(p['author']!, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: NovaTheme.accentPurple.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(p['tag']!, style: const TextStyle(fontSize: 11)),
                      ),
                      const Spacer(),
                      Text(p['time']!, style: const TextStyle(color: NovaTheme.mutedSilver, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(p['text']!),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      InkWell(
                        onTap: () => onLikePost(i),
                        child: Row(
                          children: [
                            const Icon(Icons.favorite_rounded, size: 18, color: NovaTheme.glowPurple),
                            const SizedBox(width: 6),
                            Text('${p['likes']}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 64),
      ],
    );
  }
}

class _ExploreTab extends StatelessWidget {
  final VoidCallback onJumpToPlay;
  final VoidCallback onJumpToClubs;

  const _ExploreTab({required this.onJumpToPlay, required this.onJumpToClubs});

  @override
  Widget build(BuildContext context) {
    final trends = [
      ('Neon Sprint Challenge', 'Arcade • 1.2k players', onJumpToPlay),
      ('Anime & Night Owls', 'Club • Active voice & chat', onJumpToClubs),
      ('Reflex Duel Arena', 'Mini-Game • Instant match', onJumpToPlay),
      ('Creator Drops', 'Feed • Fresh builds', onJumpToClubs),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Discover Trends', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        ...trends.map((t) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: const Icon(Icons.bolt_rounded, color: NovaTheme.glowPurple, size: 30),
              title: Text(t.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(t.$2, style: const TextStyle(color: NovaTheme.mutedSilver)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: t.$3,
            ),
          );
        }),
      ],
    );
  }
}

class _PlaygroundTab extends StatefulWidget {
  final int points;
  final ValueChanged<int> onScoreEarned;

  const _PlaygroundTab({required this.points, required this.onScoreEarned});

  @override
  State<_PlaygroundTab> createState() => _PlaygroundTabState();
}

class _PlaygroundTabState extends State<_PlaygroundTab> {
  final Random _rng = Random();
  Timer? _timer;

  bool _sprintRunning = false;
  int _secondsLeft = 10;
  int _sprintScore = 0;
  int _bestSprint = 0;

  int _targetPad = 0;
  int _reflexScore = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSprint() {
    _timer?.cancel();
    setState(() {
      _sprintRunning = true;
      _secondsLeft = 10;
      _sprintScore = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        final earned = _sprintScore * 2;
        setState(() {
          _sprintRunning = false;
          _secondsLeft = 0;
          if (_sprintScore > _bestSprint) _bestSprint = _sprintScore;
        });
        if (earned > 0) widget.onScoreEarned(earned);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _tapPad(int index) {
    if (index == _targetPad) {
      setState(() {
        _reflexScore++;
        _targetPad = _rng.nextInt(4);
      });
      if (_reflexScore % 5 == 0) widget.onScoreEarned(10);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Neon Tap Sprint (10s)', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Time: ${_secondsLeft}s  •  Score: $_sprintScore  •  Best: $_bestSprint',
                  style: const TextStyle(color: NovaTheme.mutedSilver),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: FilledButton(
                    onPressed: _sprintRunning
                        ? () => setState(() => _sprintScore++)
                        : _startSprint,
                    child: Text(_sprintRunning ? 'TAP FAST!' : 'Start 10s Sprint'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reflex Grid (+10 pts every 5)', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('Combo: $_reflexScore', style: const TextStyle(color: NovaTheme.mutedSilver)),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.8,
                  ),
                  itemBuilder: (ctx, i) {
                    final lit = i == _targetPad;
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lit ? NovaTheme.accentPurple : NovaTheme.surface,
                      ),
                      onPressed: () => _tapPad(i),
                      child: Text(lit ? 'HIT' : 'PAD ${i + 1}'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CommunityTab extends StatefulWidget {
  final List> rooms;
  final List> messages;
  final ValueChanged<int> onToggleRoom;
  final ValueChanged<String> onSendMessage;

  const _CommunityTab({
    required this.rooms,
    required this.messages,
    required this.onToggleRoom,
    required this.onSendMessage,
  });

  @override
  State<_CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<_CommunityTab> 
