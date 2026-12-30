import 'row_reader.dart';

/// Fournisseur (table FOURNIS).
class Supplier {
  const Supplier({
    required this.code,
    required this.name,
    this.address,
    this.phone,
    this.numRc,
    this.numArt,
    this.numIf,
    this.numIs,
    this.totalPurchases = 0,
    this.totalPayments = 0,
    this.balance = 0,
  });

  final String code;
  final String name;
  final String? address;
  final String? phone;
  final String? numRc;
  final String? numArt;
  final String? numIf;
  final String? numIs;
  final num totalPurchases;
  final num totalPayments;
  final num balance;

  factory Supplier.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Supplier(
      code: r.text('CODE_FRS'),
      name: r.text('FOURNIS'),
      address: r.string('ADRESSE'),
      phone: r.string('TEL'),
      numRc: r.string('NUM_RC'),
      numArt: r.string('NUM_ART'),
      numIf: r.string('NUM_IF'),
      numIs: r.string('NUM_IS'),
      totalPurchases: r.number('ACHATS'),
      totalPayments: r.number('VERSER'),
      balance: r.number('SOLDE'),
    );
  }
}
