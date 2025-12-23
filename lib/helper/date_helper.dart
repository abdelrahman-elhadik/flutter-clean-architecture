import 'package:timeago/timeago.dart' as timeago;

class DateHelper {
  static String formatRelativeTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      // Normalize SQLite format: "2023-10-27 10:30:00" -> "2023-10-27T10:30:00Z"
      String formattedStr = dateStr.replaceAll(' ', 'T');
      if (!formattedStr.contains('Z') && !formattedStr.contains('+')) {
        formattedStr += 'Z';
      }
      
      DateTime dateTime = DateTime.parse(formattedStr).toLocal();
      return timeago.format(dateTime);
    } catch (e) {
      return dateStr;
    }
  }
}
