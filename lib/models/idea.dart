import 'package:uuid/uuid.dart';

class Idea {
  final String id;
  final String name;
  final String tagline;
  final String description;
  int rating;
  int votes;

  Idea({
    String? id,
    required this.name,
    required this.tagline,
    required this.description,
    this.rating = 0,
    this.votes = 0,
  }) : id = id ?? const Uuid().v4();

  factory Idea.fromJson(Map<String, dynamic> json) {
    return Idea(
      id: json['id'] as String?,
      name: json['name'] as String,
      tagline: json['tagline'] as String,
      description: json['description'] as String,
      rating: (json['rating'] as num).toInt(),
      votes: (json['votes'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'tagline': tagline,
    'description': description,
    'rating': rating,
    'votes': votes,
  };
}
