import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app_constants.dart';
import '../models/habit.dart';
import '../models/completion.dart';
import '../repositories/completion_repository.dart';
import '../repositories/habit_repository.dart';
import 'add_edit_habit_screen.dart';

class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key, required this.habit});
  final Habit habit;

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  final _compRepo = CompletionRepository();
  final _habitRepo = HabitRepository();
  List<Completion> _completions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await _compRepo.getForHabit(widget.habit.id);
    setState(() {
      _completions = c;
      _loading = false;
    });
  }

  int get _currentStreak {
    if (_completions.isEmpty) return 0;
    final dates = _completions
        .map((c) => DateTime.parse(c.completedDate))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    int streak = 0;
    DateTime cursor = DateTime.now();
    for (final d in dates) {
      final diff = cursor.difference(d).inDays;
      if (diff <= 1) {
        streak++;
        cursor = d;
      } else {
        break;
      }
    }
    return streak;
  }

  double _completionRate(int days) {
    if (_completions.isEmpty) return 0;
    final from = DateTime.now().subtract(Duration(days: days));
    final inRange = _completions
        .where((c) => DateTime.parse(c.completedDate).isAfter(from))
        .length;
    return inRange / days;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = hexToColor(widget.habit.colorHex);
    final rate30 = _completionRate(30);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit.name),
        backgroundColor: color,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddEditHabitScreen(habit: widget.habit),
                ),
              );
              if (updated == true && mounted) Navigator.pop(context, true);
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Stats row
                Row(
                  children: [
                    _StatCard(
                      label: 'Current Streak',
                      value: '$_currentStreak 🔥',
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: '30-day Rate',
                      value: '${(rate30 * 100).toStringAsFixed(0)}%',
                      color: color,
                    ),
                    const SizedBox(width: 12),
                    _StatCard(
                      label: 'Total Done',
                      value: '${_completions.length}',
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 30-day progress bar
                Text('Last 30 Days',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: rate30,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: scheme.onSurface.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(rate30 * 100).toStringAsFixed(0)}% completion',
                  style: TextStyle(
                      color: scheme.onSurface.withOpacity(0.6),
                      fontSize: 12),
                ),

                // Smart suggestion
                if (rate30 < 0.4 && _completions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline,
                            color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You completed this habit ${_completions.length} time(s) in the last 30 days. '
                            'Try setting a specific time each day to build consistency.',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Text('Completion Log',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),

                if (_completions.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('No completions yet.',
                          style: TextStyle(
                              color: scheme.onSurface.withOpacity(0.5))),
                    ),
                  )
                else
                  ..._completions.map((c) {
                    final date = DateFormat('EEE, MMM d y')
                        .format(DateTime.parse(c.completedDate));
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withOpacity(0.15),
                        child: Icon(Icons.check, color: color, size: 18),
                      ),
                      title: Text(date),
                      subtitle: c.notes.isNotEmpty ? Text(c.notes) : null,
                    );
                  }),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(fontSize: 11),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
