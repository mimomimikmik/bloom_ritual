import 'ritual.dart';

class RitualBundle {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final List<Ritual> rituals;

  RitualBundle({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.rituals,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'emoji': emoji,
      'rituals':
          rituals.map((r) => r.toMap()).toList(), // Asumsi Ritual punya toMap
    };
  }

  factory RitualBundle.fromMap(Map<String, dynamic> map) {
    return RitualBundle(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      emoji: map['emoji'],
      rituals: (map['rituals'] as List)
          .map((r) => Ritual.fromMap(r)) // Asumsi Ritual punya fromMap
          .toList(),
    );
  }
}
