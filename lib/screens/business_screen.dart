import 'package:flutter/material.dart';
import '../widgets/load_error_view.dart';
import '../models/business_idea.dart';
import '../utils/id.dart';
import '../services/business_storage_service.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  final _storage = BusinessStorageService();
  List<BusinessIdea> _ideas = [];
  bool _loading = true;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadIdeas();
      if (!mounted) return;
      setState(() {
        _ideas = loaded;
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
    await _storage.saveIdeas(_ideas);
  }

  void _addIdea() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Neue Idee',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Idee beschreiben ...'),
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
                _ideas.insert(0, BusinessIdea(id: newId(), text: text));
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

  void _editIdea(BusinessIdea idea) {
    final controller = TextEditingController(text: idea.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Idee bearbeiten',
          style: TextStyle(color: Colors.white, letterSpacing: 1),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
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
              final text = controller.text.trim();
              if (text.isEmpty) return;
              setState(() => idea.text = text);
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

  String _formatDate(DateTime dt) {
    const months = [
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
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Heute';
    }
    return '${dt.day}. ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final open = _ideas.where((i) => !i.isDone).length;
    final done = _ideas.where((i) => i.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BUSINESS'),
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
                if (_ideas.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                    child: Row(
                      children: [
                        Text(
                          '$open offen',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '$done umgesetzt',
                          style: const TextStyle(
                            color: Colors.white24,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _ideas.isEmpty
                      ? const Center(
                          child: Text(
                            'Keine Ideen vorhanden.\nTippe + um eine Idee festzuhalten.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(top: 8, bottom: 80),
                          itemCount: _ideas.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFF1A1A1A),
                          ),
                          itemBuilder: (ctx, i) {
                            final idea = _ideas[i];
                            return Dismissible(
                              key: Key(idea.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) {
                                setState(() => _ideas.remove(idea));
                                _save();
                              },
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
                                onTap: () {
                                  setState(() => idea.isDone = !idea.isDone);
                                  _save();
                                },
                                onLongPress: () => _editIdea(idea),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          width: 16,
                                          height: 16,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: idea.isDone
                                                  ? Colors.white24
                                                  : Colors.white54,
                                              width: 1.5,
                                            ),
                                            color: idea.isDone
                                                ? Colors.white24
                                                : Colors.transparent,
                                          ),
                                          child: idea.isDone
                                              ? const Icon(
                                                  Icons.check,
                                                  size: 10,
                                                  color: Colors.black,
                                                )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              idea.text,
                                              style: TextStyle(
                                                color: idea.isDone
                                                    ? Colors.white24
                                                    : Colors.white,
                                                fontSize: 14,
                                                height: 1.5,
                                                decoration: idea.isDone
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                                decorationColor: Colors.white24,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatDate(idea.createdAt),
                                              style: const TextStyle(
                                                color: Colors.white24,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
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
              onPressed: _addIdea,
              child: const Icon(Icons.add),
            ),
    );
  }
}
