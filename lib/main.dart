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
  int _tab = 0;
  int _points = 120;
  String _mood = 'Locked In';

  final List _posts = [
    {'author': '@manya', 'tag': 'DROP', 'time': '2m', 'text': 'Clean Phase 2 build live.', 'likes': 24},
    {'author': '@kael', 'tag': 'CLIP', 'time': '15m', 'text': '10s sprint queue open.', 'likes': 41},
  ];

  final List _rooms = [
    {'name': 'Anime & Night Owls', 'members': 148, 'joined': true},
    {'name': 'Indie Builders Hub', 'members': 89, 'joined': false},
  ];

  final List _messages = [
    {'sender': '@aria', 'text': 'Welcome to NOVA clubs.'},
  ];

  final List _alerts = [
    'Squad invite: Anime & Night Owls',
    '120 NOVA points unlocked',
  ];

  void _openDropSheet() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: NovaTheme.surface,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Write a drop...'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                setState(() {
                  _posts.insert(0, {'author': '@you', 'tag': 'DROP', 'time': 'now', 'text': text, 'likes': 1});
                  _points += 15;
                });
                Navigator.pop(ctx);
              },
              child: const Text('Post (+15 PTS)'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget currentBody;
    if (_tab == 0) {
      currentBody = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                children: ['Locked In', 'Chilling', 'Grinding'].map((m) {
                  return ChoiceChip(
                    label: Text(m),
                    selected: _mood == m,
                    onSelected: (_) => setState(() => _mood = m),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _posts.length; i++)
            Card(
              child: ListTile(
                title: Text('${_posts[i]['author']} • ${_posts[i]['tag']}'),
                subtitle: Text('${_posts[i]['text']}'),
                trailing: TextButton(
                  onPressed: () => setState(() {
                    _posts[i]['likes'] = (_posts[i]['likes'] as int) + 1;
                    _points += 2;
                  }),
                  child: Text('♥ ${_posts[i]['likes']}'),
                ),
              ),
            ),
        ],
      );
    } else if (_tab == 1) {
      currentBody = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Neon Sprint Challenge'),
              subtitle: const Text('Tap to Play'),
              onTap: () => setState(() => _tab = 2),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Anime & Night Owls'),
              subtitle: const Text('Tap to Join Club'),
              onTap: () => setState(() => _tab = 3),
            ),
          ),
        ],
      );
    } else if (_tab == 2) {
      currentBody = _PlaygroundTab(onEarn: (p) => setState(() => _points += p));
    } else if (_tab == 3) {
      currentBody = _CommunityTab(
        rooms: _rooms,
        messages: _messages,
        onToggle: (i) => setState(() {
          final joined = _rooms[i]['joined'] as bool;
          _rooms[i]['joined'] = !joined;
          _rooms[i]['members'] = (_rooms[i]['members'] as int) + (joined ? -1 : 1);
        }),
        onSend: (t) => setState(() {
          _messages.add({'sender': '@you', 'text': t});
          _points += 5;
        }),
      );
    } else if (_tab == 4) {
      currentBody = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final a in _alerts) Card(child: ListTile(title: Text('$a'))),
        ],
      );
    } else {
      currentBody = Center(
        child: Text('@you • $_mood • $_points PTS'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('NOVA  •  $_points PTS')),
      body: SafeArea(child: currentBody),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _openDropSheet,
              icon: const Icon(Icons.add),
              label: const Text('Drop'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_rounded), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'Play'),
          NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'Clubs'),
          NavigationDestination(icon: Icon(Icons.notifications_rounded), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class _PlaygroundTab extends StatefulWidget {
  final void Function(int) onEarn;
  const _PlaygroundTab({required this.onEarn});

  @override
  State<_PlaygroundTab> createState() => _PlaygroundTabState();
}

class _PlaygroundTabState extends State<_PlaygroundTab> {
  final Random _rng = Random();
  Timer? _timer;
  bool _running = false;
  int _left = 10;
  int _score = 0;
  int _targetPad = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSprint() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _left = 10;
      _score = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
        final earned = _score * 2;
        setState(() {
          _running = false;
          _left = 0;
        });
        if (earned > 0) widget.onEarn(earned);
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('10s Sprint • Time: ${_left}s • Score: $_score'),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _running ? () => setState(() => _score++) : _startSprint,
                  child: Text(_running ? 'TAP!' : 'Start Sprint'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (_, i) => ElevatedButton(
            onPressed: () {
              if (i == _targetPad) {
                setState(() => _targetPad = _rng.nextInt(4));
                widget.onEarn(5);
              }
            },
            child: Text(i == _targetPad ? 'HIT' : 'PAD ${i + 1}'),
          ),
        ),
      ],
    );
  }
}

class _CommunityTab extends StatefulWidget {
  final List rooms;
  final List messages;
  final void Function(int) onToggle;
  final void Function(String) onSend;

  const _CommunityTab({
    required this.rooms,
    required this.messages,
    required this.onToggle,
    required this.onSend,
  });

  @override
  State<_CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<_CommunityTab> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < widget.rooms.length; i++)
          Card(
            child: ListTile(
              title: Text('${widget.rooms[i]['name']}'),
              subtitle: Text('${widget.rooms[i]['members']} members'),
              trailing: FilledButton.tonal(
                onPressed: () => widget.onToggle(i),
                child: Text((widget.rooms[i]['joined'] as bool) ? 'Joined' : 'Join'),
              ),
            ),
          ),
        const SizedBox(height: 12),
        for (final m in widget.messages) Text('${m['sender']}: ${m['text']}'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(hintText: 'Message club...'),
              ),
            ),
            IconButton(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                widget.onSend(text);
                _controller.clear();
              },
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

