class Ritual {
  final String id;
  final String name;
  final String emoji;
  bool isDone;
  final DateTime date;
  String? note; // Fitur 6: Notes

  Ritual({
    required this.id,
    required this.name,
    required this.emoji,
    this.isDone = false,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'isDone': isDone,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory Ritual.fromJson(Map<String, dynamic> json) => Ritual(
    id: json['id'],
    name: json['name'],
    emoji: json['emoji'],
    isDone: json['isDone'] ?? false,
    date: DateTime.parse(json['date']),
    note: json['note'],
  );
}
