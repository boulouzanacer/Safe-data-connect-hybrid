import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../data/models/bon.dart';
import '../../../services/document_pdf_service.dart';
import '../../../state/app_state.dart';

/// Apercu du document PDF (bons / commandes) avec impression et partage.
///
/// Equivalent Flutter de `ActivityPDF` de l'application historique.
class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({
    super.key,
    required this.bon,
    required this.lines,
  });

  final BonHeader bon;
  final Future<List<BonLine>> lines;

  /// Construit les informations societe depuis l'etat applicatif.
  static CompanyInfo companyFrom(AppState state) => CompanyInfo(
        name: state.companyName,
        activity: state.activityName,
        address: state.companyAddress,
        phone: state.companyPhone,
        logoBase64: state.companyLogo,
      );

  @override
  Widget build(BuildContext context) {
    final company = companyFrom(context.read<AppState>());
    return Scaffold(
      appBar: AppBar(title: Text('Document ${bon.number}')),
      body: PdfPreview(
        build: (format) async {
          final rows = await lines;
          return DocumentPdfService.buildBon(
            bon: bon,
            lines: rows,
            company: company,
          );
        },
        canChangePageFormat: false,
        canChangeOrientation: false,
        pdfFileName: 'BON_${bon.number}.pdf',
      ),
    );
  }
}
