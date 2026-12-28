import 'notification_type.dart';
import 'timer_button_type.dart';
import 'timer_category.dart';
import 'timer_preset.dart';

class CalendarEventDraft {
  const CalendarEventDraft({
    required this.title,
    required this.duration,
    this.description = '',
  });

  final String title;
  final Duration duration;
  final String description;
}

class CalendarTimerImporter {
  static TimerPreset toSetupPreset(CalendarEventDraft event) {
    final lower = event.description.toLowerCase();

    final notifications = <TimerNotificationType>{};
    if (lower.contains('sound')) notifications.add(TimerNotificationType.sound);
    if (lower.contains('vibration') || lower.contains('vibrate')) {
      notifications.add(TimerNotificationType.vibration);
    }
    if (lower.contains('banner') || lower.contains('alert')) {
      notifications.add(TimerNotificationType.banner);
    }
    if (notifications.isEmpty) {
      notifications.add(TimerNotificationType.sound);
    }

    final iconOption = TimerPreset.iconOptions.firstWhere(
      (opt) => lower.contains(opt.label.toLowerCase()),
      orElse: () => TimerPreset.iconOptions.first,
    );

    final totalSeconds = event.duration.inSeconds.clamp(0, 24 * 3600 - 1);

    return TimerPreset(
      id: 'cal_${DateTime.now().microsecondsSinceEpoch}',
      name: event.title,
      hours: totalSeconds ~/ 3600,
      minutes: (totalSeconds % 3600) ~/ 60,
      seconds: totalSeconds % 60,
      category: TimerCategory.standard,
      icon: iconOption.icon,
      iconAsset: iconOption.assetPath,
      notificationTypes: notifications,
      buttonType: TimerButtonType.pauseResume,
    );
  }
}
