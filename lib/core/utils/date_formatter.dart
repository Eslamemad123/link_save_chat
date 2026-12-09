class DateFormatter {
  static String formatChatTimestamp(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();

    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final dateUtc = DateTime.utc(dateTime.year, dateTime.month, dateTime.day);
    final differenceInCalendarDays = todayUtc.difference(dateUtc).inDays;

    if (differenceInCalendarDays <= 0) {
      final hourInt = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final hour = hourInt.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    } else if (differenceInCalendarDays == 1) {
      return 'Yesterday';
    } else if (differenceInCalendarDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[dateTime.weekday - 1];
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (now.year == dateTime.year) {
      return '${months[dateTime.month - 1]} ${dateTime.day}';
    }
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }
}
