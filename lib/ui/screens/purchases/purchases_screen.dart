import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/bon.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/document_widgets.dart';

/// Liste des bons d'achat du jour selectionne.
class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  static const String route = '/purchases';

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  static const PurchaseRepository _repository = PurchaseRepository();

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
      appBar: AppBar(title: const Text('Achats')),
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
              loadingMessage: 'Chargement des achats...',
              progress: _progress,
              builder: (context, bons) {
                if (bons.isEmpty) {
                  return const EmptyView(
                    message: 'Aucun achat pour cette date',
                    icon: Icons.shopping_cart_outlined,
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
