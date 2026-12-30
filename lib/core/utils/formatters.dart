import 'package:intl/intl.dart';

/// Formatage des montants, dates et textes pour l'affichage.
abstract final class Formatters {
  static final NumberFormat _amount = NumberFormat('#,##0.00');
  static final NumberFormat _integer = NumberFormat('#,##0');
  static final NumberFormat _quantity = NumberFormat('#,##0.###');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _shortDate = DateFormat('dd/MM/yy');

  /// Montant avec le suffixe monetaire (DA par defaut).
  static String money(num? value, {String suffix = ' DA'}) {
    if (value == null) return '—';
    return '${_amount.format(value)}$suffix';
  }

  static String number(num? value) =>
      value == null ? '—' : _integer.format(value);

  static String quantity(num? value) =>
      value == null ? '—' : _quantity.format(value);

  static String date(DateTime? value) => value == null ? '—' : _date.format(value);

  static String shortDate(DateTime? value) =>
      value == null ? '—' : _shortDate.format(value);

  static String dateTime(DateTime? value) =>
      value == null ? '—' : _dateTime.format(value);

  /// Convertit une duree (colonne TIME) en `HH:mm`.
  static String time(Duration? value) {
    if (value == null) return '—';
    final hours = value.inHours.toString().padLeft(2, '0');
    final minutes = (value.inMinutes % 60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  /// Transforme une date Firebird (colonne DATE seule) en chaine SQL `yyyy-MM-dd`.
  static String sqlDate(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  static String value(dynamic raw) {
    if (raw == null) return '';
    if (raw is DateTime) return date(raw);
    if (raw is num) return _quantity.format(raw);
    return raw.toString();
  }
}
