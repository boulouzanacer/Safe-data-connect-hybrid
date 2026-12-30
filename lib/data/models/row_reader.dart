/// Lecteur tolerant d'une ligne Firebird (les colonnes arrivent en MAJUSCULES).
class RowReader {
  RowReader(this.row);

  final Map<String, dynamic> row;

  String? string(String key) {
    final value = row[key];
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  String text(String key, {String fallback = ''}) => string(key) ?? fallback;

  num number(String key) {
    final value = row[key];
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  int integer(String key) => number(key).toInt();

  double decimal(String key) => number(key).toDouble();

  DateTime? date(String key) {
    final value = row[key];
    return value is DateTime ? value : null;
  }

  Duration? duration(String key) {
    final value = row[key];
    if (value is Duration) return value;
    return null;
  }

  bool has(String key) => row.containsKey(key) && row[key] != null;
}
