class Team {
  final String id;
  final String name;
  final String sport;
  final int totalWins;
  final int totalLosses;

  Team({
    required this.id,
    required this.name,
    required this.sport,
    required this.totalWins,
    required this.totalLosses,
  });

  factory Team.fromFirestore(Map<String, dynamic> data, String id) {
    return Team(
      id: id,
      name: data['name'] ?? 'Unknown',
      sport: data['sport'] ?? 'Unknown',
      totalWins: data['totalWins'] ?? 0,
      totalLosses: data['totalLosses'] ?? 0,
    );
  }
}
