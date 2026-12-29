/// Format angka Rupiah, tanggal Indonesia, dan durasi sewa.
class AppFormatters {
  AppFormatters._();

  static const List<String> _monthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _monthsLong = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _daysShort = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static String rupiah(int amount, {bool withSpace = false}) {
    final isNeg = amount < 0;
    final digits = amount.abs().toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buf.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    final prefix = isNeg ? '-Rp' : 'Rp';
    return withSpace ? '$prefix ${buf.toString()}' : '$prefix${buf.toString()}';
  }

  static String dateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} ${_monthsShort[date.month - 1]} ${date.year}';
  }

  static String dateWithDay(DateTime date) {
    final dayName = _daysShort[date.weekday - 1];
    return '$dayName, ${date.day} ${_monthsShort[date.month - 1]} ${date.year}';
  }

  static String dateLong(DateTime date) {
    return '${date.day} ${_monthsLong[date.month - 1]} ${date.year}';
  }

  static String dateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      return '${start.day}–${end.day} ${_monthsShort[end.month - 1]} ${end.year}';
    }
    return '${start.day} ${_monthsShort[start.month - 1]}–${end.day} ${_monthsShort[end.month - 1]} ${end.year}';
  }

  static String dateTimeShort(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${dateShort(date)} • $hh.$mm WIB';
  }

  static int rentalDays(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final diff = e.difference(s).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  static String countdown(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final mins = (clamped ~/ 60).toString().padLeft(2, '0');
    final secs = (clamped % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}
