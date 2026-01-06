import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import 'event_detail_page.dart';

class EventCalendarPage extends StatefulWidget {
  const EventCalendarPage({super.key});

  @override
  State<EventCalendarPage> createState() => _EventCalendarPageState();
}

class _EventCalendarPageState extends State<EventCalendarPage> {
  Map<DateTime, List<EventModel>> eventsByDate = {};
  bool isLoading = true;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    loadEvents();
  }

  DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> loadEvents() async {
    setState(() => isLoading = true);
    try {
      final service = EventService();
      final all = await service.getAllEvents();

      final Map<DateTime, List<EventModel>> map = {};
      for (final ev in all) {
        final dt = DateTime.parse(ev.date);
        final key = _stripTime(dt);
        map.putIfAbsent(key, () => []).add(ev);
      }

      setState(() {
        eventsByDate = map;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error loading events for calendar: $e");
    }
  }

  List<EventModel> _getEventsForDay(DateTime day) {
    return eventsByDate[_stripTime(day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kalender Event"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                TableCalendar<EventModel>(
                  firstDay: DateTime.now().subtract(const Duration(days: 365)),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  eventLoader: _getEventsForDay,
                  calendarFormat: CalendarFormat.month,
                  headerStyle: const HeaderStyle(formatButtonVisible: false),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      if (events.isNotEmpty) {
                        return Positioned(
                          bottom: 4,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.redAccent,
                            ),
                          ),
                        );
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Show list of events for selected day
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: _getEventsForDay(_selectedDay ?? _focusedDay).isEmpty
                        ? Center(
                            child: Text(
                              "Tidak ada event pada ${DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDay ?? _focusedDay)}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _getEventsForDay(
                              _selectedDay ?? _focusedDay,
                            ).length,
                            itemBuilder: (context, index) {
                              final ev = _getEventsForDay(
                                _selectedDay ?? _focusedDay,
                              )[index];
                              return Card(
                                margin: const EdgeInsets.only(
                                  bottom: 12,
                                  top: 6,
                                ),
                                child: ListTile(
                                  leading: ev.image != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            "https://soth-ebancong.my.id/storage/${ev.image}",
                                            width: 56,
                                            height: 56,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.event,
                                            color: Colors.blue,
                                          ),
                                        ),
                                  title: Text(ev.title),
                                  subtitle: Text(
                                    "${ev.startTime ?? '-'} • ${ev.location ?? '-'}",
                                  ),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EventDetailPage(event: ev),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
