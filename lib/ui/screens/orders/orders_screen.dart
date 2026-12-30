import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/bon.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/document_widgets.dart';

/// Liste des bons de commande (client / fournisseur) d'une date.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  static const String route = '/orders';

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const OrderRepository _repository = OrderRepository();

  DateTime _date = DateTime.now();
  bool _sales = true;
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
    final date = Formatters.sqlDate(_date);
    _future = _sales
        ? _repository.fetchSaleOrders(profile, date, onProgress: _onProgress)
        : _repository.fetchPurchaseOrders(profile, date,
            onProgress: _onProgress);
  }

  void _onProgress(int loaded, int total) {
    _progress.value = LoadProgress(loaded: loaded, total: total);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commandes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: true,
                  label: Text('Clients'),
                  icon: Icon(Icons.person_outline_rounded),
                ),
                ButtonSegment<bool>(
                  value: false,
                  label: Text('Fournisseurs'),
                  icon: Icon(Icons.local_shipping_outlined),
                ),
              ],
              selected: <bool>{_sales},
              onSelectionChanged: (selection) => setState(() {
                _sales = selection.first;
                _load();
              }),
            ),
          ),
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
              loadingMessage: 'Chargement des commandes...',
              progress: _progress,
              builder: (context, bons) {
                if (bons.isEmpty) {
                  return EmptyView(
                    message: _sales
                        ? 'Aucune commande client pour cette date'
                        : 'Aucune commande fournisseur pour cette date',
                    icon: Icons.assignment_outlined,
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
                          Text('${bons.length} commande(s)'),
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
                                        : (_sales
                                            ? _repository.fetchSaleOrderLines(
                                                profile, bon.number)
                                            : _repository
                                                .fetchPurchaseOrderLines(
                                                    profile, bon.number)),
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
