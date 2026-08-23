import 'dart:async';
import 'package:flutter/material.dart';
import '../models/note_category.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({
    super.key,
    required this.category,
    required this.onChanged,
  });

  final NoteCategory category;
  final VoidCallback onChanged;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late final TextEditingController _controller;
  Timer? _debounce;
  bool _saved = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.category.content);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    // Finales Speichern beim Verlassen
    widget.category.content = _controller.text;
    widget.category.lastModified = DateTime.now();
    _controller.dispose();
    // onChanged nicht synchron aus dispose() heraus aufrufen: in dieser Phase
    // ist der Widget-Baum gesperrt, und der Eltern-Screen würde beim setState
    // werfen. Die Daten oben stehen bereits im Modell; nur die Benachrichtigung
    // wird hinter den Frame verschoben.
    final benachrichtigen = widget.onChanged;
    WidgetsBinding.instance.addPostFrameCallback((_) => benachrichtigen());
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _saved = false);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      widget.category.content = value;
      widget.category.lastModified = DateTime.now();
      widget.onChanged();
      if (mounted) setState(() => _saved = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name.toUpperCase()),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: AnimatedOpacity(
              opacity: _saved ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: Colors.white38,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Speichern ...',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF1E1E1E)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: TextField(
            controller: _controller,
            onChanged: _onChanged,
            autofocus: widget.category.content.isEmpty,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.7,
              letterSpacing: 0.2,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: 'Schreibe hier deine Notiz ...',
              hintStyle: TextStyle(color: Colors.white24, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
