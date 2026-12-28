import 'dart:async';

import 'package:flutter/material.dart';

import 'models/notification_type.dart';
import 'models/timer_button_type.dart';
import 'models/timer_category.dart';
import 'models/timer_preset.dart';
import 'widgets/roulette_timer_picker.dart';

void main() {
  runApp(const TimerApp());
}

class TimerApp extends StatelessWidget {
  const TimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timer Presets',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainPresetsScreen(),
    );
  }
}

String formatHms(int hours, int minutes, int seconds) {
  return '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

Widget buildPresetIconWidget(
  BuildContext context, {
  required IconData fallbackIcon,
  required Color accentColor,
  String? iconAsset,
  double size = 24,
}) {
  if (iconAsset != null) {
    return Image.asset(
      iconAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          Icon(fallbackIcon, color: accentColor, size: size),
    );
  }
  return Icon(fallbackIcon, color: accentColor, size: size);
}

Drawer buildAppDrawer(
  BuildContext context, {
  required VoidCallback onOpenMain,
  required VoidCallback onOpenSetup,
}) {
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
          ),
          child: const Text(
            'Timer Navigation',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.list),
          title: const Text('Timer Presets'),
          onTap: () {
            Navigator.pop(context);
            onOpenMain();
          },
        ),
        ListTile(
          leading: const Icon(Icons.tune),
          title: const Text('Timer Setup'),
          onTap: () {
            Navigator.pop(context);
            onOpenSetup();
          },
        ),
      ],
    ),
  );
}

class MainPresetsScreen extends StatefulWidget {
  const MainPresetsScreen({super.key});

  @override
  State<MainPresetsScreen> createState() => _MainPresetsScreenState();
}

class _MainPresetsScreenState extends State<MainPresetsScreen> {
  final List<TimerPreset> _presets = List<TimerPreset>.from(
    TimerPreset.defaults,
  );
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TimerPreset> get _filteredPresets {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _presets;
    return _presets.where((p) {
      final timeStr = formatHms(p.hours, p.minutes, p.seconds);
      return p.name.toLowerCase().contains(q) || timeStr.contains(q);
    }).toList();
  }

  Future<void> _openSetup({TimerPreset? draft}) async {
    final result = await Navigator.push<SetupResult>(
      context,
      MaterialPageRoute(builder: (_) => TimerSetupScreen(initialDraft: draft)),
    );

    if (!mounted || result == null) return;

    if (result.savePreset) {
      setState(() => _presets.insert(0, result.preset));
    }

    if (result.startImmediately) {
      await _openActiveTimer(result.preset);
    }
  }

  Future<void> _openActiveTimer(TimerPreset preset) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ActiveTimerScreen(preset: preset)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredPresets;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add Timer Preset',
              onPressed: () => _openSetup(),
            ),
            const SizedBox(width: 4),
            const Expanded(
              child: Text('Timer Presets', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: buildAppDrawer(
        context,
        onOpenMain: () {},
        onOpenSetup: () => _openSetup(),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search presets...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('No matching presets.'))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final preset = items[index];
                          return InkWell(
                            onTap: () => _openActiveTimer(preset),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: Text(
                                      preset.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      formatHms(
                                        preset.hours,
                                        preset.minutes,
                                        preset.seconds,
                                      ),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 40,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: buildPresetIconWidget(
                                        context,
                                        fallbackIcon: preset.icon,
                                        accentColor: preset.accentColor,
                                        iconAsset: preset.iconAsset,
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
            ],
          ),
        ),
      ),
    );
  }
}

class SetupResult {
  const SetupResult({
    required this.preset,
    required this.savePreset,
    required this.startImmediately,
  });

  final TimerPreset preset;
  final bool savePreset;
  final bool startImmediately;
}

class TimerSetupScreen extends StatefulWidget {
  const TimerSetupScreen({super.key, this.initialDraft});

  final TimerPreset? initialDraft;

  @override
  State<TimerSetupScreen> createState() => _TimerSetupScreenState();
}

class _TimerSetupScreenState extends State<TimerSetupScreen> {
  late final TextEditingController _nameController;
  late TimerCategory _category;
  late IconOption _selectedIcon;
  late Set<TimerNotificationType> _notifications;
  late TimerButtonType _buttonType;
  late TimerDuration _duration;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    _nameController = TextEditingController(text: draft?.name ?? '');
    _category = draft?.category ?? TimerCategory.standard;
    _selectedIcon = TimerPreset.iconOptions.firstWhere(
      (opt) => opt.assetPath == draft?.iconAsset || opt.icon == draft?.icon,
      orElse: () => TimerPreset.iconOptions.first,
    );
    _notifications = Set<TimerNotificationType>.from(
      draft?.notificationTypes ?? {TimerNotificationType.sound},
    );
    _buttonType = _category == TimerCategory.standard
        ? TimerButtonType.pauseResume
        : (draft?.buttonType ?? TimerButtonType.pauseResume);
    _duration = TimerDuration(
      hours: draft?.hours ?? 0,
      minutes: draft?.minutes ?? 0,
      seconds: draft?.seconds ?? 0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  TimerPreset _buildPreset() {
    final trimmedName = _nameController.text.trim();
    return TimerPreset(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmedName.isEmpty ? '${_category.label} Timer' : trimmedName,
      hours: _duration.hours,
      minutes: _duration.minutes,
      seconds: _duration.seconds,
      category: _category,
      icon: _selectedIcon.icon,
      iconAsset: _selectedIcon.assetPath,
      notificationTypes: Set<TimerNotificationType>.from(_notifications),
      buttonType: _category == TimerCategory.game
          ? TimerButtonType.resumeReset
          : _buttonType,
    );
  }

  Future<void> _pickNotifications() async {
    final temp = Set<TimerNotificationType>.from(_notifications);
    final updated = await showDialog<Set<TimerNotificationType>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Notification Types'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: TimerNotificationType.values.map((type) {
              final checked = temp.contains(type);
              return CheckboxListTile(
                value: checked,
                title: Text(type.label),
                onChanged: (val) {
                  setDialogState(() {
                    if (val == true) {
                      temp.add(type);
                    } else {
                      temp.remove(type);
                    }
                  });
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, temp),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );

    if (updated != null) {
      setState(() => _notifications = updated);
    }
  }

  void _submit({required bool savePreset, required bool startImmediately}) {
    final preset = _buildPreset();
    if (startImmediately && preset.duration <= Duration.zero) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set a duration above 00:00:00 to play.')),
      );
      return;
    }
    Navigator.pop(
      context,
      SetupResult(
        preset: preset,
        savePreset: savePreset,
        startImmediately: startImmediately,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isStandard = _category == TimerCategory.standard;
    final isGame = _category == TimerCategory.game;

    final availableButtonTypes = isGame
        ? const [TimerButtonType.resumeReset]
        : const [TimerButtonType.pauseResume, TimerButtonType.resumeReset];
    final notificationSummary = _notifications.isEmpty
        ? 'None selected'
        : _notifications.map((e) => e.label).join(', ');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Timer Setup'),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Menu',
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: buildAppDrawer(
        context,
        onOpenMain: () => Navigator.popUntil(context, (r) => r.isFirst),
        onOpenSetup: () {},
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    DropdownButtonFormField<TimerCategory>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: TimerCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _category = value;
                          if (_category == TimerCategory.game) {
                            _buttonType = TimerButtonType.resumeReset;
                          } else if (_buttonType ==
                                  TimerButtonType.resumeReset &&
                              _category == TimerCategory.standard) {
                            // Keep either pauseResume or resumeReset; default if somehow unset.
                            _buttonType = _buttonType;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Timer Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1B2E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: RouletteTimerPicker(
                        initialHours: _duration.hours,
                        initialMinutes: _duration.minutes,
                        initialSeconds: _duration.seconds,
                        onChanged: (d) => _duration = d,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<IconOption>(
                      value: _selectedIcon,
                      decoration: const InputDecoration(
                        labelText: 'Icon',
                        border: OutlineInputBorder(),
                      ),
                      items: TimerPreset.iconOptions
                          .map(
                            (opt) => DropdownMenuItem(
                              value: opt,
                              child: Row(
                                children: [
                                  buildPresetIconWidget(
                                    context,
                                    fallbackIcon: opt.icon,
                                    accentColor: Colors.deepPurple,
                                    iconAsset: opt.assetPath,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(opt.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (opt) {
                        if (opt != null) setState(() => _selectedIcon = opt);
                      },
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickNotifications,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Notification Types (Multi-select)',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(notificationSummary)),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Opacity(
                      opacity: isStandard ? 0.45 : 1.0,
                      child: DropdownButtonFormField<TimerButtonType>(
                        value: isGame
                            ? TimerButtonType.resumeReset
                            : (isStandard
                                  ? TimerButtonType.pauseResume
                                  : _buttonType),
                        decoration: const InputDecoration(
                          labelText: 'Button Type',
                          border: OutlineInputBorder(),
                        ),
                        items: availableButtonTypes
                            .map(
                              (b) => DropdownMenuItem(
                                value: b,
                                child: Text(b.label),
                              ),
                            )
                            .toList(),
                        onChanged: isGame
                            ? null
                            : (value) {
                                if (value != null) {
                                  setState(() => _buttonType = value);
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _submit(savePreset: true, startImmediately: false),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Preset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _submit(savePreset: false, startImmediately: true),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActiveTimerScreen extends StatefulWidget {
  const ActiveTimerScreen({super.key, required this.preset});

  final TimerPreset preset;

  @override
  State<ActiveTimerScreen> createState() => _ActiveTimerScreenState();
}

class _ActiveTimerScreenState extends State<ActiveTimerScreen> {
  late Duration _remaining; // Standard mode
  bool _isPaused = false;
  DateTime? _endTime;

  late Duration _topRemaining; // Game mode (clock 0)
  late Duration _bottomRemaining; // Game mode (clock 1)
  int? _activeSide; // null = not started, 0 = top, 1 = bottom
  DateTime? _turnEndTime;

  Timer? _ticker;
  final bool _completed = false;

  bool get _isGame => widget.preset.category == TimerCategory.game;

  @override
  void initState() {
    super.initState();
    final initial = widget.preset.duration;
    _remaining = initial;
    _topRemaining = initial;
    _bottomRemaining = initial;

    if (!_isGame) {
      _startStandardCountdown();
    }
  }

  // --- Standard mode ---
  void _startStandardCountdown() {
    if (_remaining <= Duration.zero) {
      _ticker?.cancel();
      setState(() {
        _remaining = Duration.zero;
        _isPaused = true;
      });
      return;
    }

    _isPaused = false;
    _endTime = DateTime.now().add(_remaining);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final end = _endTime;
      if (end == null || !mounted) return;
      final diff = _clampNonNegative(end.difference(DateTime.now()));

      if (diff <= Duration.zero) {
        _ticker?.cancel();
        setState(() {
          _remaining = Duration.zero;
          _endTime = null;
          _isPaused = true;
        });
      } else {
        setState(() => _remaining = diff);
      }
    });
  }

  void _resetStandardCountdown() {
    _ticker?.cancel();
    _remaining = widget.preset.duration;
    _startStandardCountdown();
  }

  void _pauseOrResumeStandard() {
    if (_isPaused) {
      _startStandardCountdown();
    } else {
      _ticker?.cancel();
      final end = _endTime;
      setState(() {
        _remaining = _clampNonNegative(end?.difference(DateTime.now()));
        _isPaused = true;
      });
    }
  }

  // --- Game (Chess Clock) mode ---
  void _onGameButtonPressed(int side) {
    if (_completed) return;

    // First press: start the pressed clock.
    if (_activeSide == null) {
      _startGameTurn(side);
      return;
    }

    // Subsequent presses: pressing the active clock resets it and starts the other.
    if (_activeSide == side) {
      final otherSide = side == 0 ? 1 : 0;
      if (side == 0) {
        _topRemaining = widget.preset.duration;
      } else {
        _bottomRemaining = widget.preset.duration;
      }
      _startGameTurn(otherSide);
    }
  }

  void _startGameTurn(int side) {
    final duration = side == 0 ? _topRemaining : _bottomRemaining;
    if (duration <= Duration.zero) {
      return;
    }

    _activeSide = side;
    _turnEndTime = DateTime.now().add(duration);
    _ticker?.cancel();

    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _activeSide == null || _turnEndTime == null) return;
      final currentSide = _activeSide!;
      final diff = _clampNonNegative(_turnEndTime!.difference(DateTime.now()));

      if (diff <= Duration.zero) {
        _ticker?.cancel();
        setState(() {
          if (currentSide == 0) {
            _topRemaining = Duration.zero;
          } else {
            _bottomRemaining = Duration.zero;
          }
          _activeSide = null;
          _turnEndTime = null;
        });
        return;
      }

      setState(() {
        if (currentSide == 0) {
          _topRemaining = diff;
        } else {
          _bottomRemaining = diff;
        }
      });
    });
    setState(() {});
  }

  Duration _clampNonNegative(Duration? d) {
    if (d == null || d.isNegative) return Duration.zero;
    return d;
  }

  void _cancelToMain() {
    _ticker?.cancel();
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Widget _buildChessClockButton(int side, String label) {
    final isActive = _activeSide == side;
    final buttonColor = isActive ? Colors.green : Colors.grey;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: () => _onGameButtonPressed(side),
        child: Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.preset.name),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: widget.preset.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _isGame ? _buildGameLayout() : _buildStandardLayout(),
          ),
        ),
      ),
    );
  }

  Widget _buildGameLayout() {
    final topText = _formatDuration(_topRemaining);
    final bottomText = _formatDuration(_bottomRemaining);

    return Column(
      children: [
        _buildChessClockButton(0, 'Resume / Reset (Top)'),
        const SizedBox(height: 12),
        Text(
          topText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 44,
            fontWeight: FontWeight.bold,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Expanded(
          child: Center(
            child: OutlinedButton.icon(
              onPressed: _cancelToMain,
              icon: const Icon(Icons.close, color: Colors.white),
              label: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        Text(
          bottomText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 44,
            fontWeight: FontWeight.bold,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 12),
        _buildChessClockButton(1, 'Resume / Reset (Bottom)'),
      ],
    );
  }

  Widget _buildStandardLayout() {
    final useResumeReset =
        widget.preset.buttonType == TimerButtonType.resumeReset;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: Text(
              _formatDuration(_remaining),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 54,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _cancelToMain,
                icon: const Icon(Icons.close, color: Colors.white),
                label: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: useResumeReset
                    ? _resetStandardCountdown
                    : _pauseOrResumeStandard,
                icon: Icon(
                  useResumeReset
                      ? Icons.refresh
                      : (_isPaused ? Icons.play_arrow : Icons.pause),
                ),
                label: Text(
                  useResumeReset
                      ? 'Resume / Reset'
                      : (_isPaused ? 'Resume' : 'Pause'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final totalSec = d.inSeconds;
    return formatHms(totalSec ~/ 3600, (totalSec % 3600) ~/ 60, totalSec % 60);
  }
}
