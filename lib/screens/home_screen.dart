import 'package:flutter/material.dart';
import '../widgets/load_error_view.dart';
import '../models/training_category.dart';
import '../utils/id.dart';
import '../services/storage_service.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  List<TrainingCategory> _categories = [];
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadCategories();
      if (!mounted) return;
      setState(() {
        _categories = loaded;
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
    await _storage.saveCategories(_categories);
  }

  void _addCategory() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neue Kategorie',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'z.B. Push, Pull, Legs ...',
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
                _categories.add(TrainingCategory(id: newId(), name: name));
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

  void _confirmDelete(TrainingCategory item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Löschen?',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: Text(
          '"${item.name}" wirklich löschen?',
          style: const TextStyle(color: Colors.white54),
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
              setState(() => _categories.remove(item));
              _save();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Löschen',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ARISE'),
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
          : _categories.isEmpty
          ? const Center(
              child: Text(
                'Keine Kategorien vorhanden.\nTippe + um zu starten.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontSize: 15),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: _categories.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFF1A1A1A)),
              itemBuilder: (ctx, i) {
                final cat = _categories[i];
                final total = cat.exercises.length;
                final done = cat.exercises.where((e) => e.isDoneToday).length;
                final pct = total > 0 ? done / total : 0.0;

                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryScreen(
                          category: cat,
                          onChanged: () {
                            setState(() {});
                            _save();
                          },
                        ),
                      ),
                    );
                    setState(() {});
                  },
                  onLongPress: () => _confirmDelete(cat),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cat.name.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (total > 0) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 2,
                                    backgroundColor: const Color(0xFF2A2A2A),
                                    valueColor: const AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$done / $total Übungen',
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                              ] else
                                const Text(
                                  'Keine Übungen',
                                  style: TextStyle(
                                    color: Colors.white24,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Icon(
                          Icons.chevron_right,
                          color: Colors.white24,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: _loadError
          ? null
          : FloatingActionButton(
              onPressed: _addCategory,
              child: const Icon(Icons.add),
            ),
    );
  }
}
