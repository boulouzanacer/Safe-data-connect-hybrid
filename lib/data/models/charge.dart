import 'row_reader.dart';

/// Charge (procedure `CSCHARGES`).
class Charge {
  const Charge({
    required this.recordId,
    required this.number,
    this.date,
    this.time,
    this.label,
    this.ht = 0,
    this.tva = 0,
    this.timbre = 0,
    this.ttc = 0,
    this.paymentMode,
    this.user,
    this.subType,
    this.type,
    this.observation,
    this.remarks,
    this.netHt = 0,
    this.netTva = 0,
    this.netTimbre = 0,
    this.netTtc = 0,
  });

  final int recordId;
  final String number;
  final String? date;
  final String? time;
  final String? label;
  final num ht;
  final num tva;
  final num timbre;
  final num ttc;
  final String? paymentMode;
  final String? user;
  final String? subType;
  final String? type;
  final String? observation;
  final String? remarks;
  final num netHt;
  final num netTva;
  final num netTimbre;
  final num netTtc;

  factory Charge.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Charge(
      recordId: r.integer('RECORDID'),
      number: r.text('NUM_CHARGE'),
      date: r.string('DATE_CHARGE'),
      time: r.string('HEURE'),
      label: r.string('LIBELLE'),
      ht: r.number('HT'),
      tva: r.number('TVA'),
      timbre: r.number('TIMBRE'),
      ttc: r.number('TTC'),
      paymentMode: r.string('MODE_RG'),
      user: r.string('UTILISATEUR'),
      subType: r.string('SOUS_TYPE'),
      type: r.string('TYPE_CHARGE'),
      observation: r.string('OBSERVATION'),
      remarks: r.string('REMARQUES'),
      netHt: r.number('MHT'),
      netTva: r.number('MTVA'),
      netTimbre: r.number('MTIMBRE'),
      netTtc: r.number('MTTC'),
    );
  }
}
