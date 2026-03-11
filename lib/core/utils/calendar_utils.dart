class CalendarUtils {
  static const int minYear = 1950;
  static const int maxYear = 2950;
  static final DateTime minDate = DateTime(minYear, 1, 1);
  static final DateTime maxDate = DateTime(maxYear, 12, 31);

  static int get initialMonthPage {
    final now = DateTime.now();
    return (now.year - minYear) * 12 + now.month - 1;
  }

  static int get initialYearPage {
    return DateTime.now().year - minYear;
  }

  static DateTime getMonthFromPage(int page) {
    int year = minYear + (page ~/ 12);
    int month = (page % 12) + 1;
    return DateTime(year, month, 1);
  }

  static DateTime getYearFromPage(int page) {
    return DateTime(minYear + page, 1, 1);
  }

  static DateTime getWeekFromPage(int page) {

    return minDate.add(Duration(days: page * 7));
  }
  
  static DateTime getDayFromPage(int page) {
    return minDate.add(Duration(days: page));
  }

  static int get initialWeekPage {
    final now = DateTime.now();
    return now.difference(minDate).inDays ~/ 7;
  }
  
  static int get initialDayPage {
    final now = DateTime.now();
    return now.difference(minDate).inDays;
  }

  static List<DateTime> getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    
    int firstWeekday = firstDay.weekday % 7; 

    List<DateTime> days = [];
    

    final prevMonth = DateTime(month.year, month.month - 1);
    final prevMonthDays = DateTime(month.year, month.month, 0).day;
    for (int i = firstWeekday - 1; i >= 0; i--) {
      days.add(DateTime(prevMonth.year, prevMonth.month, prevMonthDays - i));
    }


    for (int i = 1; i <= lastDay.day; i++) {
       days.add(DateTime(month.year, month.month, i));
    }


    int remaining = (7 - (days.length % 7)) % 7;
    for(int i = 1; i <= remaining; i++) {
        days.add(DateTime(month.year, month.month+1, i));
    }

    return days;
  }
}
