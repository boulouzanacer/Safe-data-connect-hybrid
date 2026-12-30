import 'row_reader.dart';

/// Entrepot (table `DEPOT1`).
class Depot {
  const Depot({required this.id, required this.code, required this.name});

  final int id;
  final String code;
  final String name;

  factory Depot.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Depot(
      id: r.integer('RECORDID'),
      code: r.text('CODE_DEPOT'),
      name: r.text('NOM_DEPOT'),
    );
  }
}

/// Vendeur (table `VENDEUR`).
class Seller {
  const Seller({required this.id, required this.code, required this.name});

  final int id;
  final String code;
  final String name;

  factory Seller.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Seller(
      id: r.integer('RECORDID'),
      code: r.text('CODE_VENDEUR'),
      name: r.text('NOM_VENDEUR'),
    );
  }
}
