import 'dart:math';
import 'package:flutter/material.dart';
import '../models/entry.dart';
import '../utils/storage.dart';
import '../widgets/entry_card.dart';
import '../widgets/pirate_token_icon.dart';
import 'create_entry_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // All entries (the full, unfiltered list).
  List<Entry> _entries = [];

  // Stage 5 Track B: what the user typed in the search field.
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadFromStorage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFromStorage() async {
    final saved = await loadEntries();
    setState(() => _entries = saved);
  }

  // Entries that match the search (title, text or tags).
  List<Entry> get _filteredEntries {
    if (_searchQuery.isEmpty) return _entries;
    final query = _searchQuery.toLowerCase();
    return _entries.where((entry) {
      return entry.title.toLowerCase().contains(query) ||
          entry.text.toLowerCase().contains(query) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  Future<void> _openCreateScreen() async {
    final newEntry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEntryScreen()),
    );
    // null means the user went back without saving.
    if (newEntry != null) {
      setState(() => _entries.insert(0, newEntry));
      saveEntries(_entries);
    }
  }

  // 1% chance to win the pirate token.
  void _tryPirateToken() {
    final won = Random().nextInt(100) == 0; // 0 out of 0-99 = 1%
    if (won) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PirateTokenIcon(size: 180),
              SizedBox(height: 16),
              Text(
                'You have unlocked the pirate token!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Yo ho ho!'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No token this time... try again!'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  // Opens an existing memory in the form and saves the changes.
  Future<void> _openEditScreen(Entry entry) async {
    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(builder: (_) => CreateEntryScreen(entry: entry)),
    );
    if (updated != null) {
      setState(() {
        final i = _entries.indexWhere((e) => e.id == entry.id);
        if (i != -1) _entries[i] = updated;
      });
      saveEntries(_entries);
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  // The feed, with two different empty states.
  Widget _buildFeed() {
    final entries = _filteredEntries;

    // Nothing saved at all
    if (_entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_stories_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No memories yet.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Every great story starts with one small moment.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _openCreateScreen,
              icon: const Icon(Icons.add),
              label: const Text('Write your first memory'),
            ),
          ],
        ),
      );
    }

    // Entries exist, but the search found nothing
    if (entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No results.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Try a different search word.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Dismissible(
          key: ValueKey(entry.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete entry?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ) ??
                false;
          },
          // Remove by id, so it also works while the list is filtered.
          onDismissed: (direction) {
            setState(() => _entries.removeWhere((e) => e.id == entry.id));
            saveEntries(_entries);
          },
          // Tap a card to open it
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openEditScreen(entry),
            child: EntryCard(entry: entry, highlight: _searchQuery),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade700,
      appBar: AppBar(
        title: const Text('Memory Cards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search memories...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                // Clear button, only while something is typed
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(child: _buildFeed()),
        ],
          ),
          // Pirate token button, bottom-left corner
          Positioned(
            left: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: null,
              onPressed: _tryPirateToken,
              tooltip: 'Try for the pirate token',
              child: const PirateTokenIcon(size: 36),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateScreen,
        tooltip: 'Add memory',
        child: const Icon(Icons.add),
      ),
    );
  }
}
