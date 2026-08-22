import 'package:flutter/material.dart';
import '../widgets/load_error_view.dart';
import '../models/habit.dart';
import '../utils/id.dart';
import '../services/habit_storage_service.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final _storage = HabitStorageService();
  List<Habit> _habits = [];
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadHabits();
      if (!mounted) return;
      setState(() {
        _habits = loaded;
        _loadError = false;
        _loading = false;
      });
    } catch (_) {
      // Defekte oder migrierte Daten dürfen die App nicht blockieren.
      // Der Screen zeigt einen Hinweis und speichert nicht mehr,
      // damit der gespeicherte Stand erhalten bleibt.
      if (!mounted) return;
      setState(() {
        _loadError = true;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_loadError) return;
    await _storage.saveHabits(_habits);
  }

  void _toggle(Habit habit) {
    setState(() {
      if (habit.isDoneToday) {
        habit.unmarkDone();
      } else {
        habit.markDone();
      }
    });
    _save();
  }

  void _addHabit() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neues Habit',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'z.B. 10 Minuten meditieren',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              setState(() {
                _habits.add(Habit(id: newId(), name: name));
              });
              _save();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Hinzufügen',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _editHabit(Habit habit) {
    final controller = TextEditingController(text: habit.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Habit bearbeiten',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: Colors.white38),
            ),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              setState(() => habit.name = name);
              _save();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Speichern',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteHabit(Habit habit) {
    setState(() => _habits.remove(habit));
    _save();
  }

  int get _doneCount => _habits.where((h) => h.isDoneToday).length;

  @override
  Widget build(BuildContext context) {
    final total = _habits.length;
    final done = _doneCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HABITS'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF1E1E1E)),
        ),
      ),
      body: _loadError
          ? LoadErrorView(
              onRetry: () {
                setState(() {
                  _loading = true;
                  _loadError = false;
                });
                _load();
              },
            )
          : _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 1,
              ),
            )
          : Column(
              children: [
                // Progress bar
                if (total > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: total > 0 ? done / total : 0,
                            minHeight: 2,
                            backgroundColor: const Color(0xFF2A2A2A),
                            valueColor: const AlwaysStoppedAnimation(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$done / $total heute erledigt',
                          style: const TextStyle(
                            color: Colors.white38,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _habits.isEmpty
                      ? const Center(
                          child: Text(
                            'Keine Habits vorhanden.\nTippe + um zu starten.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: _habits.length,
                          onReorder: (oldIndex, newIndex) {
                            setState(() {
                              if (newIndex > oldIndex) newIndex--;
                              final item = _habits.removeAt(oldIndex);
                              _habits.insert(newIndex, item);
                            });
                            _save();
                          },
                          itemBuilder: (ctx, i) {
                            final habit = _habits[i];
                            final done = habit.isDoneToday;
                            return _HabitTile(
                              key: Key(habit.id),
                              habit: habit,
                              done: done,
                              onToggle: () => _toggle(habit),
                              onEdit: () => _editHabit(habit),
                              onDelete: () => _deleteHabit(habit),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: _loadError
          ? null
          : FloatingActionButton(
              onPressed: _addHabit,
              child: const Icon(Icons.add),
            ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('dismiss-${habit.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 28),
        color: Colors.black,
        child: const Icon(
          Icons.delete_outline,
          color: Color(0xFF666666),
          size: 20,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            onLongPress: onEdit,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  // Checkbox
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: done ? Colors.white : Colors.white24,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                      color: done ? Colors.white : Colors.transparent,
                    ),
                    child: done
                        ? const Icon(Icons.check, size: 14, color: Colors.black)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  // Name
                  Expanded(
                    child: Text(
                      habit.name,
                      style: TextStyle(
                        color: done ? Colors.white30 : Colors.white,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: Colors.white30,
                        fontSize: 15,
                        fontWeight: done ? FontWeight.w400 : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Streak
                  if (habit.streak > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 10)),
                          const SizedBox(width: 3),
                          Text(
                            '${habit.streak}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 8),
                  // Drag handle
                  const Icon(
                    Icons.drag_handle,
                    color: Colors.white12,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFF1A1A1A)),
        ],
      ),
    );
  }
}
