import 'package:intl/intl.dart';

class DateTimeService {
  static String formatOrderDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final day = int.parse(DateFormat('d').format(dt));

      String suffix;
      if (day >= 11 && day <= 13) {
        suffix = 'th';
      } else {
        switch (day % 10) {
          case 1:
            suffix = 'st';
            break;
          case 2:
            suffix = 'nd';
            break;
          case 3:
            suffix = 'rd';
            break;
          default:
            suffix = 'th';
        }
      }

      final formatted =
          DateFormat("d MMM yyyy, hh:mm a").format(dt).toLowerCase();

      return formatted.replaceFirstMapped(
        RegExp(r'^\d+'),
        (m) => '$day$suffix',
      );
    } catch (_) {
      return '';
    }
  }
}
