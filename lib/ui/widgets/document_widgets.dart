import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bon.dart';
import '../screens/pdf/document_preview_screen.dart';
import 'common.dart';

/// Barre de selection d'une date.
class DocumentDateBar extends StatelessWidget {
  const DocumentDateBar({
    super.key,
    required this.date,
    required this.onPick,
    this.labelDate,
  });

  final DateTime date;
  final ValueChanged<DateTime> onPick;
  final String? labelDate;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _pick(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 12),
              Text(
                labelDate ?? Formatters.date(date),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              const Icon(Icons.expand_more_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tuile d'en-tete d'un document (vente, achat, commande).
class BonHeaderTile extends StatelessWidget {
  const BonHeaderTile({super.key, required this.bon, required this.onTap});

  final BonHeader bon;
  final VoidCallback onTap;

  Color get _accent {
    switch (bon.kind) {
      case BonKind.sale:
        return AppColors.success;
      case BonKind.purchase:
        return AppColors.warning;
      case BonKind.saleOrder:
        return AppColors.secondary;
      case BonKind.purchaseOrder:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.receipt_long_rounded,
                        size: 20, color: _accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bon.number,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          bon.partyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.money(bon.bonAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        bon.time ?? '',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  StatusChip(
                    label: '${bon.nbProducts} art.',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  if (bon.paid > 0)
                    StatusChip(
                      label: 'Paye ${Formatters.money(bon.paid)}',
                      color: AppColors.success,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ecran de detail d'un document : en-tete + lignes.
class BonDetailScreen extends StatelessWidget {
  const BonDetailScreen({
    super.key,
    required this.bon,
    required this.linesFuture,
  });

  final BonHeader bon;
  final Future<List<BonLine>> linesFuture;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Document ${bon.number}'),
        actions: [
          IconButton(
            tooltip: 'Imprimer / PDF',
            icon: const Icon(Icons.print_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    DocumentPreviewScreen(bon: bon, lines: linesFuture),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'En-tete',
            child: Column(
              children: [
                InfoRow(
                    label: bon.kind == BonKind.sale ||
                            bon.kind == BonKind.saleOrder
                        ? 'Client'
                        : 'Fournisseur',
                    value: bon.partyName),
                InfoRow(label: 'Date', value: bon.date ?? '—'),
                InfoRow(label: 'Heure', value: bon.time ?? '—'),
                InfoRow(label: 'Articles', value: bon.nbProducts.toString()),
                InfoRow(label: 'Total HT', value: Formatters.money(bon.ht)),
                InfoRow(label: 'TVA', value: Formatters.money(bon.tva)),
                InfoRow(label: 'Timbre', value: Formatters.money(bon.timbre)),
                InfoRow(label: 'Remise', value: Formatters.money(bon.discount)),
                InfoRow(label: 'Total TTC', value: Formatters.money(bon.totalTtc)),
                InfoRow(label: 'Verse', value: Formatters.money(bon.paid)),
                InfoRow(
                    label: 'Reste',
                    value: Formatters.money(bon.remaining),
                    valueColor: AppColors.error),
                if (bon.wilaya != null && bon.wilaya!.isNotEmpty)
                  InfoRow(label: 'Wilaya', value: bon.wilaya!),
                if (bon.phone != null && bon.phone!.isNotEmpty)
                  InfoRow(label: 'Telephone', value: bon.phone!),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Articles',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          AsyncBuilder<List<BonLine>>(
            future: linesFuture,
            loadingMessage: 'Chargement des articles...',
            builder: (context, lines) {
              if (lines.isEmpty) {
                return const EmptyView(
                  message: 'Aucun article',
                  icon: Icons.inventory_2_outlined,
                );
              }
              return Column(
                children: lines
                    .map((line) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _LineTile(line: line),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final BonLine line;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.product,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${line.barcode} • ${Formatters.quantity(line.quantity)} x '
                    '${Formatters.money(line.unitPrice)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              Formatters.money(line.lineTotal),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
