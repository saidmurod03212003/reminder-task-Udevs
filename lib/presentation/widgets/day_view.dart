import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:calendar/core/utils/calendar_utils.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/bloc/event_state.dart';
import 'package:calendar/presentation/bloc/event_event.dart';

class DayView extends StatefulWidget {
  const DayView({super.key});

  @override
  State<DayView> createState() => _DayViewState();
}

class _DayViewState extends State<DayView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: CalendarUtils.initialDayPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      itemCount: (CalendarUtils.maxYear - CalendarUtils.minYear + 1) * 365,
      onPageChanged: (page) {
        final newDate = CalendarUtils.getDayFromPage(page);
        context.read<CalendarCubit>().selectDate(newDate);
        context.read<EventBloc>().add(LoadDateEvents(newDate));
      },
      itemBuilder: (context, index) {
        final day = CalendarUtils.getDayFromPage(index);
        return _buildDayContent(day);
      },
    );
  }

  Widget _buildDayContent(DateTime day) {
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        if (state is EventLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is EventLoaded) {
          final dayEvents = state.events.where((e) => 
            e.date.year == day.year && 
            e.date.month == day.month && 
            e.date.day == day.day).toList();

          if (dayEvents.isEmpty) {
            return Center(
              child: Text(
                'No events for ${DateFormat('dd MMM yyyy').format(day)}',
                style: const TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: dayEvents.length,
            itemBuilder: (context, index) {
              final event = dayEvents[index];
              return Card(
                color: Color(event.colorCode),
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  title: Text(
                    event.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${DateFormat('HH:mm').format(event.startTime)} - ${DateFormat('HH:mm').format(event.endTime)}\n${event.location}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              );
            },
          );
        } else if (state is EventError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const Center(child: Text('Load events.'));
      },
    );
  }
}
