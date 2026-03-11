import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/core/utils/calendar_utils.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';

class YearView extends StatefulWidget {
  const YearView({super.key});

  @override
  State<YearView> createState() => _YearViewState();
}

class _YearViewState extends State<YearView> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: CalendarUtils.initialYearPage);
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
      itemCount: CalendarUtils.maxYear - CalendarUtils.minYear + 1,
      onPageChanged: (page) {
        final newYearDate = CalendarUtils.getYearFromPage(page);
        context.read<CalendarCubit>().selectDate(newYearDate);
      },
      itemBuilder: (context, index) {
        final yearDate = CalendarUtils.getYearFromPage(index);
        return _buildYearGrid(yearDate.year);
      },
    );
  }

  Widget _buildYearGrid(int year) {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.8,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final month = index + 1;
        return _buildMonthThumbnail(year, month);
      },
    );
  }

  Widget _buildMonthThumbnail(int year, int month) {
    final date = DateTime(year, month, 1);
    final days = CalendarUtils.getDaysInMonth(date);
    final monthName = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1];

    return GestureDetector(
      onTap: () {
        context.read<CalendarCubit>().selectDate(date);
        context.read<CalendarCubit>().changeViewType(CalendarViewType.month);
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              monthName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                ),
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final day = days[i];
                  final isCurrentMonth = day.month == month;
                  return Center(
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 8,
                        color: isCurrentMonth ? Colors.black : Colors.transparent,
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
