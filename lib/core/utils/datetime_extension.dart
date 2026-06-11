extension DateTimeFormatting on DateTime {
  // Format tanggal standard untuk UI: "dd Mmm yyyy HH:mm"
  String toAppFormat() {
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
    final dayStr = day.toString().padLeft(2, '0');
    final monthStr = months[month - 1];
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');
    return '$dayStr $monthStr $year $hourStr:$minuteStr';
  }
}
