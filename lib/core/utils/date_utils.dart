import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final _dateFormatBR = DateFormat('dd/MM/yyyy');
  static final _dateTimeFormatBR = DateFormat('dd/MM/yyyy HH:mm');
  static final _timeFormat = DateFormat('HH:mm');
  static final _monthDayFormat = DateFormat('dd/MM');
  static final _greetingFormat = DateFormat('EEEE, dd \'de\' MMMM', 'pt_BR');
  static final _storageDateFormat = DateFormat('yyyy-MM-dd');
  static final _storageDateTimeFormat = DateFormat('yyyy-MM-dd HH:mm');

  static String formatBR(DateTime date) => _dateFormatBR.format(date);
  static String formatDateTimeBR(DateTime date) =>
      _dateTimeFormatBR.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatMonthDay(DateTime date) => _monthDayFormat.format(date);
  static String formatGreeting(DateTime date) {
    final str = _greetingFormat.format(date);
    return str[0].toUpperCase() + str.substring(1);
  }

  static String formatStorage(DateTime date) => _storageDateFormat.format(date);
  static String formatStorageDateTime(DateTime date) =>
      _storageDateTimeFormat.format(date);

  static DateTime? tryParseStorage(String value) {
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  static DateTime? tryParseBR(String value) {
    try {
      return _dateFormatBR.parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  static DateTime? tryParseStorageDateTime(String value) {
    try {
      return _storageDateTimeFormat.parse(value);
    } catch (_) {
      return null;
    }
  }

  static String fromStorageToBR(String storageDate) {
    final date = tryParseStorage(storageDate);
    if (date == null) return storageDate;
    return formatBR(date);
  }

  static String fromStorageToDateTimeBR(String storageDate) {
    final date = tryParseStorage(storageDate);
    if (date == null) return storageDate;
    return formatDateTimeBR(date);
  }

  static String fromStorageToTime(String storageDate) {
    final date = tryParseStorage(storageDate);
    if (date == null) return storageDate;
    return formatTime(date);
  }

  static String todayStorage() => formatStorage(DateTime.now());
  static String nowStorage() => formatStorageDateTime(DateTime.now());
}
