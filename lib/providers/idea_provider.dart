import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/idea.dart';

class IdeaProvider with ChangeNotifier {
  final List<Idea> _ideas = [];
  final Set<String> _votedIds = <String>{};
  static const _ideasKey = 'ideas';
  static const _votedKey = 'voted_ideas';

  List<Idea> get ideas => List.unmodifiable(_ideas);

  IdeaProvider() {
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_ideasKey);
      final voted = prefs.getStringList(_votedKey);

      _ideas.clear();
      if (list != null) {
        _ideas.addAll(list.map((s) => Idea.fromJson(jsonDecode(s))));
      }

      _votedIds.clear();
      if (voted != null) _votedIds.addAll(voted);

      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _ideas.map((i) => jsonEncode(i.toJson())).toList();
    await prefs.setStringList(_ideasKey, list);
    await prefs.setStringList(_votedKey, _votedIds.toList());
  }

  void addIdea(Idea idea) {
    idea.rating = Random().nextInt(101); // 0-100
    _ideas.add(idea);
    _saveAll();
    notifyListeners();
  }

  /// Returns true if upvote succeeded; false if already voted or not found
  Future<bool> upvoteIdea(String id) async {
    if (_votedIds.contains(id)) return false;
    final idx = _ideas.indexWhere((i) => i.id == id);
    if (idx == -1) return false;
    _ideas[idx].votes++;
    _votedIds.add(id);
    await _saveAll();
    notifyListeners();
    return true;
  }

  bool hasVoted(String id) => _votedIds.contains(id);

  void sortIdeas(String sortBy) {
    if (sortBy == 'votes') {
      _ideas.sort((a, b) => b.votes.compareTo(a.votes));
    } else if (sortBy == 'rating') {
      _ideas.sort((a, b) => b.rating.compareTo(a.rating));
    }
    notifyListeners();
  }

  List<Idea> topIdeas(int count) {
    final copy = [..._ideas];
    copy.sort((a, b) => b.votes.compareTo(a.votes));
    return copy.take(count).toList();
  }

  Future<void> refresh() async => _loadAll();

  Future<void> resetAll() async {
    _ideas.clear();
    _votedIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ideasKey);
    await prefs.remove(_votedKey);
    notifyListeners();
  }
}
