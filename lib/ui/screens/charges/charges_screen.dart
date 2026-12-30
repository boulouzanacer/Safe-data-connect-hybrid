import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/charge.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/document_widgets.dart';

/// Liste des charges d'une date (procedure `CSCHARGES`).
class ChargesScreen extends StatefulWidget {
  const ChargesScreen({super.key});

  static const String route = '/charges';

  @override
  State<ChargesScreen> createState() => _ChargesScreenState();
}

class _ChargesScreenState extends State<ChargesScreen> {
  static const ChargeRepository _repository = ChargeRepository();

  DateTime _date = DateTime.now();
  late Future<List<Charge>> _future;
  final ValueNotifier<LoadProgress> _progress =
      ValueNotifier<LoadProgress>(const LoadProgress());

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _load() {
    final profile = context.read<AppState>().activeProfile;
    if (profile == null) {
      _future = Future.value(<Charge>[]);
      return;
    }
    _progress.value = const LoadProgress();
    _future = _repository.fetchByDate(
      profile,
      Formatters.sqlDate(_date),
      onProgress: _onProgress,
    );
  }

  void _onProgress(int loaded, int total) {
    _progress.value = LoadProgress(loaded: loaded, total: total);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Charges')),
      body: Column(
        children: [
          DocumentDateBar(
            date: _date,
            onPick: (value) => setState(() {
              _date = value;
              _load();
            }),
          ),
          Expanded(
            child: AsyncBuilder<List<Charge>>(
              future: _future,
              onRetry: () => setState(_load),
              loadingMessage: 'Chargement des charges...',
              progress: _progress,
              builder: (context, charges) {
                if (charges.isEmpty) {
                  return const EmptyView(
                    message: 'Aucune charge pour cette date',
                    icon: Icons.receipt_outlined,
                  );
                }
                final total = charges.fold<num>(0, (sum, c) => sum + c.ttc);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${charges.length} charge(s)'),
                          Text('Total: ${Formatters.money(total)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: charges.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _ChargeTile(charge: charges[index]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChargeTile extends StatelessWidget {
  const _ChargeTile({required this.charge});

  final Charge charge;

  @override
  Widget build(BuildContext context) {
    final subtitle = <String>[
      if (charge.type != null && charge.type!.isNotEmpty) charge.type!,
      if (charge.subType != null && charge.subType!.isNotEmpty)
        charge.subType!,
    ].join(' • ');

    return Card(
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
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      size: 20, color: AppColors.warning),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        charge.label?.isNotEmpty == true
                            ? charge.label!
                            : charge.number,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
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
                      Formatters.money(charge.ttc),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      charge.time ?? '',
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
                StatusChip(label: charge.number, color: AppColors.primary),
                const SizedBox(width: 8),
                StatusChip(
                  label: 'HT ${Formatters.money(charge.ht)}',
                  color: AppColors.textSecondary,
                ),
                if (charge.paymentMode != null &&
                    charge.paymentMode!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  StatusChip(
                    label: charge.paymentMode!,
                    color: AppColors.success,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
