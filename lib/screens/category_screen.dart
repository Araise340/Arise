import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../utils/id.dart';
import '../utils/date_utils.dart' as du;
import '../models/training_category.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({
    super.key,
    required this.category,
    required this.onChanged,
  });

  final TrainingCategory category;
  final VoidCallback onChanged;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Exercise> get _exercises => widget.category.exercises;

  void _toggle(Exercise ex) {
    setState(() {
      if (ex.isDoneToday) {
        ex.isDone = false;
      } else {
        ex.isDone = true;
        ex.lastDoneDate = du.todayKey();
      }
    });
    widget.onChanged();
  }

  void _addExercise() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neue Übung',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'z.B. Bankdrücken'),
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
                _exercises.add(Exercise(id: newId(), name: name));
              });
              widget.onChanged();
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

  void _editWeight(Exercise ex) {
    final controller = TextEditingController(
      text: ex.maxWeight != null
          ? ex.maxWeight!.toStringAsFixed(ex.maxWeight! % 1 == 0 ? 0 : 1)
          : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          ex.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            letterSpacing: 0.5,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white, fontSize: 22),
          decoration: const InputDecoration(
            labelText: 'Max. Gewicht',
            suffixText: 'kg',
            suffixStyle: TextStyle(color: Colors.white54),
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
              final val = double.tryParse(controller.text.replaceAll(',', '.'));
              setState(() => ex.maxWeight = val);
              widget.onChanged();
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

  void _deleteExercise(Exercise ex) {
    setState(() => _exercises.remove(ex));
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name.toUpperCase()),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF1E1E1E)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _exercises.isEmpty
            ? const Center(
                child: Text(
                  'Keine Übungen vorhanden.\nTippe + um eine hinzuzufügen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white24, fontSize: 15),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: _exercises.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Color(0xFF1A1A1A)),
                itemBuilder: (ctx, i) {
                  final ex = _exercises[i];
                  final done = ex.isDoneToday;

                  return Dismissible(
                    key: Key(ex.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _deleteExercise(ex),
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          // Checkbox
                          GestureDetector(
                            onTap: () => _toggle(ex),
                            child: AnimatedContainer(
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
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.black,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Name
                          Expanded(
                            child: Text(
                              ex.name,
                              style: TextStyle(
                                color: done ? Colors.white30 : Colors.white,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: Colors.white30,
                                fontSize: 15,
                                fontWeight: done
                                    ? FontWeight.w400
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Gewicht
                          GestureDetector(
                            onTap: () => _editWeight(ex),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: ex.maxWeight != null
                                      ? Colors.white24
                                      : Colors.white12,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                ex.maxWeight != null
                                    ? '${ex.maxWeight!.toStringAsFixed(ex.maxWeight! % 1 == 0 ? 0 : 1)} kg'
                                    : '— kg',
                                style: TextStyle(
                                  color: ex.maxWeight != null
                                      ? Colors.white
                                      : Colors.white24,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _addExercise,
        child: const Icon(Icons.add),
      ),
    );
  }
}
