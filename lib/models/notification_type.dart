enum TimerNotificationType {
  sound('Sound'),
  vibration('Vibration'),
  banner('Alert Banner');

  const TimerNotificationType(this.label);
  final String label;
}
