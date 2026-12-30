import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models/bon.dart';

/// Informations d'en-tete des documents (societe).
class CompanyInfo {
  const CompanyInfo({
    this.name = '',
    this.activity = '',
    this.address = '',
    this.phone = '',
    this.logoBase64,
  });

  final String name;
  final String activity;
  final String address;
  final String phone;
  final String? logoBase64;
}

/// Generation des documents PDF (bons, tickets), reprise de `GeneratePDF`
/// de l'application historique : en-tete societe, tableau monospace, totaux.
abstract final class DocumentPdfService {
  // Polices standard PDF (monospace pour le rendu tabulaire fidele).
  static final pw.Font _mono = pw.Font.courier();
  static final pw.Font _monoBold = pw.Font.courierBold();
  static final pw.Font _sans = pw.Font.helvetica();
  static final pw.Font _sansBold = pw.Font.helveticaBold();

  /// Construit le PDF d'un bon (vente, achat ou commande).
  static Future<Uint8List> buildBon({
    required BonHeader bon,
    required List<BonLine> lines,
    required CompanyInfo company,
  }) async {
    final doc = pw.Document();
    final title = _titleFor(bon.kind);
    final partyLabel = _partyLabel(bon.kind);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _header(company),
            pw.SizedBox(height: 12),
            pw.Divider(thickness: 1.2),
            pw.SizedBox(height: 6),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('$title ${bon.number}',
                          style: pw.TextStyle(
                              font: _sansBold, fontSize: 12)),
                      pw.Text('Mode de paiement : ${bon.paymentMode ?? 'A TERME'}',
                          style: pw.TextStyle(font: _sans, fontSize: 9)),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('$partyLabel : ${bon.partyName}',
                        style: pw.TextStyle(font: _sansBold, fontSize: 9)),
                    if ((bon.address ?? '').isNotEmpty)
                      pw.Text(bon.address!,
                          style: pw.TextStyle(font: _sans, fontSize: 8)),
                    pw.Text('Date : ${bon.date ?? ''} ${bon.time ?? ''}',
                        style: pw.TextStyle(font: _sansBold, fontSize: 9)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            _tableHeader(),
            ..._lineRows(lines),
            pw.SizedBox(height: 10),
            _totals(bon, lines),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Ticket simplifie d'un produit (code-barres + prix), comme `startPDFTicket`.
  static Future<Uint8List> buildProductTicket({
    required String barcode,
    required String product,
    required num price,
    required CompanyInfo company,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(226, 180, marginAll: 8),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (company.name.isNotEmpty)
              pw.Text(company.name,
                  style: pw.TextStyle(font: _sansBold, fontSize: 9)),
            pw.SizedBox(height: 4),
            pw.Text(product,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(font: _sans, fontSize: 8)),
            pw.SizedBox(height: 4),
            pw.Text('${_f2(price)} DA',
                style: pw.TextStyle(font: _sansBold, fontSize: 14)),
            pw.SizedBox(height: 6),
            pw.BarcodeWidget(
              barcode: pw.Barcode.code128(),
              data: barcode,
              width: 180,
              height: 50,
              drawText: true,
              textStyle: pw.TextStyle(font: _sans, fontSize: 7),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  // ---------------------------------------------------------------------------
  // Rendu
  // ---------------------------------------------------------------------------

  static pw.Widget _header(CompanyInfo company) {
    final logo = _decodeLogo(company.logoBase64);
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (company.name.isNotEmpty)
                pw.Text(company.name,
                    style: pw.TextStyle(font: _sansBold, fontSize: 16)),
              if (company.activity.isNotEmpty)
                pw.Text(company.activity,
                    style: pw.TextStyle(font: _sans, fontSize: 11)),
              if (company.address.isNotEmpty)
                pw.Text(company.address,
                    style: pw.TextStyle(font: _sans, fontSize: 10)),
              if (company.phone.isNotEmpty)
                pw.Text('Tel : ${company.phone}',
                    style: pw.TextStyle(font: _sans, fontSize: 10)),
            ],
          ),
        ),
        if (logo != null) pw.Image(logo, width: 70, height: 70),
      ],
    );
  }

  static pw.Widget _tableHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(_separator(), style: pw.TextStyle(font: _mono, fontSize: 7)),
        pw.Text(
          _createLine('N°', '${_spaces(25)}DESIGNATION', 'NBRE CO', 'COLIS',
              'QTE', 'U.G', 'PRIX U${_spaces(3)}'),
          style: pw.TextStyle(font: _monoBold, fontSize: 7),
        ),
        pw.Text(_separator(), style: pw.TextStyle(font: _mono, fontSize: 7)),
      ],
    );
  }

  static List<pw.Widget> _lineRows(List<BonLine> lines) {
    final rows = <pw.Widget>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final nc = line.packages != 0 ? _f0q(line.packages) : '';
      final colissage = line.packages != 0 ? _f0q(line.packaging) : '';
      final gratuit = line.freeQuantity != 0 ? _f0q(line.freeQuantity) : '';
      rows.add(pw.Text(
        _createLine(
          '${i + 1}',
          line.product,
          nc,
          colissage,
          _f0q(line.quantity),
          gratuit,
          _f2(line.unitPrice),
        ),
        style: pw.TextStyle(font: _mono, fontSize: 7),
      ));
      rows.add(
          pw.Text(_separator(), style: pw.TextStyle(font: _mono, fontSize: 7)));
    }
    return rows;
  }

  static pw.Widget _totals(BonHeader bon, List<BonLine> lines) {
    final children = <pw.Widget>[];
    final totalQty = lines.fold<num>(0, (sum, l) => sum + l.quantity);

    children.add(pw.Text(
      'Nombre de produit : ${lines.length}, '
      'Total quantité : ${_f0q(totalQty)}',
      style: pw.TextStyle(font: _sans, fontSize: 9),
    ));
    children.add(pw.SizedBox(height: 6));
    children.add(_totRow('ANCIEN SOLDE', bon.oldBalance));
    children.add(_totRow('MONTANT BON', bon.bonAmount));
    children.add(_totRow('VERSEMENT', bon.paid));
    children.add(_totRow('NOUVEAU SOLDE', bon.remaining));
    children.add(pw.SizedBox(height: 6));
    children.add(_totRow('TOTAL HT', bon.ht));
    if (bon.tva != 0) children.add(_totRow('TVA', bon.tva));
    if (bon.timbre != 0) children.add(_totRow('TIMBRE', bon.timbre));
    if (bon.discount != 0) children.add(_totRow('REMISE', bon.discount));
    children.add(_totRow('TOTAL TTC', bon.totalTtc, bold: true));
    children.add(_totRow('NET A PAYER', bon.bonAmount, bold: true));

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  static pw.Widget _totRow(String label, num value, {bool bold = false}) {
    return pw.Text(
      '|${_center(19, label)}|${_right(12, _f2(value))}|',
      style: pw.TextStyle(font: bold ? _monoBold : _mono, fontSize: 8),
    );
  }

  // ---------------------------------------------------------------------------
  // Mise en page monospace (fidele aux helpers Java)
  // ---------------------------------------------------------------------------

  static String _createLine(String n, String produit, String nbreColis,
      String colissage, String qte, String gratuit, String pU) {
    final name = produit.length > 61 ? produit.substring(0, 61) : produit;
    return '|${_center(5, n)}| $name${_spaces(61 - name.length)}|'
        '${_center(7, nbreColis)}|${_center(8, colissage)}|'
        '${_center(11, qte)}|${_center(7, gratuit)}|${_right(12, pU)}|';
  }

  static String _separator() => '-' * 120;

  static String _spaces(int count) => count <= 0 ? '' : ' ' * count;

  static String _center(int size, String value) {
    final diff = size - value.length;
    if (diff <= 0) return value;
    return _spaces(diff ~/ 2) + value + _spaces(diff ~/ 2 + diff % 2);
  }

  static String _right(int size, String value) {
    if (value.isEmpty) return _spaces(size);
    final diff = size - value.length;
    return _spaces(diff) + value;
  }

  // ---------------------------------------------------------------------------
  // Aides
  // ---------------------------------------------------------------------------

  static String _titleFor(BonKind kind) {
    switch (kind) {
      case BonKind.sale:
        return 'BON DE LIVRAISON N°:';
      case BonKind.purchase:
        return 'BON DE RECEPTION N°:';
      case BonKind.saleOrder:
      case BonKind.purchaseOrder:
        return 'BON DE COMMANDE N°:';
    }
  }

  static String _partyLabel(BonKind kind) {
    switch (kind) {
      case BonKind.sale:
      case BonKind.saleOrder:
        return 'Client';
      case BonKind.purchase:
      case BonKind.purchaseOrder:
        return 'Fournisseur';
    }
  }

  static String _f2(num value) => value.toStringAsFixed(2);

  static String _f0q(num value) {
    final text = value.toStringAsFixed(2);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static pw.ImageProvider? _decodeLogo(String? base64Logo) {
    if (base64Logo == null || base64Logo.isEmpty) return null;
    try {
      return pw.MemoryImage(base64Decode(base64Logo));
    } catch (_) {
      return null;
    }
  }
}
