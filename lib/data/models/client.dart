import 'row_reader.dart';

/// Client (table CLIENTS).
class Client {
  const Client({
    required this.code,
    required this.name,
    this.phone,
    this.wilaya,
    this.commune,
    this.address,
    this.numRc,
    this.numIf,
    this.numIs,
    this.numArt,
    this.modeTarif,
    this.totalPurchases = 0,
    this.totalPayments = 0,
    this.balance = 0,
    this.initialBalance = 0,
    this.latitude,
    this.longitude,
    this.creditLimit = 0,
  });

  final String code;
  final String name;
  final String? phone;
  final String? wilaya;
  final String? commune;
  final String? address;
  final String? numRc;
  final String? numIf;
  final String? numIs;
  final String? numArt;
  final String? modeTarif;
  final num totalPurchases;
  final num totalPayments;
  final num balance;
  final num initialBalance;
  final double? latitude;
  final double? longitude;
  final num creditLimit;

  bool get hasLocation => latitude != null && longitude != null;

  /// Marge de credit restante.
  num get availableCredit => creditLimit - balance;

  factory Client.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Client(
      code: r.text('CODE_CLIENT'),
      name: r.text('CLIENT'),
      phone: r.string('TEL'),
      wilaya: r.string('WILAYA'),
      commune: r.string('COMMUNE'),
      address: r.string('ADRESSE'),
      numRc: r.string('NUM_RC'),
      numIf: r.string('NUM_IF'),
      numIs: r.string('NUM_IS'),
      numArt: r.string('NUM_ART'),
      modeTarif: r.string('MODE_TARIF'),
      totalPurchases: r.number('ACHATS'),
      totalPayments: r.number('VERSER'),
      balance: r.number('SOLDE'),
      initialBalance: r.number('SOLDE_INI'),
      latitude: r.has('LATITUDE') ? r.decimal('LATITUDE') : null,
      longitude: r.has('LONGITUDE') ? r.decimal('LONGITUDE') : null,
      creditLimit: r.number('CREDIT_LIMIT'),
    );
  }
}
