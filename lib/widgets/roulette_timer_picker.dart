import 'package:flutter/material.dart';

class TimerDuration {
  const TimerDuration({
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  final int hours;
  final int minutes;
  final int seconds;

  String get formatted =>
      '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

class RouletteTimerPicker extends StatefulWidget {
  const RouletteTimerPicker({
    super.key,
    this.initialHours = 0,
    this.initialMinutes = 0,
    this.initialSeconds = 0,
    this.maxHours = 23,
    this.accentColor = Colors.deepPurpleAccent,
    this.onChanged,
  });

  final int initialHours;
  final int initialMinutes;
  final int initialSeconds;
  final int maxHours;
  final Color accentColor;
  final ValueChanged<TimerDuration>? onChanged;

  @override
  State<RouletteTimerPicker> createState() => RouletteTimerPickerState();
}

class RouletteTimerPickerState extends State<RouletteTimerPicker> {
  late FixedExtentScrollController _hoursController;
  late FixedExtentScrollController _minutesController;
  late FixedExtentScrollController _secondsController;

  late int _hours;
  late int _minutes;
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void didUpdateWidget(covariant RouletteTimerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialHours != widget.initialHours ||
        oldWidget.initialMinutes != widget.initialMinutes ||
        oldWidget.initialSeconds != widget.initialSeconds) {
      _disposeControllers();
      _initControllers();
    }
  }

  void _initControllers() {
    _hours = widget.initialHours.clamp(0, widget.maxHours);
    _minutes = widget.initialMinutes.clamp(0, 59);
    _seconds = widget.initialSeconds.clamp(0, 59);

    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
    _secondsController = FixedExtentScrollController(initialItem: _seconds);
  }

  void _disposeControllers() {
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void setDuration(TimerDuration duration, {bool animate = true}) {
    final targetHours = duration.hours.clamp(0, widget.maxHours);
    final targetMinutes = duration.minutes.clamp(0, 59);
    final targetSeconds = duration.seconds.clamp(0, 59);

    _hours = targetHours;
    _minutes = targetMinutes;
    _seconds = targetSeconds;

    if (animate) {
      _hoursController.animateToItem(
        targetHours,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _minutesController.animateToItem(
        targetMinutes,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      _secondsController.animateToItem(
        targetSeconds,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _hoursController.jumpToItem(targetHours);
      _minutesController.jumpToItem(targetMinutes);
      _secondsController.jumpToItem(targetSeconds);
    }
    setState(() {});
  }

  void resetToPreset() {
    setDuration(
      TimerDuration(
        hours: widget.initialHours,
        minutes: widget.initialMinutes,
        seconds: widget.initialSeconds,
      ),
    );
  }

  void _notifyChange() {
    widget.onChanged?.call(
      TimerDuration(hours: _hours, minutes: _minutes, seconds: _seconds),
    );
  }

  Widget _buildColumn({
    required String header,
    required int itemCount,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            header,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 170,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 46,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: widget.accentColor.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: controller,
                  itemExtent: 46,
                  diameterRatio: 1.35,
                  perspective: 0.004,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: onSelectedItemChanged,
                  childDelegate: ListWheelChildLoopingListDelegate(
                    children: List.generate(itemCount, (index) {
                      final isSelected =
                          (header == 'Hours' && index == _hours) ||
                          (header == 'Minutes' && index == _minutes) ||
                          (header == 'Seconds' && index == _seconds);
                      return Center(
                        child: Text(
                          index.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white54,
                            fontSize: isSelected ? 28 : 22,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColon() {
    return const Padding(
      padding: EdgeInsets.only(top: 26),
      child: Text(
        ':',
        style: TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildColumn(
              header: 'Hours',
              itemCount: widget.maxHours + 1,
              controller: _hoursController,
              onSelectedItemChanged: (value) {
                setState(() => _hours = value);
                _notifyChange();
              },
            ),
            _buildColon(),
            _buildColumn(
              header: 'Minutes',
              itemCount: 60,
              controller: _minutesController,
              onSelectedItemChanged: (value) {
                setState(() => _minutes = value);
                _notifyChange();
              },
            ),
            _buildColon(),
            _buildColumn(
              header: 'Seconds',
              itemCount: 60,
              controller: _secondsController,
              onSelectedItemChanged: (value) {
                setState(() => _seconds = value);
                _notifyChange();
              },
            ),
          ],
        ),
      ],
    );
  }
}
