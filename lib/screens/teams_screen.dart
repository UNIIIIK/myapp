import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'team_matches_screen.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final CollectionReference teams =
      FirebaseFirestore.instance.collection('teams');

  void _showAddTeamDialog({String? teamId, Map<String, dynamic>? initialData}) {
    final TextEditingController teamNameController = TextEditingController(
      text: initialData?['name'] ?? '',
    );
    final TextEditingController teamCodeController = TextEditingController(
      text: initialData?['code'] ?? '',
    );
    final TextEditingController sportController = TextEditingController(
      text: initialData?['sport'] ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(teamId == null ? 'Add Team' : 'Edit Team'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: teamNameController,
                decoration: const InputDecoration(labelText: 'Team Name'),
              ),
              TextField(
                controller: teamCodeController,
                decoration: const InputDecoration(labelText: 'Team Code'),
              ),
              TextField(
                controller: sportController,
                decoration: const InputDecoration(labelText: 'Sport'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final data = {
                  'name': teamNameController.text,
                  'code': teamCodeController.text,
                  'sport': sportController.text,
                  'totalWins': initialData?['totalWins'] ?? 0,
                  'totalLosses': initialData?['totalLosses'] ?? 0,
                };

                if (teamId == null) {
                  teams.add(data);
                } else {
                  teams.doc(teamId).update(data);
                }

                Navigator.pop(context);
              },
              child: Text(teamId == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teams'),
      ),
      body: StreamBuilder(
        stream: teams.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No teams available.'));
          }

          return ListView(
            children: snapshot.data!.docs.map((team) {
              final data = team.data() as Map<String, dynamic>;

              return ListTile(
                title: Text(data['name']),
                subtitle:
                    Text('Code: ${data['code']} | Sport: ${data['sport']}'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TeamMatchesScreen(
                          teamId: team.id, teamName: data['name']),
                    ),
                  );
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showAddTeamDialog(
                          teamId: team.id, initialData: data),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => teams.doc(team.id).delete(),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTeamDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
