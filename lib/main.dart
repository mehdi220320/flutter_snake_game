import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Define Direction enum
enum Direction { up, down, left, right }

enum GameMode { freePlay, mission }

void main() {
  runApp(const MaterialApp(
    home: SnakeGameHome(),
    debugShowCheckedModeBanner: false,
  ));
}

class Mission {
  final int id;
  final String title;
  final String description;
  final int requiredScore;
  final Duration timeLimit;
  final int obstaclesCount;
  final bool hasRedBarriers;
  final bool hasMovingObstacles;
  final double snakeSpeed;
  final int foodCount;

  Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredScore,
    required this.timeLimit,
    required this.obstaclesCount,
    this.hasRedBarriers = false,
    this.hasMovingObstacles = false,
    required this.snakeSpeed,
    this.foodCount = 1,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'requiredScore': requiredScore,
        'timeLimit': timeLimit.inSeconds,
        'obstaclesCount': obstaclesCount,
        'hasRedBarriers': hasRedBarriers,
        'hasMovingObstacles': hasMovingObstacles,
        'snakeSpeed': snakeSpeed,
        'foodCount': foodCount,
      };

  factory Mission.fromJson(Map<String, dynamic> json) => Mission(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        requiredScore: json['requiredScore'],
        timeLimit: Duration(seconds: json['timeLimit']),
        obstaclesCount: json['obstaclesCount'],
        hasRedBarriers: json['hasRedBarriers'],
        hasMovingObstacles: json['hasMovingObstacles'],
        snakeSpeed: json['snakeSpeed'],
        foodCount: json['foodCount'] ?? 1,
      );
}

class MissionProgress {
  final int missionId;
  final bool isCompleted;
  final int highScore;
  final Duration bestTime;
  final DateTime? completionDate;

  MissionProgress({
    required this.missionId,
    required this.isCompleted,
    this.highScore = 0,
    this.bestTime = const Duration(),
    this.completionDate,
  });

  Map<String, dynamic> toJson() => {
        'missionId': missionId,
        'isCompleted': isCompleted,
        'highScore': highScore,
        'bestTime': bestTime.inSeconds,
        'completionDate': completionDate?.toIso8601String(),
      };

  factory MissionProgress.fromJson(Map<String, dynamic> json) =>
      MissionProgress(
        missionId: json['missionId'],
        isCompleted: json['isCompleted'],
        highScore: json['highScore'] ?? 0,
        bestTime: Duration(seconds: json['bestTime'] ?? 0),
        completionDate: json['completionDate'] != null
            ? DateTime.parse(json['completionDate'])
            : null,
      );
}

class GameData {
  static List<Mission> createMissions() {
    return [
      // First 3 Missions - Harder
      Mission(
        id: 1,
        title: "Rookie Challenge",
        description: "Immediate obstacle challenge",
        requiredScore: 20,
        timeLimit: const Duration(minutes: 2, seconds: 30),
        obstaclesCount: 4,
        snakeSpeed: 160,
      ),
      Mission(
        id: 2,
        title: "Obstacle Course",
        description: "Navigate through many obstacles",
        requiredScore: 30,
        timeLimit: const Duration(minutes: 2, seconds: 15),
        obstaclesCount: 6,
        snakeSpeed: 140,
      ),
      Mission(
        id: 3,
        title: "Speed Demon",
        description: "Fast snake with barriers",
        requiredScore: 40,
        timeLimit: const Duration(minutes: 2),
        obstaclesCount: 5,
        hasRedBarriers: true,
        snakeSpeed: 120,
      ),
      // ... rest of missions remain the same
      Mission(
        id: 4,
        title: "Time Pressure",
        description: "Complete faster",
        requiredScore: 50,
        timeLimit: const Duration(minutes: 1, seconds: 50),
        obstaclesCount: 6,
        hasRedBarriers: true,
        snakeSpeed: 110,
      ),
      Mission(
        id: 5,
        title: "First Challenge",
        description: "Prove your skills",
        requiredScore: 60,
        timeLimit: const Duration(minutes: 1, seconds: 40),
        obstaclesCount: 7,
        hasRedBarriers: true,
        snakeSpeed: 100,
      ),
      Mission(
        id: 6,
        title: "Speed Rush",
        description: "Faster snake, more pressure",
        requiredScore: 70,
        timeLimit: const Duration(minutes: 1, seconds: 35),
        obstaclesCount: 8,
        hasRedBarriers: true,
        snakeSpeed: 90,
      ),
      Mission(
        id: 7,
        title: "Maze Runner",
        description: "Navigate through obstacles",
        requiredScore: 80,
        timeLimit: const Duration(minutes: 1, seconds: 30),
        obstaclesCount: 9,
        snakeSpeed: 85,
      ),
      Mission(
        id: 8,
        title: "Red Alert",
        description: "Red barriers everywhere",
        requiredScore: 90,
        timeLimit: const Duration(minutes: 1, seconds: 25),
        obstaclesCount: 7,
        hasRedBarriers: true,
        snakeSpeed: 80,
      ),
      Mission(
        id: 9,
        title: "Quick Thinking",
        description: "Less time, more obstacles",
        requiredScore: 100,
        timeLimit: const Duration(minutes: 1, seconds: 20),
        obstaclesCount: 8,
        hasRedBarriers: true,
        snakeSpeed: 75,
      ),
      Mission(
        id: 10,
        title: "Halfway There",
        description: "First milestone",
        requiredScore: 110,
        timeLimit: const Duration(minutes: 1, seconds: 15),
        obstaclesCount: 9,
        hasRedBarriers: true,
        snakeSpeed: 70,
      ),
      Mission(
        id: 11,
        title: "Speed Master",
        description: "Very fast snake",
        requiredScore: 120,
        timeLimit: const Duration(minutes: 1, seconds: 10),
        obstaclesCount: 10,
        hasRedBarriers: true,
        snakeSpeed: 65,
      ),
      Mission(
        id: 12,
        title: "Barrier Hell",
        description: "Red barriers everywhere",
        requiredScore: 130,
        timeLimit: const Duration(minutes: 1, seconds: 5),
        obstaclesCount: 8,
        hasRedBarriers: true,
        snakeSpeed: 60,
      ),
      Mission(
        id: 13,
        title: "Obstacle Course",
        description: "Maximum obstacles",
        requiredScore: 140,
        timeLimit: const Duration(minutes: 1),
        obstaclesCount: 12,
        snakeSpeed: 55,
      ),
      Mission(
        id: 14,
        title: "Time Attack",
        description: "Race against time",
        requiredScore: 150,
        timeLimit: const Duration(seconds: 55),
        obstaclesCount: 9,
        hasRedBarriers: true,
        snakeSpeed: 50,
      ),
      Mission(
        id: 15,
        title: "Expert Level",
        description: "Combined challenges",
        requiredScore: 160,
        timeLimit: const Duration(seconds: 50),
        obstaclesCount: 11,
        hasRedBarriers: true,
        snakeSpeed: 45,
      ),
      Mission(
        id: 16,
        title: "Lightning Fast",
        description: "Extreme speed",
        requiredScore: 170,
        timeLimit: const Duration(seconds: 45),
        obstaclesCount: 10,
        hasRedBarriers: true,
        snakeSpeed: 40,
      ),
      Mission(
        id: 17,
        title: "Maze Master",
        description: "Complex obstacle layout",
        requiredScore: 180,
        timeLimit: const Duration(seconds: 40),
        obstaclesCount: 13,
        snakeSpeed: 35,
      ),
      Mission(
        id: 18,
        title: "Red Zone",
        description: "Mostly red barriers",
        requiredScore: 190,
        timeLimit: const Duration(seconds: 35),
        obstaclesCount: 9,
        hasRedBarriers: true,
        snakeSpeed: 30,
      ),
      Mission(
        id: 19,
        title: "Time Crisis",
        description: "Very limited time",
        requiredScore: 200,
        timeLimit: const Duration(seconds: 30),
        obstaclesCount: 11,
        hasRedBarriers: true,
        snakeSpeed: 25,
      ),
      Mission(
        id: 20,
        title: "Master Level",
        description: "Second milestone",
        requiredScore: 210,
        timeLimit: const Duration(seconds: 28),
        obstaclesCount: 12,
        hasRedBarriers: true,
        snakeSpeed: 22,
      ),
      Mission(
        id: 21,
        title: "Impossible Speed",
        description: "Snake moves at lightning speed",
        requiredScore: 220,
        timeLimit: const Duration(seconds: 26),
        obstaclesCount: 11,
        hasRedBarriers: true,
        snakeSpeed: 20,
      ),
      Mission(
        id: 22,
        title: "Barrier Maze",
        description: "Navigating through red barriers",
        requiredScore: 230,
        timeLimit: const Duration(seconds: 24),
        obstaclesCount: 10,
        hasRedBarriers: true,
        snakeSpeed: 18,
      ),
      Mission(
        id: 23,
        title: "Obstacle Overload",
        description: "Maximum number of obstacles",
        requiredScore: 240,
        timeLimit: const Duration(seconds: 22),
        obstaclesCount: 14,
        snakeSpeed: 16,
      ),
      Mission(
        id: 24,
        title: "Split Second",
        description: "Extremely limited time",
        requiredScore: 250,
        timeLimit: const Duration(seconds: 20),
        obstaclesCount: 11,
        hasRedBarriers: true,
        snakeSpeed: 14,
      ),
      Mission(
        id: 25,
        title: "Ultimate Test",
        description: "Combination of all challenges",
        requiredScore: 260,
        timeLimit: const Duration(seconds: 18),
        obstaclesCount: 13,
        hasRedBarriers: true,
        snakeSpeed: 12,
      ),
      Mission(
        id: 26,
        title: "Speed of Light",
        description: "Almost impossible to control",
        requiredScore: 270,
        timeLimit: const Duration(seconds: 16),
        obstaclesCount: 12,
        hasRedBarriers: true,
        snakeSpeed: 10,
      ),
      Mission(
        id: 27,
        title: "Death Maze",
        description: "Red barriers everywhere",
        requiredScore: 280,
        timeLimit: const Duration(seconds: 15),
        obstaclesCount: 10,
        hasRedBarriers: true,
        snakeSpeed: 9,
      ),
      Mission(
        id: 28,
        title: "Time Sprint",
        description: "Race against the clock",
        requiredScore: 290,
        timeLimit: const Duration(seconds: 14),
        obstaclesCount: 13,
        hasRedBarriers: true,
        snakeSpeed: 8,
      ),
      Mission(
        id: 29,
        title: "Perfect Run",
        description: "No room for mistakes",
        requiredScore: 300,
        timeLimit: const Duration(seconds: 13),
        obstaclesCount: 14,
        hasRedBarriers: true,
        snakeSpeed: 7,
      ),
      Mission(
        id: 30,
        title: "God Mode",
        description: "Third milestone",
        requiredScore: 310,
        timeLimit: const Duration(seconds: 12),
        obstaclesCount: 15,
        hasRedBarriers: true,
        snakeSpeed: 6,
      ),
      Mission(
        id: 31,
        title: "Impossible I",
        description: "Beyond human capabilities",
        requiredScore: 320,
        timeLimit: const Duration(seconds: 11),
        obstaclesCount: 13,
        hasRedBarriers: true,
        snakeSpeed: 5,
      ),
      Mission(
        id: 32,
        title: "Impossible II",
        description: "Even harder",
        requiredScore: 330,
        timeLimit: const Duration(seconds: 10),
        obstaclesCount: 14,
        hasRedBarriers: true,
        snakeSpeed: 4,
      ),
      Mission(
        id: 33,
        title: "Impossible III",
        description: "The challenge continues",
        requiredScore: 340,
        timeLimit: const Duration(seconds: 9),
        obstaclesCount: 15,
        hasRedBarriers: true,
        snakeSpeed: 3,
      ),
      Mission(
        id: 34,
        title: "Impossible IV",
        description: "Near impossible",
        requiredScore: 350,
        timeLimit: const Duration(seconds: 8),
        obstaclesCount: 16,
        hasRedBarriers: true,
        snakeSpeed: 2,
      ),
      Mission(
        id: 35,
        title: "Impossible V",
        description: "The ultimate test",
        requiredScore: 360,
        timeLimit: const Duration(seconds: 7),
        obstaclesCount: 17,
        hasRedBarriers: true,
        snakeSpeed: 1,
      ),
      Mission(
        id: 36,
        title: "Legend I",
        description: "For legends only",
        requiredScore: 370,
        timeLimit: const Duration(seconds: 6),
        obstaclesCount: 18,
        hasRedBarriers: true,
        snakeSpeed: 1,
      ),
      Mission(
        id: 37,
        title: "Legend II",
        description: "Master of snake",
        requiredScore: 380,
        timeLimit: const Duration(seconds: 5),
        obstaclesCount: 19,
        hasRedBarriers: true,
        snakeSpeed: 1,
      ),
      Mission(
        id: 38,
        title: "Legend III",
        description: "Snake god",
        requiredScore: 390,
        timeLimit: const Duration(seconds: 4),
        obstaclesCount: 20,
        hasRedBarriers: true,
        snakeSpeed: 1,
      ),
      Mission(
        id: 39,
        title: "Legend IV",
        description: "The final challenge",
        requiredScore: 395,
        timeLimit: const Duration(seconds: 3),
        obstaclesCount: 20,
        hasRedBarriers: true,
        hasMovingObstacles: true,
        snakeSpeed: 1,
      ),
      Mission(
        id: 40,
        title: "SNAKE MASTER",
        description: "The ultimate snake champion",
        requiredScore: 400,
        timeLimit: const Duration(seconds: 2),
        obstaclesCount: 20,
        hasRedBarriers: true,
        hasMovingObstacles: true,
        snakeSpeed: 1,
      ),
    ];
  }
}

class GameStorage {
  static const String _progressKey = 'mission_progress';
  static const String _currentMissionKey = 'current_mission';
  static const String _freePlayHighScoreKey = 'free_play_high_score';

  static Future<void> saveMissionProgress(MissionProgress progress) async {
    final prefs = await SharedPreferences.getInstance();

    // Get existing progress
    final progressList = await getMissionProgress();

    // Update or add new progress
    final index =
        progressList.indexWhere((p) => p.missionId == progress.missionId);
    if (index != -1) {
      progressList[index] = progress;
    } else {
      progressList.add(progress);
    }

    // Save to storage
    final jsonList = progressList.map((p) => p.toJson()).toList();
    await prefs.setString(_progressKey, jsonEncode(jsonList));
  }

  static Future<List<MissionProgress>> getMissionProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_progressKey);

    if (jsonString == null) return [];

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => MissionProgress.fromJson(json)).toList();
  }

  static Future<int> getCurrentMissionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_currentMissionKey) ?? 1;
  }

  static Future<void> setCurrentMissionId(int missionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentMissionKey, missionId);
  }

  static Future<int> getFreePlayHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_freePlayHighScoreKey) ?? 0;
  }

  static Future<void> setFreePlayHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_freePlayHighScoreKey, score);
  }

  static Future<void> resetAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
    await prefs.remove(_currentMissionKey);
    await prefs.remove(_freePlayHighScoreKey);
  }
}

class SnakeGameHome extends StatelessWidget {
  const SnakeGameHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E21),
              Color(0xFF1A1F38),
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Title with Glow Effect
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.withOpacity(0.8),
                      Colors.lightGreen.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Text(
                  'SNAKE GAME',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    shadows: [
                      Shadow(
                        blurRadius: 10,
                        color: Colors.black,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // Modern Buttons with Icons
              _buildModernButton(
                context,
                'FREE PLAY',
                Colors.green,
                Icons.play_arrow_rounded,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const SimpleSnakeGame(mode: GameMode.freePlay),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              _buildModernButton(
                context,
                'MISSION MODE',
                Colors.blue,
                Icons.flag,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MissionSelectionScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),

              // Game Stats Card
              FutureBuilder<int>(
                future: GameStorage.getFreePlayHighScore(),
                builder: (context, snapshot) {
                  final highScore = snapshot.data ?? 0;
                  return Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'GAME STATS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatCard(
                              Icons.star,
                              'High Score',
                              '$highScore',
                              Colors.yellow,
                            ),
                            _buildStatCard(
                              Icons.flag,
                              'Missions',
                              '40',
                              Colors.blue,
                            ),
                            _buildStatCard(
                              Icons.sports_esports,
                              'Modes',
                              '2',
                              Colors.green,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernButton(
    BuildContext context,
    String text,
    Color color,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.79,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color,
                  color.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(width: 15),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      IconData icon, String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class MissionSelectionScreen extends StatefulWidget {
  const MissionSelectionScreen({super.key});

  @override
  State<MissionSelectionScreen> createState() => _MissionSelectionScreenState();
}

class _MissionSelectionScreenState extends State<MissionSelectionScreen> {
  List<Mission> missions = [];
  List<MissionProgress> missionProgress = [];
  int currentMissionId = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    missions = GameData.createMissions();
    missionProgress = await GameStorage.getMissionProgress();
    currentMissionId = await GameStorage.getCurrentMissionId();
    setState(() {});
  }

  void _startMission(Mission mission) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MissionGameScreen(
          mission: mission,
          onMissionComplete: _onMissionComplete,
          onBackToMissions: () {
            Navigator.pop(context); // Close game screen
            _loadData(); // Reload progress
          },
        ),
      ),
    );
  }

  void _onMissionComplete(int missionId, int score, Duration timeTaken) {
    // Update progress
    final progress = MissionProgress(
      missionId: missionId,
      isCompleted: true,
      highScore: score,
      bestTime: timeTaken,
      completionDate: DateTime.now(),
    );

    GameStorage.saveMissionProgress(progress);

    // Unlock next mission if this one was completed
    if (missionId == currentMissionId) {
      final nextMissionId = missionId + 1;
      if (nextMissionId <= missions.length) {
        GameStorage.setCurrentMissionId(nextMissionId);
      }
    }

    // Reload data
    _loadData();
  }

  Color _getMissionColor(Mission mission, MissionProgress? progress) {
    if (mission.id < currentMissionId) {
      return Colors.green.withOpacity(0.8);
    } else if (mission.id == currentMissionId) {
      return Colors.blue.withOpacity(0.8);
    } else {
      return Colors.grey.withOpacity(0.3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E21),
              Color(0xFF1A1F38),
              Colors.black,
            ],
          ),
        ),
        child: Column(
          children: [
            // Modern Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child:
                              const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'MISSION SELECT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Mission: $currentMissionId',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Completed: ${missionProgress.where((p) => p.isCompleted).length}/40',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: () {
                            GameStorage.resetAllProgress().then((_) {
                              _loadData();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('All progress reset!'),
                                  backgroundColor: Colors.blue,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.withOpacity(0.8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reset All',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Mission Grid
            Expanded(
              child: missions.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.blue,
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.65,
                      ),
                      itemCount: missions.length,
                      itemBuilder: (context, index) {
                        final mission = missions[index];
                        final progress = missionProgress.firstWhere(
                          (p) => p.missionId == mission.id,
                          orElse: () => MissionProgress(
                            missionId: mission.id,
                            isCompleted: false,
                          ),
                        );

                        final isLocked = mission.id > currentMissionId;
                        final isCurrent = mission.id == currentMissionId;

                        return GestureDetector(
                          onTap: isLocked ? null : () => _startMission(mission),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getMissionColor(mission, progress),
                                  _getMissionColor(mission, progress)
                                      .withOpacity(0.7),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isCurrent
                                    ? Colors.blueAccent
                                    : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                                if (isCurrent)
                                  BoxShadow(
                                    color: Colors.blueAccent.withOpacity(0.5),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Mission Content
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Mission Number with Badge
                                      Container(
                                        width: 30,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.3),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.2),
                                            width: 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${mission.id}',
                                            style: TextStyle(
                                              color: isLocked
                                                  ? Colors.grey
                                                  : Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      // Mission Score
                                      Text(
                                        '${mission.requiredScore}',
                                        style: TextStyle(
                                          color: isLocked
                                              ? Colors.grey
                                              : Colors.yellow,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      // Time Icon
                                      Icon(
                                        Icons.timer,
                                        color: isLocked
                                            ? Colors.grey
                                            : Colors.white70,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),

                                // Status Badge
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isLocked
                                          ? Icons.lock
                                          : progress.isCompleted
                                              ? Icons.check_circle
                                              : isCurrent
                                                  ? Icons.play_arrow
                                                  : Icons.lock_open,
                                      color: isLocked
                                          ? Colors.grey
                                          : progress.isCompleted
                                              ? Colors.greenAccent
                                              : Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Bottom Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                border: Border(
                  top: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegendItem(Colors.green, 'Completed'),
                  _buildLegendItem(Colors.blue, 'Current'),
                  _buildLegendItem(Colors.grey, 'Locked'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class SimpleSnakeGame extends StatefulWidget {
  final GameMode mode;

  const SimpleSnakeGame({super.key, required this.mode});

  @override
  State<SimpleSnakeGame> createState() => _SimpleSnakeGameState();
}

class _SimpleSnakeGameState extends State<SimpleSnakeGame> {
  // Game variables
  static const int gridSize = 20;
  double cellSize = 20.0;

  List<Offset> snake = [
    const Offset(10, 10),
    const Offset(9, 10),
    const Offset(8, 10),
  ];

  Offset food = const Offset(5, 5);
  List<Offset> obstacles = [];
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  int score = 0;
  int highScore = 0;
  bool isPlaying = true;
  Timer? gameTimer;
  final Random random = Random();

  // Swipe detection
  Offset? _startSwipePosition;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _generateFood();
    _startGame();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadHighScore() async {
    highScore = await GameStorage.getFreePlayHighScore();
    setState(() {});
  }

  Future<void> _saveHighScore() async {
    if (score > highScore) {
      highScore = score;
      await GameStorage.setFreePlayHighScore(highScore);
    }
  }

  void _startGame() {
    gameTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (isPlaying) {
        _moveSnake();
      }
    });
  }

  void _moveSnake() {
    setState(() {
      direction = nextDirection;

      // Calculate new head position
      Offset newHead = snake.first;
      switch (direction) {
        case Direction.up:
          newHead = Offset(newHead.dx, newHead.dy - 1);
          break;
        case Direction.down:
          newHead = Offset(newHead.dx, newHead.dy + 1);
          break;
        case Direction.left:
          newHead = Offset(newHead.dx - 1, newHead.dy);
          break;
        case Direction.right:
          newHead = Offset(newHead.dx + 1, newHead.dy);
          break;
      }

      // Wall wrap around
      if (newHead.dx < 0) newHead = Offset(gridSize - 1, newHead.dy);
      if (newHead.dx >= gridSize) newHead = Offset(0, newHead.dy);
      if (newHead.dy < 0) newHead = Offset(newHead.dx, gridSize - 1);
      if (newHead.dy >= gridSize) newHead = Offset(newHead.dx, 0);

      // Check self collision
      for (int i = 1; i < snake.length; i++) {
        if (snake[i] == newHead) {
          _saveHighScore();
          isPlaying = false;
          gameTimer?.cancel();
          return;
        }
      }

      // Add new head
      snake.insert(0, newHead);

      // Check if snake ate food - +5 POINTS
      if (newHead == food) {
        score += 5;
        if (score > highScore) {
          _saveHighScore();
        }
        _generateFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _generateFood() {
    while (true) {
      final newFood = Offset(
        random.nextInt(gridSize).toDouble(),
        random.nextInt(gridSize).toDouble(),
      );

      bool onSnake = false;
      for (final segment in snake) {
        if (segment == newFood) {
          onSnake = true;
          break;
        }
      }

      if (!onSnake) {
        setState(() {
          food = newFood;
        });
        break;
      }
    }
  }

  void _handleSwipe(Direction newDirection) {
    if (!isPlaying) return;

    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) {
      return;
    }

    setState(() {
      nextDirection = newDirection;
    });
  }

  void _onPanStart(DragStartDetails details) {
    if (!isPlaying) return;
    _startSwipePosition = details.localPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!isPlaying || _startSwipePosition == null) return;

    final delta = details.localPosition - _startSwipePosition!;

    if (delta.distance > 20) {
      if (delta.dx.abs() > delta.dy.abs()) {
        if (delta.dx > 0) {
          _handleSwipe(Direction.right);
        } else {
          _handleSwipe(Direction.left);
        }
      } else {
        if (delta.dy > 0) {
          _handleSwipe(Direction.down);
        } else {
          _handleSwipe(Direction.up);
        }
      }
      _startSwipePosition = details.localPosition;
    }
  }

  void _restartGame() {
    setState(() {
      snake = [
        const Offset(10, 10),
        const Offset(9, 10),
        const Offset(8, 10),
      ];
      _generateFood();
      direction = Direction.right;
      nextDirection = Direction.right;
      score = 0;
      isPlaying = true;
    });
    gameTimer?.cancel();
    _startGame();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    cellSize = (screenWidth * 0.85) / gridSize;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E21),
              Color(0xFF1A1F38),
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),

                    // Score Display
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.withOpacity(0.3),
                            Colors.greenAccent.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.2)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'SCORE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            '$score',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  blurRadius: 5,
                                  color: Colors.black,
                                  offset: Offset(1, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // High Score
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.yellow.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'HIGH',
                            style: TextStyle(
                              color: Colors.yellow,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            '$highScore',
                            style: const TextStyle(
                              color: Colors.yellow,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Game Area
              Expanded(
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  child: Container(
                    color: Colors.transparent,
                    child: Center(
                      child: Container(
                        width: cellSize * gridSize,
                        height: cellSize * gridSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.green.withOpacity(0.8),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFF0A0E21),
                            ),
                            child: Stack(
                              children: [
                                // Background Pattern
                                /*Container(
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: _createGridPattern(),
                                      repeat: ImageRepeat.repeat,
                                      opacity: 0.1,
                                    ),
                                  ),
                                ),*/

                                // Game Paint
                                CustomPaint(
                                  painter: _GamePainter(
                                    snake: snake,
                                    food: food,
                                    cellSize: cellSize,
                                    isGameOver: !isPlaying,
                                  ),
                                ),

                                // Game Over Overlay
                                if (!isPlaying)
                                  Container(
                                    color: Colors.black.withOpacity(0.7),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'GAME OVER',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 36,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 2,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          Text(
                                            'Score: $score',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 24,
                                            ),
                                          ),
                                          if (score == highScore && score > 0)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                  top: 10),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 20,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.yellow
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                    color: Colors.yellow),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.star,
                                                      color: Colors.yellow),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'NEW HIGH SCORE!',
                                                    style: TextStyle(
                                                      color: Colors.yellow,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          const SizedBox(height: 30),
                                          ElevatedButton(
                                            onPressed: _restartGame,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 40,
                                                vertical: 15,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              elevation: 5,
                                            ),
                                            child: const Text(
                                              'PLAY AGAIN',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Controls Info
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SWIPE TO MOVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildControlInfo(
                            'Length', '${snake.length}', Icons.straighten),
                        _buildControlInfo('Speed', '150ms', Icons.speed),
                        _buildControlInfo('Food', '+5', Icons.restaurant),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlInfo(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /*ImageProvider _createGridPattern() {
    return const ColorFiltered(
      colorFilter: ColorFilter.mode(Colors.green, BlendMode.srcIn),
      child: AssetImage(''), // Empty for now, can add custom pattern
    );
  }*/
}

class _GamePainter extends CustomPainter {
  final List<Offset> snake;
  final Offset food;
  final double cellSize;
  final bool isGameOver;

  _GamePainter({
    required this.snake,
    required this.food,
    required this.cellSize,
    required this.isGameOver,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw background
    final Paint backgroundPaint = Paint()
      ..color = const Color(0xFF0A0E21)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    // Draw grid
    final Paint gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 0; i <= 20; i++) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        gridPaint,
      );
    }

    // Draw food with glow
    final Paint foodGlowPaint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(
      Offset(
        food.dx * cellSize + cellSize / 2,
        food.dy * cellSize + cellSize / 2,
      ),
      cellSize / 2,
      foodGlowPaint,
    );

    final Paint foodPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        food.dx * cellSize + cellSize / 2,
        food.dy * cellSize + cellSize / 2,
      ),
      cellSize / 2.5,
      foodPaint,
    );

    // Draw shine on food
    final Paint foodShinePaint = Paint()
      ..color = Colors.red[100]!
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        food.dx * cellSize + cellSize / 2 - cellSize / 8,
        food.dy * cellSize + cellSize / 2 - cellSize / 8,
      ),
      cellSize / 12,
      foodShinePaint,
    );

    // Draw snake
    for (int i = 0; i < snake.length; i++) {
      final segment = snake[i];
      final double progress = i / snake.length;

      final Color segmentColor = isGameOver
          ? Colors.red.withOpacity(0.8 - progress * 0.3)
          : Color.lerp(
              Colors.greenAccent,
              Colors.green[900]!,
              progress,
            )!;

      final Paint snakePaint = Paint()
        ..color = segmentColor
        ..style = PaintingStyle.fill;

      final RRect segmentRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          segment.dx * cellSize,
          segment.dy * cellSize,
          cellSize,
          cellSize,
        ),
        Radius.circular(i == 0 ? cellSize / 4 : cellSize / 6),
      );

      canvas.drawRRect(segmentRect, snakePaint);

      // Draw border
      final Paint borderPaint = Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      canvas.drawRRect(segmentRect, borderPaint);

      // Draw eyes on head
      if (i == 0) {
        final Paint eyePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 10,
          eyePaint,
        );

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + 2 * cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 10,
          eyePaint,
        );

        // Draw pupils
        final Paint pupilPaint = Paint()
          ..color = Colors.black
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 20,
          pupilPaint,
        );

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + 2 * cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 20,
          pupilPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MissionGameScreen extends StatefulWidget {
  final Mission mission;
  final Function(int missionId, int score, Duration timeTaken)
      onMissionComplete;
  final VoidCallback onBackToMissions;

  const MissionGameScreen({
    super.key,
    required this.mission,
    required this.onMissionComplete,
    required this.onBackToMissions,
  });

  @override
  State<MissionGameScreen> createState() => _MissionGameScreenState();
}

class _MissionGameScreenState extends State<MissionGameScreen> {
  static const int gridSize = 20;
  double cellSize = 20.0;

  List<Offset> snake = [
    const Offset(10, 10),
    const Offset(9, 10),
    const Offset(8, 10),
  ];

  List<Offset> foods = [];
  List<Offset> obstacles = [];
  List<Offset> redBarriers = [];
  List<Offset> movingObstacles = [];
  List<Direction> movingObstacleDirections = [];

  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  int score = 0;
  bool isPlaying = true;
  Timer? gameTimer;
  Timer? movingObstacleTimer;
  Timer? countdownTimer;
  Duration timeLeft = const Duration();
  final Random random = Random();

  Offset? _startSwipePosition;

  @override
  void initState() {
    super.initState();
    timeLeft = widget.mission.timeLimit;
    _initializeGame();
    _startGame();
    _startCountdown();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    movingObstacleTimer?.cancel();
    countdownTimer?.cancel();
    super.dispose();
  }

  void _initializeGame() {
    for (int i = 0; i < widget.mission.foodCount; i++) {
      _generateFood();
    }

    _generateObstacles();

    if (widget.mission.hasRedBarriers) {
      _generateRedBarriers();
    }

    if (widget.mission.hasMovingObstacles) {
      _generateMovingObstacles();
    }
  }

  void _startGame() {
    gameTimer = Timer.periodic(
      Duration(milliseconds: widget.mission.snakeSpeed.toInt()),
      (timer) {
        if (isPlaying) {
          _moveSnake();
        }
      },
    );

    if (widget.mission.hasMovingObstacles) {
      movingObstacleTimer = Timer.periodic(
        const Duration(milliseconds: 500),
        (timer) {
          if (isPlaying) {
            _moveObstacles();
          }
        },
      );
    }
  }

  void _startCountdown() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPlaying) {
        timer.cancel();
        return;
      }

      setState(() {
        timeLeft = timeLeft - const Duration(seconds: 1);
      });

      if (timeLeft.inSeconds <= 0) {
        timer.cancel();
        _gameOver('Time\'s up!');
      }
    });
  }

  void _moveSnake() {
    setState(() {
      direction = nextDirection;

      Offset newHead = snake.first;
      switch (direction) {
        case Direction.up:
          newHead = Offset(newHead.dx, newHead.dy - 1);
          break;
        case Direction.down:
          newHead = Offset(newHead.dx, newHead.dy + 1);
          break;
        case Direction.left:
          newHead = Offset(newHead.dx - 1, newHead.dy);
          break;
        case Direction.right:
          newHead = Offset(newHead.dx + 1, newHead.dy);
          break;
      }

      if (newHead.dx < 0) newHead = Offset(gridSize - 1, newHead.dy);
      if (newHead.dx >= gridSize) newHead = Offset(0, newHead.dy);
      if (newHead.dy < 0) newHead = Offset(newHead.dx, gridSize - 1);
      if (newHead.dy >= gridSize) newHead = Offset(newHead.dx, 0);

      for (int i = 1; i < snake.length; i++) {
        if (snake[i] == newHead) {
          _gameOver('Hit yourself!');
          return;
        }
      }

      for (final obstacle in obstacles) {
        if (obstacle == newHead) {
          _gameOver('Hit an obstacle!');
          return;
        }
      }

      for (final obstacle in movingObstacles) {
        if (obstacle == newHead) {
          _gameOver('Hit moving obstacle!');
          return;
        }
      }

      for (final barrier in redBarriers) {
        if (barrier == newHead) {
          _gameOver('Hit red barrier!');
          return;
        }
      }

      snake.insert(0, newHead);

      bool ateFood = false;
      for (final food in List.from(foods)) {
        if (newHead == food) {
          foods.remove(food);
          score += 5; // +5 points per food
          ateFood = true;

          if (score >= widget.mission.requiredScore) {
            _missionComplete();
            return;
          }

          _generateFood();
          break;
        }
      }

      if (!ateFood) {
        snake.removeLast();
      }
    });
  }

  void _moveObstacles() {
    setState(() {
      for (int i = 0; i < movingObstacles.length; i++) {
        Offset obstacle = movingObstacles[i];
        Direction obstacleDir = movingObstacleDirections[i];

        Offset newPos = obstacle;
        switch (obstacleDir) {
          case Direction.up:
            newPos = Offset(obstacle.dx, obstacle.dy - 1);
            break;
          case Direction.down:
            newPos = Offset(obstacle.dx, obstacle.dy + 1);
            break;
          case Direction.left:
            newPos = Offset(obstacle.dx - 1, obstacle.dy);
            break;
          case Direction.right:
            newPos = Offset(obstacle.dx + 1, obstacle.dy);
            break;
        }

        if (newPos.dx < 0 ||
            newPos.dx >= gridSize ||
            newPos.dy < 0 ||
            newPos.dy >= gridSize) {
          movingObstacleDirections[i] = _getRandomDirection();
        } else {
          movingObstacles[i] = newPos;
        }
      }
    });
  }

  Direction _getRandomDirection() {
    return Direction.values[random.nextInt(Direction.values.length)];
  }

  void _generateFood() {
    while (true) {
      final newFood = Offset(
        random.nextInt(gridSize).toDouble(),
        random.nextInt(gridSize).toDouble(),
      );

      bool onSnake = false;
      for (final segment in snake) {
        if (segment == newFood) {
          onSnake = true;
          break;
        }
      }

      bool onObstacle = false;
      for (final obstacle in obstacles) {
        if (obstacle == newFood) {
          onObstacle = true;
          break;
        }
      }

      bool onBarrier = false;
      for (final barrier in redBarriers) {
        if (barrier == newFood) {
          onBarrier = true;
          break;
        }
      }

      bool onMovingObstacle = false;
      for (final obstacle in movingObstacles) {
        if (obstacle == newFood) {
          onMovingObstacle = true;
          break;
        }
      }

      if (!onSnake && !onObstacle && !onBarrier && !onMovingObstacle) {
        setState(() {
          foods.add(newFood);
        });
        break;
      }
    }
  }

  void _generateObstacles() {
    obstacles.clear();

    for (int i = 0; i < widget.mission.obstaclesCount; i++) {
      Offset newObstacle;
      bool validPosition;

      do {
        validPosition = true;
        newObstacle = Offset(
          random.nextInt(gridSize).toDouble(),
          random.nextInt(gridSize).toDouble(),
        );

        for (final segment in snake) {
          if (segment == newObstacle) {
            validPosition = false;
            break;
          }
        }

        for (final food in foods) {
          if (food == newObstacle) {
            validPosition = false;
            break;
          }
        }

        for (final obstacle in obstacles) {
          if (obstacle == newObstacle) {
            validPosition = false;
            break;
          }
        }
      } while (!validPosition);

      obstacles.add(newObstacle);
    }
  }

  void _generateRedBarriers() {
    redBarriers.clear();

    for (int i = 0; i < gridSize; i++) {
      if (i % 3 == 0 && i < gridSize - 1) {
        redBarriers.add(Offset(i.toDouble(), (gridSize ~/ 2).toDouble()));
        redBarriers.add(Offset((gridSize ~/ 2).toDouble(), i.toDouble()));
      }
    }
  }

  void _generateMovingObstacles() {
    movingObstacles.clear();
    movingObstacleDirections.clear();

    for (int i = 0; i < 3; i++) {
      Offset newObstacle;
      bool validPosition;

      do {
        validPosition = true;
        newObstacle = Offset(
          random.nextInt(gridSize - 4) + 2.toDouble(),
          random.nextInt(gridSize - 4) + 2.toDouble(),
        );

        for (final segment in snake) {
          if (segment == newObstacle) {
            validPosition = false;
            break;
          }
        }

        for (final food in foods) {
          if (food == newObstacle) {
            validPosition = false;
            break;
          }
        }

        for (final obstacle in movingObstacles) {
          if (obstacle == newObstacle) {
            validPosition = false;
            break;
          }
        }
      } while (!validPosition);

      movingObstacles.add(newObstacle);
      movingObstacleDirections.add(_getRandomDirection());
    }
  }

  void _missionComplete() {
    gameTimer?.cancel();
    movingObstacleTimer?.cancel();
    countdownTimer?.cancel();

    final timeTaken = widget.mission.timeLimit - timeLeft;

    widget.onMissionComplete(widget.mission.id, score, timeTaken);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => MissionCompleteDialog(
        mission: widget.mission,
        score: score,
        timeTaken: timeTaken,
        onNextMission: _goToNextMission,
        onBackToMissions: _goBackToMissions,
      ),
    );
  }

  void _gameOver(String reason) {
    setState(() {
      isPlaying = false;
    });
    gameTimer?.cancel();
    movingObstacleTimer?.cancel();
    countdownTimer?.cancel();

    Future.delayed(const Duration(milliseconds: 300), () {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => GameOverDialog(
          mission: widget.mission,
          score: score,
          reason: reason,
          timeLeft: timeLeft,
          onRetry: _restartGame,
          onBackToMissions: _goBackToMissions,
        ),
      );
    });
  }

  void _handleSwipe(Direction newDirection) {
    if (!isPlaying) return;

    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) {
      return;
    }

    setState(() {
      nextDirection = newDirection;
    });
  }

  void _onPanStart(DragStartDetails details) {
    if (!isPlaying) return;
    _startSwipePosition = details.localPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!isPlaying || _startSwipePosition == null) return;

    final delta = details.localPosition - _startSwipePosition!;

    if (delta.distance > 20) {
      if (delta.dx.abs() > delta.dy.abs()) {
        if (delta.dx > 0) {
          _handleSwipe(Direction.right);
        } else {
          _handleSwipe(Direction.left);
        }
      } else {
        if (delta.dy > 0) {
          _handleSwipe(Direction.down);
        } else {
          _handleSwipe(Direction.up);
        }
      }
      _startSwipePosition = details.localPosition;
    }
  }

  void _goToNextMission() {
    Navigator.pop(context); // Close dialog
    Navigator.pop(context); // Go back to mission selection
  }

  void _goBackToMissions() {
    Navigator.pop(context); // Close dialog if open
    widget.onBackToMissions();
  }

  void _restartGame() {
    Navigator.pop(context); // Close dialog
    setState(() {
      snake = [
        const Offset(10, 10),
        const Offset(9, 10),
        const Offset(8, 10),
      ];
      foods.clear();
      obstacles.clear();
      redBarriers.clear();
      movingObstacles.clear();
      movingObstacleDirections.clear();
      direction = Direction.right;
      nextDirection = Direction.right;
      score = 0;
      isPlaying = true;
      timeLeft = widget.mission.timeLimit;
    });
    gameTimer?.cancel();
    movingObstacleTimer?.cancel();
    countdownTimer?.cancel();
    _initializeGame();
    _startGame();
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    cellSize = (screenWidth * 0.85) / gridSize;

    final minutes = timeLeft.inMinutes;
    final seconds = timeLeft.inSeconds % 60;
    final timeString =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final progress = score / widget.mission.requiredScore;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0E21),
              Color(0xFF1A1F38),
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: widget.onBackToMissions,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.2)),
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),

                        Column(
                          children: [
                            Text(
                              'Mission ${widget.mission.id}',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.mission.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),

                        const SizedBox(width: 40), // For balance
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Progress Bar and Stats
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        children: [
                          // Score and Time
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    'SCORE',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '$score/${widget.mission.requiredScore}',
                                    style: const TextStyle(
                                      color: Colors.yellow,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text(
                                    'TIME LEFT',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    timeString,
                                    style: TextStyle(
                                      color: timeLeft.inSeconds < 30
                                          ? Colors.red
                                          : Colors.green,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Progress Bar
                          Stack(
                            children: [
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.grey[800],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.blue),
                                minHeight: 10,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              if (progress > 0)
                                Positioned(
                                  left: (MediaQuery.of(context).size.width *
                                          0.7 *
                                          progress) -
                                      10,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blue.withOpacity(0.5),
                                          blurRadius: 5,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Game Area
              Expanded(
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  child: Container(
                    color: Colors.transparent,
                    child: Center(
                      child: Container(
                        width: cellSize * gridSize,
                        height: cellSize * gridSize,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 30,
                              spreadRadius: 2,
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.8),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              color: const Color(0xFF0A0E21),
                            ),
                            child: CustomPaint(
                              painter: _MissionGamePainter(
                                snake: snake,
                                foods: foods,
                                obstacles: obstacles,
                                redBarriers: redBarriers,
                                movingObstacles: movingObstacles,
                                cellSize: cellSize,
                                mission: widget.mission,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Game Info
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SWIPE TO CONTROL THE SNAKE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildGameLegend(Colors.green, 'Snake'),
                        _buildGameLegend(Colors.red, 'Food (+5)'),
                        _buildGameLegend(Colors.grey[700]!, 'Obstacle'),
                        if (widget.mission.hasRedBarriers)
                          _buildGameLegend(Colors.red[900]!, 'Barrier'),
                        if (widget.mission.hasMovingObstacles)
                          _buildGameLegend(Colors.purple, 'Moving'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameLegend(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _MissionGamePainter extends CustomPainter {
  final List<Offset> snake;
  final List<Offset> foods;
  final List<Offset> obstacles;
  final List<Offset> redBarriers;
  final List<Offset> movingObstacles;
  final double cellSize;
  final Mission mission;

  _MissionGamePainter({
    required this.snake,
    required this.foods,
    required this.obstacles,
    required this.redBarriers,
    required this.movingObstacles,
    required this.cellSize,
    required this.mission,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()
      ..color = const Color(0xFF0A0E21)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    final Paint gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (int i = 0; i <= 20; i++) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        gridPaint,
      );
    }

    for (final barrier in redBarriers) {
      final Paint barrierPaint = Paint()
        ..color = Colors.red[900]!.withOpacity(0.8)
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(
          barrier.dx * cellSize,
          barrier.dy * cellSize,
          cellSize,
          cellSize,
        ),
        barrierPaint,
      );

      final Paint barrierBorderPaint = Paint()
        ..color = Colors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(
        Rect.fromLTWH(
          barrier.dx * cellSize,
          barrier.dy * cellSize,
          cellSize,
          cellSize,
        ),
        barrierBorderPaint,
      );
    }

    for (final obstacle in obstacles) {
      final Paint obstaclePaint = Paint()
        ..color = Colors.grey[700]!
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(
          obstacle.dx * cellSize,
          obstacle.dy * cellSize,
          cellSize,
          cellSize,
        ),
        obstaclePaint,
      );

      final Paint obstacleBorderPaint = Paint()
        ..color = Colors.grey[900]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(
        Rect.fromLTWH(
          obstacle.dx * cellSize,
          obstacle.dy * cellSize,
          cellSize,
          cellSize,
        ),
        obstacleBorderPaint,
      );
    }

    for (final obstacle in movingObstacles) {
      final Paint obstaclePaint = Paint()
        ..color = Colors.purple
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(
          obstacle.dx * cellSize,
          obstacle.dy * cellSize,
          cellSize,
          cellSize,
        ),
        obstaclePaint,
      );

      final Paint obstacleBorderPaint = Paint()
        ..color = Colors.purple[900]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawRect(
        Rect.fromLTWH(
          obstacle.dx * cellSize,
          obstacle.dy * cellSize,
          cellSize,
          cellSize,
        ),
        obstacleBorderPaint,
      );
    }

    for (final food in foods) {
      final Paint foodPaint = Paint()
        ..color = Colors.red
        ..style = PaintingStyle.fill;

      final Paint foodGlowPaint = Paint()
        ..color = Colors.red.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      canvas.drawCircle(
        Offset(
          food.dx * cellSize + cellSize / 2,
          food.dy * cellSize + cellSize / 2,
        ),
        cellSize / 2,
        foodGlowPaint,
      );

      canvas.drawCircle(
        Offset(
          food.dx * cellSize + cellSize / 2,
          food.dy * cellSize + cellSize / 2,
        ),
        cellSize / 2.5,
        foodPaint,
      );
    }

    for (int i = 0; i < snake.length; i++) {
      final segment = snake[i];
      final double progress = i / snake.length;

      final Color color = Color.lerp(
        Colors.greenAccent,
        Colors.green[900]!,
        progress,
      )!;

      final Paint snakePaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final RRect segmentRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          segment.dx * cellSize,
          segment.dy * cellSize,
          cellSize,
          cellSize,
        ),
        Radius.circular(i == 0 ? cellSize / 4 : cellSize / 6),
      );

      canvas.drawRRect(segmentRect, snakePaint);

      if (i == 0) {
        final Paint eyePaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 10,
          eyePaint,
        );

        canvas.drawCircle(
          Offset(
            segment.dx * cellSize + 2 * cellSize / 3,
            segment.dy * cellSize + cellSize / 3,
          ),
          cellSize / 10,
          eyePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MissionCompleteDialog extends StatelessWidget {
  final Mission mission;
  final int score;
  final Duration timeTaken;
  final VoidCallback onNextMission;
  final VoidCallback onBackToMissions;

  const MissionCompleteDialog({
    super.key,
    required this.mission,
    required this.score,
    required this.timeTaken,
    required this.onNextMission,
    required this.onBackToMissions,
  });

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.withOpacity(0.9),
              Colors.blue[900]!,
            ],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.5),
              blurRadius: 40,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.star,
              color: Colors.yellow,
              size: 60,
            ),
            const SizedBox(height: 20),
            const Text(
              'MISSION COMPLETE!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    blurRadius: 5,
                    color: Colors.black,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              mission.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Stats Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  _buildStatRow('Score', '$score pts', Colors.yellow),
                  _buildStatRow(
                      'Required', '${mission.requiredScore} pts', Colors.green),
                  _buildStatRow(
                      'Time Taken', _formatDuration(timeTaken), Colors.cyan),
                  _buildStatRow(
                      'Time Left',
                      _formatDuration(mission.timeLimit - timeTaken),
                      Colors.red),
                  _buildStatRow(
                      'Obstacles', '${mission.obstaclesCount}', Colors.orange),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Buttons
            Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onNextMission,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'NEXT MISSION',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onBackToMissions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'BACK TO MISSIONS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class GameOverDialog extends StatelessWidget {
  final Mission mission;
  final int score;
  final String reason;
  final Duration timeLeft;
  final VoidCallback onRetry;
  final VoidCallback onBackToMissions;

  const GameOverDialog({
    super.key,
    required this.mission,
    required this.score,
    required this.reason,
    required this.timeLeft,
    required this.onRetry,
    required this.onBackToMissions,
  });

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = score / mission.requiredScore;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        // width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.red.withOpacity(0.9),
              Colors.red[900]!,
            ],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.5),
              blurRadius: 40,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.warning,
              color: Colors.white,
              size: 60,
            ),
            const SizedBox(height: 20),
            const Text(
              'MISSION FAILED',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    blurRadius: 5,
                    color: Colors.black,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              reason,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),

            // Stats Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  _buildStatRow('Score', '$score pts', Colors.yellow),
                  _buildStatRow(
                      'Required', '${mission.requiredScore} pts', Colors.green),
                  _buildStatRow('Progress',
                      '${(progress * 100).toStringAsFixed(1)}%', Colors.cyan),
                  _buildStatRow(
                      'Time Left', _formatDuration(timeLeft), Colors.orange),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Progress Bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[800],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.yellow),
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
            ),

            const SizedBox(height: 30),

            // Buttons
            Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'TRY AGAIN',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onBackToMissions,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'BACK TO MISSIONS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
