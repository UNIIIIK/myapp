class Match {
  final String id;
  final String opponent;
  final String result;

  Match({
    required this.id,
    required this.opponent,
    required this.result,
  });

  factory Match.fromFirestore(Map<String, dynamic> data, String id) {
    return Match(
      id: id,
      opponent: data['opponent'] ?? 'Unknown Opponent',
      result: data['result'] ?? 'Unknown Result',
    );
  }
}
