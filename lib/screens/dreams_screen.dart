import 'package:flutter/material.dart';
import '../state/app_data.dart';
import '../state/app_scope.dart';
import '../widgets/load_error_view.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/dream_entry.dart';
import '../utils/date_utils.dart' as du;
import 'dream_detail_screen.dart';

class DreamsScreen extends StatefulWidget {
  const DreamsScreen({super.key});

  @override
  State<DreamsScreen> createState() => _DreamsScreenState();
}

class _DreamsScreenState extends State<DreamsScreen> {
  late AppData _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Einmalig merken. Ein Zugriff über den Kontext während des
    // Abbaus eines Kind-Screens (dessen dispose() onChanged aufruft)
    // würde sonst eine Abhängigkeit im falschen Moment registrieren.
    _data = AppScope.of(context);
  }

  Map<String, DreamEntry> get _entries => _data.dreams;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool get _loadError => _data.hasError(Domain.dreams);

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

  Future<void> _save() => _data.save(Domain.dreams);

  static String _dateKey(DateTime day) => du.dateKey(day);

  String _dayTitle(DateTime dt) {
    final now = DateTime.now();
    if (isSameDay(dt, now)) return 'Heute';
    if (isSameDay(dt, now.subtract(const Duration(days: 1)))) return 'Gestern';
    return '${_weekdaysShort[dt.weekday - 1]}, ${dt.day}. ${_monthNamesShort[dt.month - 1]}';
  }

  void _openEntry(DateTime day) {
    final key = _dateKey(day);
    _entries.putIfAbsent(key, () => DreamEntry(date: key));
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DreamDetailScreen(
          entry: _entries[key]!,
          title: _dayTitle(day),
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
    ).then((_) => setState(() {}));
  }

  List<DreamEntry> get _sortedEntries {
    final list = _entries.values
        .where((e) => e.content.trim().isNotEmpty)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TRÄUME'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF1E1E1E)),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loadError
            ? LoadErrorView(onRetry: () => _data.reload(Domain.dreams))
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
                      _openEntry(selected);
                    },
                    onPageChanged: (focused) {
                      _focusedDay = focused;
                    },
                    eventLoader: (day) {
                      final key = _dateKey(day);
                      return (_entries[key]?.content.trim().isNotEmpty ?? false)
                          ? [true]
                          : [];
                    },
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
                      markersMaxCount: 1,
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
                  Container(height: 1, color: const Color(0xFF1A1A1A)),
                  Expanded(
                    child: _sortedEntries.isEmpty
                        ? const Center(
                            child: Text(
                              'Noch keine Träume aufgeschrieben.\nTippe auf einen Tag im Kalender.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(top: 4, bottom: 40),
                            itemCount: _sortedEntries.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              color: Color(0xFF1A1A1A),
                            ),
                            itemBuilder: (ctx, i) {
                              final entry = _sortedEntries[i];
                              final dt = DateTime.parse(entry.date);
                              return InkWell(
                                onTap: () => _openEntry(dt),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 36,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              dt.day.toString(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700,
                                                height: 1,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              _monthNamesShort[dt.month - 1],
                                              style: const TextStyle(
                                                color: Colors.white38,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Container(
                                        width: 1,
                                        height: 34,
                                        color: const Color(0xFF2A2A2A),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Text(
                                          entry.content.trim().replaceAll(
                                            '\n',
                                            ' ',
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 13,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: Colors.white12,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
