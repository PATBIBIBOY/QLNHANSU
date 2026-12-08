class AppFormatters {
  static String currency(double value) {
    final isNeg = value < 0;
    final rounded = value.abs().round();
    final digits = rounded.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNeg ? '-' : ''}$buffer đ';
  }

  static String compactCurrency(double value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1e9) {
      return '$sign${(abs / 1e9).toStringAsFixed(2).replaceAll('.', ',')} tỷ';
    }
    if (abs >= 1e6) {
      return '$sign${(abs / 1e6).toStringAsFixed(1).replaceAll('.', ',')} tr';
    }
    if (abs >= 1e3) {
      return '$sign${(abs / 1e3).toStringAsFixed(0)} k';
    }
    return currency(value);
  }

  static String quantity(double value) {
    if (value == value.roundToDouble()) {
      final digits = value.round().toString();
      final buffer = StringBuffer();
      for (var i = 0; i < digits.length; i++) {
        final posFromEnd = digits.length - i;
        buffer.write(digits[i]);
        if (posFromEnd > 1 && posFromEnd % 3 == 1) {
          buffer.write('.');
        }
      }
      return buffer.toString();
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  static String date(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  static String dateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${date(dt)} $h:$min';
  }

  static String monthYear(int year, int month) {
    return 'Tháng ${month.toString().padLeft(2, '0')}/$year';
  }

  static String weekdayVi(DateTime dt) {
    switch (dt.weekday) {
      case DateTime.monday:
        return 'T2';
      case DateTime.tuesday:
        return 'T3';
      case DateTime.wednesday:
        return 'T4';
      case DateTime.thursday:
        return 'T5';
      case DateTime.friday:
        return 'T6';
      case DateTime.saturday:
        return 'T7';
      case DateTime.sunday:
        return 'CN';
      default:
        return '';
    }
  }

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}
