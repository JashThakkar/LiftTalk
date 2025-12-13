import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  Stream<QuerySnapshot<Map<String, dynamic>>> _allWorkouts() {
    return FirebaseFirestore.instance
        .collection('workouts')
        .orderBy('date', descending: true)
        .limit(50)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Social Feed")),
      body: StreamBuilder(
        stream: _allWorkouts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No activity yet."),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data();
              final title = d['title'] ?? 'Workout';
              final name = (d['firstName'] ?? 'admin').toString();
              final type = d['type'] ?? '';
              final mins = d['duration'] ?? 0;
              final sets = d['sets'] ?? 0;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.fitness_center),
                  ),
                  title: Text("$name • $title"),
                  subtitle: Text("$type • $mins min • $sets sets"),
                  trailing: Text(
                    _formatDate(d['date']),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static String _formatDate(String? isoString) {
    if (isoString == null) return "";
    try {
      final date = DateTime.parse(isoString);
      return "${date.month}/${date.day}/${date.year}";
    } catch (_) {
      return "";
    }
  }
}
