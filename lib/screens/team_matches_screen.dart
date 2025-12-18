import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TeamMatchesScreen extends StatelessWidget {
  final String teamId;
  final String teamName;

  const TeamMatchesScreen({
    super.key,
    required this.teamId,
    required this.teamName,
  });

  void _showAddOrEditMatchDialog({
    required BuildContext context,
    required CollectionReference matches,
    String? matchId,
    Map<String, dynamic>? initialData,
  }) {
    final TextEditingController opponentController = TextEditingController(
      text: initialData?['opponent'] ?? '',
    );
    final TextEditingController opponentScoreController = TextEditingController(
      text: initialData?['opponentScore']?.toString() ?? '',
    );
    final TextEditingController teamScoreController = TextEditingController(
      text: initialData?['teamScore']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(matchId == null ? 'Add Match' : 'Edit Match'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: opponentController,
                decoration: const InputDecoration(labelText: 'Opponent Name'),
              ),
              TextField(
                controller: opponentScoreController,
                decoration: const InputDecoration(labelText: 'Opponent Score'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: teamScoreController,
                decoration: const InputDecoration(labelText: 'Your Team Score'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final int opponentScore =
                    int.tryParse(opponentScoreController.text) ?? 0;
                final int teamScore =
                    int.tryParse(teamScoreController.text) ?? 0;

                final result = teamScore > opponentScore ? 'Win' : 'Loss';

                final matchData = {
                  'opponent': opponentController.text,
                  'opponentScore': opponentScore,
                  'teamScore': teamScore,
                  'result': result,
                };

                if (matchId == null) {
                  await matches.add(matchData);
                } else {
                  await matches.doc(matchId).update(matchData);
                }

                Navigator.pop(context);
              },
              child: Text(matchId == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final CollectionReference matches = FirebaseFirestore.instance
        .collection('teams')
        .doc(teamId)
        .collection('matches');

    return Scaffold(
      appBar: AppBar(
        title: Text('$teamName Matches'),
      ),
      body: StreamBuilder(
        stream: matches.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No matches available.'));
          }

          final matchDocs = snapshot.data!.docs;

          // Calculate total wins and losses
          final totalWins =
              matchDocs.where((doc) => doc['result'] == 'Win').length;
          final totalLosses = matchDocs.length - totalWins;
          final winPercentage =
              (totalWins / matchDocs.length * 100).toStringAsFixed(1);
          final lossPercentage =
              (totalLosses / matchDocs.length * 100).toStringAsFixed(1);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Wins: $totalWins',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text(
                              'Win Percentage: $winPercentage%',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Losses: $totalLosses',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            Text(
                              'Loss Percentage: $lossPercentage%',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: matchDocs.map((match) {
                    final data = match.data() as Map<String, dynamic>;

                    return ListTile(
                      title: Text(
                        '${data['opponent']} (Score: ${data['opponentScore']})',
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Team: ${data['teamScore']}'),
                          Text('Result: ${data['result']}'),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showAddOrEditMatchDialog(
                              context: context,
                              matches: matches,
                              matchId: match.id,
                              initialData: data,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => matches.doc(match.id).delete(),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOrEditMatchDialog(
          context: context,
          matches: matches,
        ),
        child: const Icon(Icons.add),
      ),
    );
  }                           
}               
