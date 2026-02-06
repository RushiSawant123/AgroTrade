class DateTimeFormatter {
  static String format(DateTime date) {
    final day = date.day;
    final suffix = _daySuffix(day);

    final months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];

    final month = months[date.month - 1];
    final year = date.year;

    int hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final isPm = hour >= 12;

    hour = hour % 12;
    if (hour == 0) hour = 12;

    return "$day$suffix $month $year, $hour:$minute ${isPm ? 'pm' : 'am'}";
  }

  static String _daySuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1: return 'st';
      case 2: return 'nd';
      case 3: return 'rd';
      default: return 'th';
    }
  }
}
