import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/idea_provider.dart';
import '../widgets/idea_card.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<IdeaProvider>(context);
    final byVotes = prov.topIdeas(5);
    final byRating = [...prov.ideas]
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Top by Votes'),
            Tab(text: 'Top by Rating'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          byVotes.isEmpty
              ? const Center(child: Text('No ideas yet.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: byVotes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final idea = byVotes[idx];
                    final medal = idx == 0
                        ? '🥇'
                        : idx == 1
                        ? '🥈'
                        : idx == 2
                        ? '🥉'
                        : '⭐';
                    final color = idx == 0
                        ? Colors.amber
                        : idx == 1
                        ? Colors.grey
                        : idx == 2
                        ? Colors.brown
                        : Colors.blueGrey;
                    return Stack(
                      children: [
                        IdeaCard(idea: idea),
                        Positioned(
                          left: 12,
                          top: 12,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: color,
                            child: Text(medal),
                          ),
                        ),
                      ],
                    );
                  },
                ),
          byRating.isEmpty
              ? const Center(child: Text('No ideas yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: byRating.length < 5 ? byRating.length : 5,
                  itemBuilder: (context, idx) {
                    final idea = byRating[idx];
                    final medal = idx == 0
                        ? '🥇'
                        : idx == 1
                        ? '🥈'
                        : idx == 2
                        ? '🥉'
                        : '⭐';
                    final color = idx == 0
                        ? Colors.amber
                        : idx == 1
                        ? Colors.grey
                        : idx == 2
                        ? Colors.brown
                        : Colors.blueGrey;
                    return Stack(
                      children: [
                        IdeaCard(idea: idea),
                        Positioned(
                          left: 12,
                          top: 12,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: color,
                            child: Text(medal),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ],
      ),
    );
  }
}
