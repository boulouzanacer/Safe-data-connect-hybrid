import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/product.dart';
import '../../widgets/common.dart';
import '../pdf/product_ticket_screen.dart';

/// Detail d'un produit : informations, prix, stock.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          IconButton(
            tooltip: 'Imprimer le ticket',
            icon: const Icon(Icons.print_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProductTicketScreen(product: p),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.inventory_2_rounded,
                        size: 32, color: AppColors.success),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ref: ${p.reference}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        StatusChip(
                          label: p.isLowStock
                              ? 'Rupture de stock'
                              : 'Stock ${Formatters.quantity(p.stock)}',
                          color:
                              p.isLowStock ? AppColors.error : AppColors.success,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Informations',
            child: Column(
              children: [
                InfoRow(label: 'Code-barres', value: p.barcode),
                InfoRow(label: 'Famille', value: p.family ?? '—'),
                InfoRow(label: 'Colissage', value: p.packaging.toString()),
                InfoRow(label: 'TVA', value: '${Formatters.number(p.tva)} %'),
                InfoRow(
                    label: 'Gestion lot',
                    value: p.manageBatch ? 'Oui' : 'Non'),
                InfoRow(
                    label: 'Matiere premiere',
                    value: p.rawMaterial ? 'Oui' : 'Non'),
                if (p.detail != null && p.detail!.isNotEmpty)
                  InfoRow(label: 'Detail', value: p.detail!),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Prix HT',
            child: Column(
              children: [
                InfoRow(
                    label: 'Prix achat',
                    value: Formatters.money(p.purchasePrice)),
                InfoRow(
                    label: 'PAMP', value: Formatters.money(p.pampPrice)),
                InfoRow(
                    label: 'Prix 1', value: Formatters.money(p.retailPrice1)),
                InfoRow(
                    label: 'Prix 2', value: Formatters.money(p.retailPrice2)),
                InfoRow(
                    label: 'Prix 3', value: Formatters.money(p.retailPrice3)),
                InfoRow(
                    label: 'Prix 4', value: Formatters.money(p.retailPrice4)),
                InfoRow(
                    label: 'Prix 5', value: Formatters.money(p.retailPrice5)),
                InfoRow(
                    label: 'Prix 6', value: Formatters.money(p.retailPrice6)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
