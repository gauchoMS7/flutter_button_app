enum TimerButtonType {
  pauseResume('Pause / Resume'),
  reset('Reset'),
  resumeReset('Resume / Reset');

  const TimerButtonType(this.label);
  final String label;
}
