import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/bon.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/document_widgets.dart';

/// Liste des bons de vente du jour selectionne.
class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  static const String route = '/sales';

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  static const SaleRepository _repository = SaleRepository();

  DateTime _date = DateTime.now();
  late Future<List<BonHeader>> _future;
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
      _future = Future.value(<BonHeader>[]);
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
      appBar: AppBar(title: const Text('Ventes')),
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
            child: AsyncBuilder<List<BonHeader>>(
              future: _future,
              onRetry: () => setState(_load),
              loadingMessage: 'Chargement des ventes...',
              progress: _progress,
              builder: (context, bons) {
                if (bons.isEmpty) {
                  return const EmptyView(
                    message: 'Aucune vente pour cette date',
                    icon: Icons.point_of_sale_outlined,
                  );
                }
                final total = bons.fold<num>(0, (sum, b) => sum + b.bonAmount);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${bons.length} bon(s)'),
                          Text('Total: ${Formatters.money(total)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: bons.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final bon = bons[index];
                          return BonHeaderTile(
                            bon: bon,
                            onTap: () {
                              final profile =
                                  context.read<AppState>().activeProfile;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BonDetailScreen(
                                    bon: bon,
                                    linesFuture: profile == null
                                        ? Future.value(<BonLine>[])
                                        : _repository.fetchLines(
                                            profile, bon.number),
                                  ),
                                ),
                              );
                            },
                          );
                        },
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
