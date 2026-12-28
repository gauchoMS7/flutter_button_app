import 'package:flutter/material.dart';

import 'notification_type.dart';
import 'timer_button_type.dart';
import 'timer_category.dart';

class TimerPreset {
  const TimerPreset({
    required this.id,
    required this.name,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.category,
    required this.icon,
    required this.notificationTypes,
    required this.buttonType,
    this.iconAsset,
    this.backgroundGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF1E1B2E), Color(0xFF12101C)],
    ),
    this.accentColor = Colors.deepPurpleAccent,
  });

  final String id;
  final String name;
  final int hours;
  final int minutes;
  final int seconds;
  final TimerCategory category;
  final IconData icon;
  final String? iconAsset;
  final Set<TimerNotificationType> notificationTypes;
  final TimerButtonType buttonType;
  final Gradient backgroundGradient;
  final Color accentColor;

  Duration get duration =>
      Duration(hours: hours, minutes: minutes, seconds: seconds);

  static const List<IconOption> iconOptions = [
    IconOption(
      label: 'Standard',
      icon: Icons.tune,
      assetPath: 'assets/icons/standard.png',
    ),
    IconOption(
      label: 'Chess Knight',
      icon: Icons.sports_esports,
      assetPath: 'assets/icons/chess_knight.png',
    ),
    IconOption(
      label: 'Blitz Bolt',
      icon: Icons.bolt,
      assetPath: 'assets/icons/chess_blitz.png',
    ),
    IconOption(
      label: 'Focus',
      icon: Icons.psychology,
      assetPath: 'assets/icons/focus.png',
    ),
    IconOption(
      label: 'Workout',
      icon: Icons.fitness_center,
      assetPath: 'assets/icons/workout.png',
    ),
  ];

  static final List<TimerPreset> defaults = [
    TimerPreset(
      id: 'standard_default',
      name: 'Standard',
      hours: 0,
      minutes: 0,
      seconds: 30,
      category: TimerCategory.standard,
      icon: Icons.tune,
      notificationTypes: {TimerNotificationType.sound},
      buttonType: TimerButtonType.pauseResume,
    ),
    TimerPreset(
      id: 'chess_classical_blitz',
      name: 'Chess Classical Blitz',
      hours: 0,
      minutes: 5,
      seconds: 0,
      category: TimerCategory.game,
      icon: Icons.sports_esports,
      iconAsset: 'assets/icons/chess_knight.png',
      notificationTypes: {
        TimerNotificationType.sound,
        TimerNotificationType.vibration,
      },
      buttonType: TimerButtonType.resumeReset,
      backgroundGradient: const LinearGradient(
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
      category: TimerCategory.game,
      icon: Icons.bolt,
      iconAsset: 'assets/icons/chess_blitz.png',
      notificationTypes: {TimerNotificationType.vibration},
      buttonType: TimerButtonType.resumeReset,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF232526), Color(0xFF414345)],
      ),
      accentColor: Colors.lightBlueAccent,
    ),
  ];
}

class IconOption {
  const IconOption({
    required this.label,
    required this.icon,
    required this.assetPath,
  });

  final String label;
  final IconData icon;
  final String assetPath;
}
