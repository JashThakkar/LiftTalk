import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  Stream<QuerySnapshot<Map<String, dynamic>>> _myWorkouts() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('workouts')
        .where('userId', isEqualTo: user.uid)
        .orderBy('date', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Progress Dashboard")),
      body: StreamBuilder(
        stream: _myWorkouts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No workouts logged yet."),
            );
          }

          // --- Calculate total stats ---
          int totalWorkouts = docs.length;
          int totalMinutes = 0;
          int totalSets = 0;

          for (final doc in docs) {
            final d = doc.data();

            final minutes = (d['duration'] as num?)?.toInt() ?? 0;
            final sets = (d['sets'] as num?)?.toInt() ?? 0;

            totalMinutes += minutes;
            totalSets += sets;
          }


          // --- Last 7 days ---
          DateTime now = DateTime.now();
          int last7 = docs.where((d) {
            DateTime date = DateTime.parse(d['date']);
            return now.difference(date).inDays <= 7;
          }).length;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Your Stats",
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                // TOTAL WORKOUTS
                _statCard(
                  title: "Total Workouts",
                  value: totalWorkouts.toString(),
                  color: Colors.blue,
                ),

                // TOTAL MINUTES
                _statCard(
                  title: "Total Minutes Exercised",
                  value: totalMinutes.toString(),
                  color: Colors.green,
                ),

                // TOTAL SETS
                _statCard(
                  title: "Total Sets Completed",
                  value: totalSets.toString(),
                  color: Colors.orange,
                ),

                // LAST 7 DAYS
                _statCard(
                  title: "Workouts in Last 7 Days",
                  value: last7.toString(),
                  color: Colors.purple,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard({required String title, required String value, required Color color}) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
