import 'package:flutter/material.dart';

class TimerPreset {
  const TimerPreset({
    required this.id,
    required this.name,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.backgroundGradient,
    required this.icon,
    this.iconAsset,
    this.accentColor = Colors.deepPurple,
  });

  final String id;
  final String name;
  final int hours;
  final int minutes;
  final int seconds;
  final Gradient backgroundGradient;
  final IconData icon;
  final String? iconAsset;
  final Color accentColor;

  static const List<TimerPreset> defaults = [
    TimerPreset(
      id: 'standard',
      name: 'Standard',
      hours: 0,
      minutes: 0,
      seconds: 0,
      icon: Icons.tune,
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1E1B2E), Color(0xFF12101C)],
      ),
      accentColor: Colors.deepPurpleAccent,
    ),
    TimerPreset(
      id: 'chess_classical_blitz',
      name: 'Chess Classical Blitz',
      hours: 0,
      minutes: 5,
      seconds: 0,
      icon: Icons.sports_esports,
      iconAsset: 'assets/icons/chess_knight.png',
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF232526), Color(0xFF414345)],
      ),
      accentColor: Colors.lightBlueAccent,
    ),
    TimerPreset(
      id: 'chess_modern_blitz',
      name: 'Chess Modern Blitz',
      hours: 0,
      minutes: 3,
      seconds: 0,
      icon: Icons.bolt,
      iconAsset: 'assets/icons/chess_blitz.png',
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF232526), Color(0xFF414345)],
      ),
      accentColor: Colors.lightBlueAccent,
    ),
    TimerPreset(
      id: 'focus',
      name: 'Deep Focus',
      hours: 0,
      minutes: 25,
      seconds: 0,
      icon: Icons.psychology,
      backgroundGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
      ),
      accentColor: Colors.tealAccent,
    ),
    TimerPreset(
      id: 'workout',
      name: 'Workout',
      hours: 0,
      minutes: 1,
      seconds: 30,
      icon: Icons.fitness_center,
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3A1C71), Color(0xFFD76D77)],
      ),
      accentColor: Colors.amberAccent,
    ),
  ];
}
