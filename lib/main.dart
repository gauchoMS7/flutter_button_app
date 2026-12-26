import 'dart:async';

import 'package:flutter/material.dart';

import 'models/timer_preset.dart';
import 'widgets/roulette_timer_picker.dart';

enum TimerStatus { idle, running, paused, finished }

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Timer Presets'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatPresetTime(TimerPreset preset) {
    return '${preset.hours.toString().padLeft(2, '0')}:'
        '${preset.minutes.toString().padLeft(2, '0')}:'
        '${preset.seconds.toString().padLeft(2, '0')}';
  }

  List<TimerPreset> get _filteredPresets {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return TimerPreset.defaults;

    return TimerPreset.defaults.where((preset) {
      final nameMatch = preset.name.toLowerCase().contains(query);
      final timeMatch = _formatPresetTime(preset).contains(query);
      return nameMatch || timeMatch;
    }).toList();
  }

  void _openSecondScreen({TimerPreset? preset}) {
    final selected = preset ?? TimerPreset.defaults.first;
    final shouldAutoStart = selected.id != 'standard';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SecondScreen(
          title: 'Second Screen',
          initialPreset: selected,
          autoStart: shouldAutoStart,
        ),
      ),
    );
  }

  Widget _buildPresetIcon(TimerPreset preset) {
    if (preset.iconAsset != null) {
      return Image.asset(
        preset.iconAsset!,
        width: 24,
        height: 24,
        fit: BoxFit.contain,
        semanticLabel: '${preset.name} icon',
        errorBuilder: (_, __, ___) => Icon(
          preset.icon,
          color: preset.accentColor,
          semanticLabel: '${preset.name} icon',
        ),
      );
    }

    return Icon(
      preset.icon,
      color: preset.accentColor,
      semanticLabel: '${preset.name} icon',
    );
  }

  @override
  Widget build(BuildContext context) {
    final presets = _filteredPresets;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Open Menu',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                'Navigation Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Timer Presets'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Timer Setup'),
              onTap: () {
                Navigator.pop(context);
                _openSecondScreen();
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search presets...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: presets.isEmpty
                    ? const Center(child: Text('No matching presets found.'))
                    : ListView.separated(
                        itemCount: presets.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final preset = presets[index];
                          return InkWell(
                            onTap: () => _openSecondScreen(preset: preset),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 8,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      preset.name,
                                      textAlign: TextAlign.start,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Text(
                                    _formatPresetTime(preset),
                                    textAlign: TextAlign.end,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                  const SizedBox(width: 16),
                                  _buildPresetIcon(preset),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SecondScreen extends StatefulWidget {
  SecondScreen({
    super.key,
    required this.title,
    TimerPreset? initialPreset,
    this.autoStart = false,
  }) : initialPreset = initialPreset ?? TimerPreset.defaults.first;

  final String title;
  final TimerPreset initialPreset;
  final bool autoStart;

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
  final GlobalKey<RouletteTimerPickerState> _pickerKey =
      GlobalKey<RouletteTimerPickerState>();

  late final TimerPreset _selectedPreset = widget.initialPreset;
  late TimerDuration _currentDuration = TimerDuration(
    hours: _selectedPreset.hours,
    minutes: _selectedPreset.minutes,
    seconds: _selectedPreset.seconds,
  );

  TimerStatus _status = TimerStatus.idle;
  Timer? _countdownTimer;
  DateTime? _targetEndTime;
  Duration _pausedRemaining = Duration.zero;
  bool _completionAlertShown = false;
  bool _suppressPickerCallback = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _startTimer();
        }
      });
    }
  }

  bool get _isInActiveTimerView =>
      _status == TimerStatus.running || _status == TimerStatus.paused;

  Duration _durationFromPicker(TimerDuration d) =>
      Duration(hours: d.hours, minutes: d.minutes, seconds: d.seconds);

  Duration _computeRemaining() {
    switch (_status) {
      case TimerStatus.running:
        final end = _targetEndTime;
        if (end == null) return Duration.zero;
        final diff = end.difference(DateTime.now());
        return diff.isNegative ? Duration.zero : diff;
      case TimerStatus.paused:
        return _pausedRemaining;
      case TimerStatus.finished:
        return Duration.zero;
      case TimerStatus.idle:
        return _durationFromPicker(_currentDuration);
    }
  }

  String _formatDuration(Duration d) {
    final totalSeconds = d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void _startTimer() {
    final initialRemaining = _status == TimerStatus.paused
        ? _pausedRemaining
        : _durationFromPicker(_currentDuration);

    if (initialRemaining <= Duration.zero) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set a duration above 00:00:00 first.')),
      );
      return;
    }

    _completionAlertShown = false;
    final endTime = DateTime.now().add(initialRemaining);

    setState(() {
      _targetEndTime = endTime;
      _pausedRemaining = Duration.zero;
      _status = TimerStatus.running;
    });

    _startTicker();
  }

  void _togglePauseResume() {
    if (_status == TimerStatus.running) {
      _countdownTimer?.cancel();
      final remaining = _computeRemaining();
      setState(() {
        _pausedRemaining = remaining;
        _targetEndTime = null;
        _status = TimerStatus.paused;
      });
    } else if (_status == TimerStatus.paused) {
      _startTimer();
    }
  }

  void _cancelToSetupScreen() {
    _countdownTimer?.cancel();
    _targetEndTime = null;
    _pausedRemaining = Duration.zero;
    _completionAlertShown = false;

    if (_selectedPreset.id != 'standard') {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _status = TimerStatus.idle;
    });
    _resetPickerSilently(_selectedPreset);
  }

  void _startTicker() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final remaining = _computeRemaining();
      if (remaining <= Duration.zero) {
        timer.cancel();
        setState(() {
          _targetEndTime = null;
          _pausedRemaining = Duration.zero;
          _status = TimerStatus.finished;
        });
        _triggerCompletionAlertOnce();
      } else {
        setState(() {});
      }
    });
  }

  void _triggerCompletionAlertOnce() {
    if (!mounted || _completionAlertShown) return;
    _completionAlertShown = true;

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_selectedPreset.name} timer finished!')),
    );
  }

  void _resetPickerSilently(TimerPreset preset) {
    _suppressPickerCallback = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pickerKey.currentState?.resetToPreset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _suppressPickerCallback = false;
        }
      });
    });

    _currentDuration = TimerDuration(
      hours: preset.hours,
      minutes: preset.minutes,
      seconds: preset.seconds,
    );
  }

  void _resetTimer() {
    _countdownTimer?.cancel();
    _resetPickerSilently(_selectedPreset);
    setState(() {
      _targetEndTime = null;
      _pausedRemaining = Duration.zero;
      _completionAlertShown = false;
      _status = TimerStatus.idle;
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Widget _buildActiveCountdownView(Duration remaining) {
    final isPaused = _status == TimerStatus.paused;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Text(
              _formatDuration(remaining),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _cancelToSetupScreen,
                icon: const Icon(Icons.close, color: Colors.white),
                label: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FilledButton.icon(
                onPressed: _togglePauseResume,
                icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
                label: Text(isPaused ? 'Resume' : 'Pause'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSetupView() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: RouletteTimerPicker(
              key: _pickerKey,
              initialHours: _selectedPreset.hours,
              initialMinutes: _selectedPreset.minutes,
              initialSeconds: _selectedPreset.seconds,
              accentColor: _selectedPreset.accentColor,
              onChanged: (duration) {
                if (_suppressPickerCallback) return;
                _countdownTimer?.cancel();
                setState(() {
                  _targetEndTime = null;
                  _pausedRemaining = Duration.zero;
                  _completionAlertShown = false;
                  _status = TimerStatus.idle;
                  _currentDuration = duration;
                });
              },
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _resetTimer,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                'Reset Preset',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            FilledButton.icon(
              onPressed: _startTimer,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _computeRemaining();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Open Menu',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                'Navigation Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Timer Presets'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Timer Setup'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(gradient: _selectedPreset.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 16 + MediaQuery.of(context).padding.bottom,
            ),
            child: _isInActiveTimerView
                ? _buildActiveCountdownView(remaining)
                : _buildSetupView(),
          ),
        ),
      ),
    );
  }
}
