import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../data/models/product.dart';
import '../../../services/document_pdf_service.dart';
import '../../../state/app_state.dart';
import 'document_preview_screen.dart';

/// Ticket produit (code-barres + prix) previsualisable et imprimable.
///
/// Equivalent de `startPDFTicket` / `TICKET_PRODUIT.pdf` de l'app historique.
class ProductTicketScreen extends StatelessWidget {
  const ProductTicketScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final company =
        DocumentPreviewScreen.companyFrom(context.read<AppState>());
    return Scaffold(
      appBar: AppBar(title: const Text('Ticket produit')),
      body: PdfPreview(
        build: (format) => DocumentPdfService.buildProductTicket(
          barcode: product.barcode,
          product: product.name,
          price: product.retailPrice1,
          company: company,
        ),
        canChangePageFormat: false,
        canChangeOrientation: false,
        pdfFileName: 'TICKET_${product.barcode}.pdf',
      ),
    );
  }
}
