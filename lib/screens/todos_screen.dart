import 'package:flutter/material.dart';
import '../widgets/load_error_view.dart';
import '../models/todo_item.dart';
import '../utils/id.dart';
import '../services/todo_storage_service.dart';

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  final _storage = TodoStorageService();
  List<TodoItem> _allTodos = [];
  DateTime _currentDay = DateTime.now();
  bool _loading = true;
  bool _loadError = false;

  static const _weekdays = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];
  static const _months = [
    'Jan',
    'Feb',
    'Mär',
    'Apr',
    'Mai',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Okt',
    'Nov',
    'Dez',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadTodos();
      if (!mounted) return;
      setState(() {
        _allTodos = loaded;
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
    await _storage.saveTodos(_allTodos);
  }

  List<TodoItem> get _todosForDay =>
      _allTodos.where((t) => t.date == TodoItem.dateKey(_currentDay)).toList();

  bool get _isToday {
    final now = DateTime.now();
    return _currentDay.year == now.year &&
        _currentDay.month == now.month &&
        _currentDay.day == now.day;
  }

  String get _dayLabel {
    if (_isToday) return 'Heute';
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    if (_currentDay.year == yesterday.year &&
        _currentDay.month == yesterday.month &&
        _currentDay.day == yesterday.day) {
      return 'Gestern';
    }
    return '${_weekdays[_currentDay.weekday - 1]}, ${_currentDay.day}. ${_months[_currentDay.month - 1]}';
  }

  void _prevDay() => setState(
    () => _currentDay = _currentDay.subtract(const Duration(days: 1)),
  );

  void _nextDay() {
    final next = _currentDay.add(const Duration(days: 1));
    final now = DateTime.now();
    if (next.isAfter(DateTime(now.year, now.month, now.day))) {
      return;
    }
    setState(() => _currentDay = next);
  }

  void _addTodo() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neue Aufgabe',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Was willst du erledigen?',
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
              final text = controller.text.trim();
              if (text.isEmpty) return;
              setState(() {
                _allTodos.add(
                  TodoItem(
                    id: newId(),
                    text: text,
                    date: TodoItem.dateKey(_currentDay),
                  ),
                );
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

  void _toggle(TodoItem todo) {
    setState(() => todo.isDone = !todo.isDone);
    _save();
  }

  void _delete(TodoItem todo) {
    setState(() => _allTodos.remove(todo));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final dayTodos = _todosForDay;
    final done = dayTodos.where((t) => t.isDone).length;
    final total = dayTodos.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TO-DO'),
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
                // Date navigation
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Colors.white38,
                        ),
                        onPressed: _prevDay,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              _dayLabel,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                            if (total > 0) ...[
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 160,
                                child: ClipRRect(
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
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$done / $total erledigt',
                                style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.chevron_right,
                          color: _isToday ? Colors.white12 : Colors.white38,
                        ),
                        onPressed: _isToday ? null : _nextDay,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                Container(height: 1, color: const Color(0xFF1A1A1A)),
                Expanded(
                  child: dayTodos.isEmpty
                      ? Center(
                          child: Text(
                            _isToday
                                ? 'Was willst du heute erledigen?\nTippe + um zu starten.'
                                : 'Keine Aufgaben für diesen Tag.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white24,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: dayTodos.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFF1A1A1A),
                          ),
                          itemBuilder: (ctx, i) {
                            final todo = dayTodos[i];
                            return Dismissible(
                              key: Key(todo.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _delete(todo),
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
                              child: InkWell(
                                onTap: () => _toggle(todo),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: todo.isDone
                                                ? Colors.white
                                                : Colors.white24,
                                            width: 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          color: todo.isDone
                                              ? Colors.white
                                              : Colors.transparent,
                                        ),
                                        child: todo.isDone
                                            ? const Icon(
                                                Icons.check,
                                                size: 14,
                                                color: Colors.black,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          todo.text,
                                          style: TextStyle(
                                            color: todo.isDone
                                                ? Colors.white30
                                                : Colors.white,
                                            fontSize: 15,
                                            decoration: todo.isDone
                                                ? TextDecoration.lineThrough
                                                : null,
                                            decorationColor: Colors.white30,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: _loadError
          ? null
          : FloatingActionButton(
              onPressed: _addTodo,
              child: const Icon(Icons.add),
            ),
    );
  }
}
