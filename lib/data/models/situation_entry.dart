import 'row_reader.dart';

/// Ligne de situation client / fournisseur.
///
/// Provient des procedures `CSCLIENT` / `CSFOURNIS`. Le code tiers arrive sous
/// `PV_CODE_CLIENT` (client) ou `PV_CODE_FRS` (fournisseur).
class SituationEntry {
  const SituationEntry({
    required this.recordId,
    required this.partyCode,
    required this.documentNumber,
    this.carnetDate,
    this.time,
    this.source,
    this.purchase = 0,
    this.payments = 0,
    this.cumulatedBalance = 0,
    this.remarks,
    this.observation,
  });

  final int recordId;
  final String partyCode;
  final String documentNumber;
  final String? carnetDate;
  final String? time;
  final String? source;
  final num purchase;
  final num payments;
  final num cumulatedBalance;
  final String? remarks;
  final String? observation;

  factory SituationEntry.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return SituationEntry(
      recordId: r.integer('PV_RECORDID'),
      partyCode: r.text('PV_CODE_CLIENT').isEmpty
          ? r.text('PV_CODE_FRS')
          : r.text('PV_CODE_CLIENT'),
      documentNumber: r.text('PV_NUM_BON'),
      carnetDate: r.string('PV_DATE_CARNET'),
      time: r.string('PV_HEURE'),
      source: r.string('PV_SOURCE'),
      purchase: r.number('PV_ACHAT'),
      payments: r.number('PV_VERSEMENTS'),
      cumulatedBalance: r.number('PV_CUMULATED_SOLDE'),
      remarks: r.string('PV_REMARQUES'),
      observation: r.string('PV_OBSERVATION'),
    );
  }
}
