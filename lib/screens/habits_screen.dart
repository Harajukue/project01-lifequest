import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../app_constants.dart';
import '../models/habit.dart';
import '../repositories/habit_repository.dart';
import '../repositories/completion_repository.dart';
import 'add_edit_habit_screen.dart';
import 'habit_detail_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final _habitRepo = HabitRepository();
  final _compRepo = CompletionRepository();

  List<Habit> _habits = [];
  String _filterCategory = 'All';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final habits = await _habitRepo.getAll();
    setState(() => _habits = habits);
  }

  List<Habit> get _filtered {
    return _habits.where((h) {
      final catMatch =
          _filterCategory == 'All' || h.category == _filterCategory;
      final searchMatch = _searchQuery.isEmpty ||
          h.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return catMatch && searchMatch;
    }).toList();
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text(
            'Delete "${habit.name}"? All completion history will be lost.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _habitRepo.delete(habit.id);
      _load();
    }
  }

  Future<void> _navigateToAdd() async {
    final added =
        await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AddEditHabitScreen()));
    if (added == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Habits'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search habits…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () =>
                            setState(() {
                              _searchCtrl.clear();
                              _searchQuery = '';
                            }))
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),

          // Category filter chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: ['All', ...kCategories].map((cat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _filterCategory == cat,
                    onSelected: (_) =>
                        setState(() => _filterCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: _habits.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_task,
                            size: 64,
                            color: scheme.onSurface.withOpacity(0.3)),
                        const SizedBox(height: 12),
                        Text('No habits yet. Tap + to add one!',
                            style: TextStyle(
                                color: scheme.onSurface.withOpacity(0.5))),
                      ],
                    ),
                  )
                : _filtered.isEmpty
                    ? Center(
                        child: Text('No habits match.',
                            style: TextStyle(
                                color: scheme.onSurface.withOpacity(0.5))),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) {
                          final h = _filtered[i];
                          final color = hexToColor(h.colorHex);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Slidable(
                              key: ValueKey(h.id),
                              endActionPane: ActionPane(
                                motion: const DrawerMotion(),
                                children: [
                                  SlidableAction(
                                    onPressed: (_) async {
                                      final updated = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AddEditHabitScreen(habit: h),
                                        ),
                                      );
                                      if (updated == true) _load();
                                    },
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    icon: Icons.edit,
                                    label: 'Edit',
                                    borderRadius: const BorderRadius.horizontal(
                                        left: Radius.circular(12)),
                                  ),
                                  SlidableAction(
                                    onPressed: (_) => _confirmDelete(h),
                                    backgroundColor: scheme.error,
                                    foregroundColor: Colors.white,
                                    icon: Icons.delete,
                                    label: 'Delete',
                                    borderRadius: const BorderRadius.horizontal(
                                        right: Radius.circular(12)),
                                  ),
                                ],
                              ),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: color.withOpacity(0.15),
                                    child: Icon(
                                        kCategoryIcons[h.category] ??
                                            Icons.star_outline,
                                        color: color),
                                  ),
                                  title: Text(h.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  subtitle: Text(
                                      '${h.category} • ${h.frequency.join(", ")}'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () async {
                                    final changed =
                                        await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            HabitDetailScreen(habit: h),
                                      ),
                                    );
                                    if (changed == true) _load();
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }
}
