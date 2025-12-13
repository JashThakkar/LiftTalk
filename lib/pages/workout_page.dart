import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _typeCtrl = TextEditingController(text: "Strength");
  final _durationCtrl = TextEditingController();
  final _setsCtrl = TextEditingController();

  bool _saving = false;

  final _auth = FirebaseAuth.instance;
  final _workouts = FirebaseFirestore.instance.collection('workouts');

  String _firstName = "Unknown"; // Default value

  @override
  void initState() {
    super.initState();
    _loadFirstName();
  }

  Future<void> _loadFirstName() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snap = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

    final data = snap.data();
    if (data == null) return;

    setState(() {
      _firstName = (data['firstName'] ?? "Unknown").toString();
    });
  }

  Future<void> _saveWorkout() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    await _workouts.add({
      'userId': user.uid,
      'firstName': _firstName,
      'title': _titleCtrl.text.trim(),
      'type': _typeCtrl.text.trim(),
      'duration': int.tryParse(_durationCtrl.text) ?? 0,
      'sets': int.tryParse(_setsCtrl.text) ?? 0,
      'date': DateTime.now().toIso8601String(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    _titleCtrl.clear();
    _durationCtrl.clear();
    _setsCtrl.clear();

    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Workout logged!")),
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _recentWorkouts() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _workouts
        .where("userId", isEqualTo: user.uid)
        .limit(20)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Log Workout")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// FORM
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: "Workout Title"),
                    validator: (v) =>
                    v == null || v.isEmpty ? "Required" : null,
                  ),
                  TextFormField(
                    controller: _typeCtrl,
                    decoration: const InputDecoration(labelText: "Type (Strength/Cardio)"),
                  ),
                  TextFormField(
                    controller: _durationCtrl,
                    decoration: const InputDecoration(labelText: "Duration (minutes)"),
                    keyboardType: TextInputType.number,
                  ),
                  TextFormField(
                    controller: _setsCtrl,
                    decoration: const InputDecoration(labelText: "Total Sets"),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveWorkout,
                      child: Text(_saving ? "Saving..." : "Save Workout"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Recent Workouts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            /// LIST OF WORKOUTS
            Expanded(
              child: StreamBuilder(
                stream: _recentWorkouts(),
                builder: (context, snapshot) {
                  debugPrint(
                      "RECENT WORKOUTS -> state=${snapshot.connectionState} "
                          "hasData=${snapshot.hasData} hasError=${snapshot.hasError} "
                          "error=${snapshot.error}"
                  );

                  if (snapshot.hasError) {
                    return Center(
                      child: Text("Error: ${snapshot.error}"),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(child: Text("No workouts logged yet."));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final d = docs[i].data();
                      return Card(
                        child: ListTile(
                          title: Text(d['title']),
                          subtitle: Text("${d['type']} • ${d['duration']} min • ${d['sets']} sets"),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
