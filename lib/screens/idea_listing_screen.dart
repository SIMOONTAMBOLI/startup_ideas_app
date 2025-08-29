import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/idea_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/idea_card.dart';
import '../models/idea.dart';

class IdeaListingScreen extends StatefulWidget {
  const IdeaListingScreen({super.key});

  @override
  State<IdeaListingScreen> createState() => _IdeaListingScreenState();
}

class _IdeaListingScreenState extends State<IdeaListingScreen> {
  String _sort = 'votes';
  String _query = '';

  Future<void> _refresh() async =>
      Provider.of<IdeaProvider>(context, listen: false).refresh();

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<IdeaProvider>(context);
    final themeProv = Provider.of<ThemeProvider>(context);
    List<Idea> items = [...prov.ideas];

    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      items = items
          .where(
            (i) =>
                i.name.toLowerCase().contains(q) ||
                i.tagline.toLowerCase().contains(q) ||
                i.description.toLowerCase().contains(q),
          )
          .toList();
    }

    if (_sort == 'votes') {
      items.sort((a, b) => b.votes.compareTo(a.votes));
    } else {
      items.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Ideas'),
        actions: [
          IconButton(
            icon: Icon(themeProv.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProv.toggleTheme(),
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'votes', child: Text('Sort: Votes')),
              PopupMenuItem(value: 'rating', child: Text('Sort: Rating')),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search ideas...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/submit'),
        icon: const Icon(Icons.add),
        label: const Text('Submit'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No ideas yet — submit one!')),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.only(top: 12, bottom: 88),
                itemCount: items.length,
                itemBuilder: (context, idx) => IdeaCard(idea: items[idx]),
              ),
      ),
    );
  }
}
