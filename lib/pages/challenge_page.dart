import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key});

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
      appBar: AppBar(title: const Text("Challenges")),
      body: StreamBuilder(
        stream: _myWorkouts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "No workouts yet.\n\nStart logging workouts to join challenges!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }

          // ---- Aggregate stats from workouts ----
          int totalWorkouts = docs.length;
          int totalSets = 0;
          int last7Workouts = 0;
          final now = DateTime.now();

          for (final doc in docs) {
            final d = doc.data();

            final sets = (d['sets'] as num?)?.toInt() ?? 0;
            totalSets += sets;

            final date = DateTime.tryParse((d['date'] ?? '').toString());
            if (date != null && now.difference(date).inDays <= 7) {
              last7Workouts++;
            }
          }

          // ---- Define a few simple challenges ----
          final challenges = [
            _ChallengeData(
              title: "Weekly Warrior",
              description: "Complete 3 workouts in the last 7 days.",
              current: last7Workouts,
              target: 3,
            ),
            _ChallengeData(
              title: "Consistency Starter",
              description: "Log 10 total workouts.",
              current: totalWorkouts,
              target: 10,
            ),
            _ChallengeData(
              title: "Set Master",
              description: "Complete 50 total sets across all workouts.",
              current: totalSets,
              target: 50,
            ),
          ];

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: challenges.length,
            itemBuilder: (_, i) {
              final c = challenges[i];
              return _challengeTile(c);
            },
          );
        },
      ),
    );
  }

  Widget _challengeTile(_ChallengeData c) {
    final progress = (c.current / c.target).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              c.description,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text(
              "${c.current}/${c.target}  •  $percent%",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengeData {
  final String title;
  final String description;
  final int current;
  final int target;

  _ChallengeData({
    required this.title,
    required this.description,
    required this.current,
    required this.target,
  });
}
