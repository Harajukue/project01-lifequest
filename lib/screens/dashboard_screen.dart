import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../app_constants.dart';
import '../models/habit.dart';
import '../models/completion.dart';
import '../repositories/habit_repository.dart';
import '../repositories/completion_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _habitRepo = HabitRepository();
  final _compRepo = CompletionRepository();

  List<Habit> _todayHabits = [];
  Map<String, bool> _completedToday = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final today = todayIso();
    final todayAb = dayAbbr(DateTime.now());
    final all = await _habitRepo.getAll();
    final todayHabits =
        all.where((h) => h.frequency.contains(todayAb)).toList();

    final Map<String, bool> completed = {};
    for (final h in todayHabits) {
      completed[h.id] = await _compRepo.isCompletedToday(h.id, today);
    }

    setState(() {
      _todayHabits = todayHabits;
      _completedToday = completed;
      _loading = false;
    });
  }

  Future<void> _toggleCompletion(Habit habit) async {
    final today = todayIso();
    final isDone = _completedToday[habit.id] ?? false;

    if (isDone) {
      await _compRepo.deleteByHabitAndDate(habit.id, today);
    } else {
      await _compRepo.insert(Completion(
        id: const Uuid().v4(),
        habitId: habit.id,
        completedDate: today,
      ));
    }

    setState(() => _completedToday[habit.id] = !isDone);
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning! ☀️';
    if (hour < 17) return 'Good afternoon! 🌤';
    return 'Good evening! 🌙';
  }

  int get _doneCount =>
      _completedToday.values.where((v) => v).length;

  double get _progressPct =>
      _todayHabits.isEmpty ? 0 : _doneCount / _todayHabits.length;

  List<Habit> get _needsAttention {
    return _todayHabits.where((h) => !(_completedToday[h.id] ?? false)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateStr = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeQuest'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Greeting + date
                  Text(_greeting,
                      style: Theme.of(context).textTheme.headlineSmall),
                  Text(dateStr,
                      style: TextStyle(
                          color: scheme.onSurface.withOpacity(0.6))),
                  const SizedBox(height: 20),

                  // Progress card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          scheme.primary,
                          scheme.primary.withOpacity(0.7)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_doneCount / ${_todayHabits.length} done today',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: _progressPct,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _progressPct >= 1.0
                              ? '🎉 All done! Amazing work!'
                              : '${((_progressPct) * 100).toStringAsFixed(0)}% complete',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Today's habits
                  Text("Today's Habits",
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),

                  if (_todayHabits.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(Icons.celebration,
                                size: 48,
                                color:
                                    scheme.onSurface.withOpacity(0.3)),
                            const SizedBox(height: 8),
                            Text(
                              'No habits scheduled for today.\nHead to Habits to add some!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: scheme.onSurface.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._todayHabits.map((h) {
                      final done = _completedToday[h.id] ?? false;
                      final color = hexToColor(h.colorHex);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: done
                                ? color.withOpacity(0.12)
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: done
                                  ? color
                                  : scheme.outline.withOpacity(0.3),
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: color.withOpacity(0.15),
                              child: Icon(
                                  kCategoryIcons[h.category] ??
                                      Icons.star_outline,
                                  color: color),
                            ),
                            title: Text(
                              h.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: done
                                    ? scheme.onSurface.withOpacity(0.5)
                                    : scheme.onSurface,
                              ),
                            ),
                            subtitle: Text(h.category),
                            trailing: GestureDetector(
                              onTap: () => _toggleCompletion(h),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color:
                                      done ? color : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: color, width: 2),
                                ),
                                child: done
                                    ? const Icon(Icons.check,
                                        color: Colors.white, size: 18)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),

                  // Smart suggestion card
                  if (_needsAttention.isNotEmpty &&
                      _todayHabits.length > 1) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade400),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.tips_and_updates_outlined,
                              color: Colors.amber),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${_needsAttention.length} habit(s) still need your attention today. '
                              'You\'re ${(_progressPct * 100).toStringAsFixed(0)}% there — keep going!',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
