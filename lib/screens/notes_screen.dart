import 'package:flutter/material.dart';
import '../state/app_data.dart';
import '../state/app_scope.dart';
import '../widgets/load_error_view.dart';
import '../models/note_category.dart';
import '../utils/id.dart';
import 'note_detail_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late AppData _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Einmalig merken. Ein Zugriff über den Kontext während des
    // Abbaus eines Kind-Screens (dessen dispose() onChanged aufruft)
    // würde sonst eine Abhängigkeit im falschen Moment registrieren.
    _data = AppScope.of(context);
  }

  List<NoteCategory> get _categories => _data.noteCategories;
  bool get _loadError => _data.hasError(Domain.notes);

  Future<void> _save() => _data.save(Domain.notes);

  void _addCategory() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neue Notiz',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'z.B. Ernährung, Ziele, Ideen ...',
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
                _categories.add(NoteCategory(id: newId(), name: name));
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

  void _confirmDelete(NoteCategory item) {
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

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Gerade eben';
    if (diff.inHours < 1) return 'Vor ${diff.inMinutes} Min.';
    if (diff.inDays < 1) return 'Heute';
    if (diff.inDays == 1) return 'Gestern';
    return '${dt.day}.${dt.month}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOTIZEN'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF1E1E1E)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loadError
            ? LoadErrorView(onRetry: () => _data.reload(Domain.notes))
            : _categories.isEmpty
            ? const Center(
                child: Text(
                  'Keine Notizen vorhanden.\nTippe + um zu starten.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white24, fontSize: 15),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: _categories.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Color(0xFF1A1A1A)),
                itemBuilder: (ctx, i) {
                  final cat = _categories[i];
                  final hasContent = cat.content.trim().isNotEmpty;
                  final preview = hasContent
                      ? cat.content.trim().replaceAll('\n', ' ')
                      : 'Leer';

                  return InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteDetailScreen(
                            category: cat,
                            onChanged: () {
                              // Der Detail-Screen ruft das auch aus seinem dispose() heraus.
                              // Dann kann dieser Screen bereits abgebaut sein — speichern
                              // muss trotzdem passieren, damit die letzte Eingabe nicht
                              // verloren geht.
                              if (mounted) setState(() {});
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
                                const SizedBox(height: 5),
                                Text(
                                  preview,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: hasContent
                                        ? Colors.white38
                                        : Colors.white24,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(cat.lastModified),
                                  style: const TextStyle(
                                    color: Colors.white24,
                                    fontSize: 10,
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
