import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'feed_page.dart';
import 'workout_page.dart';
import 'challenge_page.dart';
import 'progress_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  final List<Widget> pages = const [
    FeedPage(),
    WorkoutPage(),
    ChallengePage(),
    ProgressPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout App"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
        ],
      ),

      // THE ACTIVE PAGE
      body: pages[_index],

      // THE BOTTOM NAV BAR
      bottomNavigationBar: BottomNavigationBar(
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),

  backgroundColor: Colors.white,          // NAV BAR BACKGROUND
  selectedItemColor: Colors.purple,       // ACTIVE TAB COLOR
  unselectedItemColor: Colors.grey,       // INACTIVE TAB COLOR
  showUnselectedLabels: true,             // SHOW LABELS ALWAYS
  type: BottomNavigationBarType.fixed,    // PREVENT SHIFTING

  items: const [
    BottomNavigationBarItem(
      icon: Icon(Icons.rss_feed),
      label: "Feed",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.fitness_center),
      label: "Workout",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.sports_martial_arts),
      label: "Challenges",
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.show_chart),
      label: "Progress",
    ),
  ],
),

    );
  }
}
