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

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  // Added decrement method to decrease the counter value
  void _decrementCounter() {
    setState(() {
      _counter--;
    });
  }

  // Added reset method to bring the counter back to 0
  void _resetCounter() {
    setState(() {
      _counter = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
        // Top-right hamburger menu button
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Open Menu',
              onPressed: () {
                Scaffold.of(context).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      // Right-side drawer containing app screen names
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
              title: const Text('Home Screen'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.looks_two),
              title: const Text('Timer Picker Screen'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const SecondScreen(title: 'Timer Picker Screen'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('You have pushed the button this many times:'),
                Text(
                  '$_counter',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
          ),
          // Positioned widget updated to clear the Android Navigation Bar
          Positioned(
            bottom: 16.0 + MediaQuery.of(context).padding.bottom,
            left: 16.0,
            child: FloatingActionButton(
              onPressed: _resetCounter,
              tooltip: 'Reset',
              heroTag: 'resetButton',
              child: const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _incrementCounter,
            tooltip: 'Increment',
            heroTag: 'incrementButton',
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _decrementCounter,
            tooltip: 'Decrement',
            heroTag: 'decrementButton',
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }
}

class SecondScreen extends StatefulWidget {
  const SecondScreen({super.key, required this.title});

  final String title;

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
  final GlobalKey<RouletteTimerPickerState> _pickerKey =
      GlobalKey<RouletteTimerPickerState>();

  TimerPreset _selectedPreset = TimerPreset.defaults.first;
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
    setState(() {
      _targetEndTime = null;
      _pausedRemaining = Duration.zero;
      _completionAlertShown = false;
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
        DropdownButton<TimerPreset>(
          value: _selectedPreset,
          dropdownColor: const Color(0xFF1E1B2E),
          style: const TextStyle(color: Colors.white),
          items: TimerPreset.defaults
              .map(
                (preset) => DropdownMenuItem(
                  value: preset,
                  child: Text('${preset.name} Timer'),
                ),
              )
              .toList(),
          onChanged: (preset) {
            if (preset == null) return;
            _countdownTimer?.cancel();
            _resetPickerSilently(preset);
            setState(() {
              _selectedPreset = preset;
              _targetEndTime = null;
              _pausedRemaining = Duration.zero;
              _completionAlertShown = false;
              _status = TimerStatus.idle;
            });
          },
        ),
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
              title: const Text('Home Screen'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Second Screen (Timer)'),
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
