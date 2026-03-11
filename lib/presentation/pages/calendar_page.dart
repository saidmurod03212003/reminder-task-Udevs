import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/bloc/event_event.dart';
import 'package:calendar/presentation/bloc/event_state.dart';
import 'package:calendar/presentation/widgets/custom_calendar.dart';
import 'package:calendar/presentation/pages/add_event_page.dart';
import 'package:calendar/presentation/pages/event_details_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    context.read<EventBloc>().add(LoadMonthEvents(now.year, now.month));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: BlocBuilder<CalendarCubit, CalendarState>(
          builder: (context, state) {
            return Column(
              children: [
                Text(
                  DateFormat('EEEE').format(state.selectedDate),
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text("Select Year"),
                          content: SizedBox(
                            width: 300,
                            height: 300,
                            child: YearPicker(
                              firstDate: DateTime(1950),
                              lastDate: DateTime(2950),
                              selectedDate: state.selectedDate,
                              onChanged: (DateTime dateTime) {
                                Navigator.pop(context);
                                context.read<CalendarCubit>().selectDate(DateTime(dateTime.year, state.selectedDate.month, state.selectedDate.day));
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('dd MMMM yyyy').format(state.selectedDate),
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 16),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: SvgPicture.asset('assets/icons/Notification.svg'),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          _buildViewToggle(),

          const CustomCalendar(),
          

          _buildScheduleHeader(context),
        ],
      ),
    );
  }

  Widget _buildViewToggle() {
    return BlocBuilder<CalendarCubit, CalendarState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM').format(state.selectedDate),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      final newDate = DateTime(state.selectedDate.year, state.selectedDate.month - 1, 1);
                      context.read<CalendarCubit>().selectDate(newDate);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset('assets/icons/short_arrow.svg', width: 14, height: 14, colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      final newDate = DateTime(state.selectedDate.year, state.selectedDate.month + 1, 1);
                      context.read<CalendarCubit>().selectDate(newDate);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: RotatedBox(quarterTurns: 2, child: SvgPicture.asset('assets/icons/short_arrow.svg', width: 14, height: 14, colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn))),
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildScheduleHeader(BuildContext context) {
    return BlocBuilder<CalendarCubit, CalendarState>(
      builder: (context, state) {
        return Expanded(
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withAlpha(26),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                         Navigator.push(
                           context,
                           MaterialPageRoute(builder: (_) => const AddEventPage()),
                         );
                      },
                      child: const Text('+ Add Event', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: BlocBuilder<EventBloc, EventState>(
                    builder: (context, eventState) {
                      if (eventState is EventLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (eventState is EventLoaded) {
                        final selectedDate = state.selectedDate;
                        final dayEvents = eventState.events.where((e) => 
                          e.date.year == selectedDate.year && 
                          e.date.month == selectedDate.month && 
                          e.date.day == selectedDate.day
                        ).toList();

                        if (dayEvents.isEmpty) {
                          return const Center(
                            child: Text(
                              'No events for this day.', 
                              style: TextStyle(color: Colors.grey)
                            )
                          );
                        }

                        return ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: dayEvents.length,
                          itemBuilder: (context, index) {
                            final event = dayEvents[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context, 
                                  MaterialPageRoute(builder: (_) => EventDetailsPage(event: event))
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Color(event.colorCode).withAlpha(51),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border(
                                    top: BorderSide(color: Color(event.colorCode), width: 8),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      event.name,
                                      style: TextStyle(
                                        color: Color(event.colorCode),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      event.description.split('\n')[0],
                                      style: TextStyle(color: Color(event.colorCode).withAlpha(204), fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          'assets/icons/time.svg', 
                                          width: 14, 
                                          height: 14, 
                                          colorFilter: ColorFilter.mode(Color(event.colorCode), BlendMode.srcIn)
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${DateFormat('HH:mm').format(event.startTime)} - ${DateFormat('HH:mm').format(event.endTime)}',
                                          style: TextStyle(color: Color(event.colorCode), fontSize: 12),
                                        ),
                                        if (event.location.isNotEmpty) ...[
                                          const SizedBox(width: 16),
                                          SvgPicture.asset(
                                            'assets/icons/fluent_location-24-filled.svg', 
                                            width: 14, 
                                            height: 14, 
                                            colorFilter: ColorFilter.mode(Color(event.colorCode), BlendMode.srcIn)
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              event.location,
                                              style: TextStyle(color: Color(event.colorCode), fontSize: 12),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
                      return const Center(child: Text('Error loading events.', style: TextStyle(color: Colors.red)));
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
