import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/goal.dart';
import '../repositories/goal_repository.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _repo = GoalRepository();
  List<Goal> _goals = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final goals = await _repo.getAll();
    setState(() => _goals = goals);
  }

  void _showGoalDialog({Goal? goal}) {
    final titleCtrl = TextEditingController(text: goal?.title ?? '');
    final descCtrl = TextEditingController(text: goal?.description ?? '');
    String? targetDate = goal?.targetDate;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(goal == null ? 'New Goal' : 'Edit Goal',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Goal Title', border: OutlineInputBorder()),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Title required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(targetDate ?? 'Set Target Date (optional)'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setSheet(() => targetDate =
                          DateFormat('yyyy-MM-dd').format(picked));
                    }
                  },
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final g = Goal(
                      id: goal?.id ?? const Uuid().v4(),
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      targetDate: targetDate,
                      isCompleted: goal?.isCompleted ?? false,
                      createdAt: goal?.createdAt ??
                          DateTime.now().millisecondsSinceEpoch,
                    );
                    if (goal == null) {
                      await _repo.insert(g);
                    } else {
                      await _repo.update(g);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    _load();
                  },
                  child: Text(goal == null ? 'Add Goal' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleComplete(Goal goal) async {
    await _repo.update(goal.copyWith(isCompleted: !goal.isCompleted));
    _load();
    if (!goal.isCompleted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Goal completed! Great work!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = _goals.where((g) => !g.isCompleted).toList();
    final done = _goals.where((g) => g.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      body: _goals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flag_outlined,
                      size: 64, color: scheme.onSurface.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  Text('No goals yet. Tap + to add one!',
                      style: TextStyle(
                          color: scheme.onSurface.withOpacity(0.5))),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (active.isNotEmpty) ...[
                  Text('Active (${active.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...active.map((g) => _GoalTile(
                        goal: g,
                        onToggle: () => _toggleComplete(g),
                        onEdit: () => _showGoalDialog(goal: g),
                        onDelete: () async {
                          await _repo.delete(g.id);
                          _load();
                        },
                      )),
                ],
                if (done.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Completed (${done.length})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ...done.map((g) => _GoalTile(
                        goal: g,
                        onToggle: () => _toggleComplete(g),
                        onEdit: () => _showGoalDialog(goal: g),
                        onDelete: () async {
                          await _repo.delete(g.id);
                          _load();
                        },
                      )),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGoalDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Goal'),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Goal goal;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Slidable(
        key: ValueKey(goal.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onEdit(),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Edit',
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(12)),
            ),
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: scheme.error,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
              borderRadius:
                  const BorderRadius.horizontal(right: Radius.circular(12)),
            ),
          ],
        ),
        child: Card(
          child: ListTile(
            leading: GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: goal.isCompleted ? Colors.green : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: goal.isCompleted ? Colors.green : scheme.outline,
                    width: 2,
                  ),
                ),
                child: goal.isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),
            title: Text(
              goal.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration:
                    goal.isCompleted ? TextDecoration.lineThrough : null,
                color: goal.isCompleted
                    ? scheme.onSurface.withOpacity(0.5)
                    : scheme.onSurface,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (goal.description.isNotEmpty) Text(goal.description),
                if (goal.targetDate != null)
                  Text(
                    'Due: ${goal.targetDate}',
                    style: TextStyle(
                        fontSize: 11,
                        color: scheme.primary),
                  ),
              ],
            ),
            isThreeLine:
                goal.description.isNotEmpty && goal.targetDate != null,
          ),
        ),
      ),
    );
  }
}
