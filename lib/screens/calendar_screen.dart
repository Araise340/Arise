import 'package:flutter/material.dart';
import '../widgets/load_error_view.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/calendar_event.dart';
import '../utils/id.dart';
import '../services/calendar_storage_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _storage = CalendarStorageService();
  List<CalendarEvent> _events = [];
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool _loading = true;
  bool _loadError = false;

  static const _monthNames = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];
  static const _monthNamesShort = [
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
  static const _weekdaysShort = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await _storage.loadEvents();
      if (!mounted) return;
      setState(() {
        _events = loaded;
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
    await _storage.saveEvents(_events);
  }

  List<CalendarEvent> _eventsForDay(DateTime day) {
    final key = CalendarEvent.dateKey(day);
    return _events.where((e) => e.date == key).toList();
  }

  String _dayTitle(DateTime dt) {
    final now = DateTime.now();
    if (isSameDay(dt, now)) return 'Heute';
    if (isSameDay(dt, now.subtract(const Duration(days: 1)))) return 'Gestern';
    return '${_weekdaysShort[dt.weekday - 1]}, ${dt.day}. ${_monthNamesShort[dt.month - 1]}';
  }

  void _addEvent() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text(
          _dayTitle(_selectedDay).toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            letterSpacing: 1,
            fontSize: 14,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'z.B. Arbeit 9–17 Uhr, Arzttermin ...',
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
                _events.add(
                  CalendarEvent(
                    id: newId(),
                    text: text,
                    date: CalendarEvent.dateKey(_selectedDay),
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

  void _deleteEvent(CalendarEvent event) {
    setState(() => _events.remove(event));
    _save();
  }

  void _editEvent(CalendarEvent event) {
    final controller = TextEditingController(text: event.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          'Eintrag bearbeiten',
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
              final text = controller.text.trim();
              if (text.isEmpty) return;
              setState(() => event.text = text);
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

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _eventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KALENDER'),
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
                TableCalendar(
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2100),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    });
                  },
                  onPageChanged: (focused) => _focusedDay = focused,
                  eventLoader: (day) => _eventsForDay(day),
                  calendarBuilders: CalendarBuilders(
                    dowBuilder: (ctx, day) => Center(
                      child: Text(
                        _weekdaysShort[day.weekday - 1],
                        style: const TextStyle(
                          color: Colors.white24,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    headerTitleBuilder: (ctx, day) => Center(
                      child: Text(
                        '${_monthNames[day.month - 1].toUpperCase()} ${day.year}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                    weekendTextStyle: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                    outsideTextStyle: const TextStyle(
                      color: Colors.white12,
                      fontSize: 13,
                    ),
                    todayDecoration: BoxDecoration(
                      border: Border.all(color: Colors.white38),
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: const TextStyle(
                      color: Colors.black,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: Colors.white54,
                      shape: BoxShape.circle,
                    ),
                    markerSize: 4,
                    markersMaxCount: 3,
                    markerMargin: const EdgeInsets.symmetric(horizontal: 0.5),
                    cellMargin: const EdgeInsets.all(5),
                    outsideDaysVisible: false,
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    leftChevronIcon: Icon(
                      Icons.chevron_left,
                      color: Colors.white38,
                      size: 20,
                    ),
                    rightChevronIcon: Icon(
                      Icons.chevron_right,
                      color: Colors.white38,
                      size: 20,
                    ),
                    headerPadding: EdgeInsets.symmetric(vertical: 14),
                    titleTextStyle: TextStyle(fontSize: 0),
                  ),
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      color: Colors.white24,
                      fontSize: 11,
                    ),
                    weekendStyle: TextStyle(
                      color: Colors.white24,
                      fontSize: 11,
                    ),
                  ),
                ),
                // Selected day header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFF1A1A1A)),
                      bottom: BorderSide(color: Color(0xFF1A1A1A)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _dayTitle(_selectedDay).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _addEvent,
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white38, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Hinzufügen',
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Events for selected day
                Expanded(
                  child: selectedEvents.isEmpty
                      ? const Center(
                          child: Text(
                            'Kein Eintrag für diesen Tag.',
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(top: 4, bottom: 40),
                          itemCount: selectedEvents.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFF1A1A1A),
                          ),
                          itemBuilder: (ctx, i) {
                            final event = selectedEvents[i];
                            return Dismissible(
                              key: Key(event.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _deleteEvent(event),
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
                                onLongPress: () => _editEvent(event),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: Colors.white54,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          event.text,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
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
              onPressed: _addEvent,
              child: const Icon(Icons.add),
            ),
    );
  }
}
