class User {
  final String name;
  final String email;
  int streakDays;
  int totalCompleted;

  User({
    required this.name,
    required this.email,
    this.streakDays = 1,
    this.totalCompleted = 0,
  });
}
