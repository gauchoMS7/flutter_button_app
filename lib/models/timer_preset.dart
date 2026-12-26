import 'package:flutter/material.dart';

class TimerPreset {
  const TimerPreset({
    required this.id,
    required this.name,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.backgroundGradient,
    this.accentColor = Colors.deepPurple,
  });

  final String id;
  final String name;
  final int hours;
  final int minutes;
  final int seconds;
  final Gradient backgroundGradient;
  final Color accentColor;

  static const List<TimerPreset> defaults = [
    TimerPreset(
      id: 'standard',
      name: 'Standard',
      hours: 0,
      minutes: 0,
      seconds: 0,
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
      backgroundGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3A1C71), Color(0xFFD76D77)],
      ),
      accentColor: Colors.amberAccent,
    ),
  ];
}
