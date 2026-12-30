import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/situation_entry.dart';
import '../../../data/models/supplier.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import '../clients/client_detail_screen.dart' show SituationTile;

/// Detail d'un fournisseur : informations + situation (CSFOURNIS).
class SupplierDetailScreen extends StatefulWidget {
  const SupplierDetailScreen({super.key, required this.supplier});

  final Supplier supplier;

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  static const SupplierRepository _repository = SupplierRepository();
  List<SituationEntry> _situation = <SituationEntry>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final profile = context.read<AppState>().activeProfile;
    if (profile == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _repository.fetchSituation(profile, widget.supplier.code);
      if (!mounted) return;
      setState(() {
        _situation = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = ErrorMessages.describe(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.supplier;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.name),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Infos'),
              Tab(text: 'Situation'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'Solde',
                      value: Formatters.money(s.balance),
                      color:
                          s.balance > 0 ? AppColors.error : AppColors.success,
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Achats',
                      value: Formatters.money(s.totalPurchases),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Versements',
                      value: Formatters.money(s.totalPayments),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      SectionCard(
                        title: 'Coordonnees',
                        child: Column(
                          children: [
                            InfoRow(label: 'Code', value: s.code),
                            InfoRow(label: 'Telephone', value: s.phone ?? '—'),
                            InfoRow(label: 'Adresse', value: s.address ?? '—'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: 'Identifiants fiscaux',
                        child: Column(
                          children: [
                            InfoRow(label: 'RC', value: s.numRc ?? '—'),
                            InfoRow(label: 'NIF', value: s.numIf ?? '—'),
                            InfoRow(label: 'NIS', value: s.numIs ?? '—'),
                            InfoRow(label: 'AI', value: s.numArt ?? '—'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: 'Compte',
                        child: Column(
                          children: [
                            InfoRow(
                                label: 'Total achats',
                                value: Formatters.money(s.totalPurchases)),
                            InfoRow(
                                label: 'Total versements',
                                value: Formatters.money(s.totalPayments)),
                            InfoRow(
                                label: 'Solde',
                                value: Formatters.money(s.balance),
                                valueColor: s.balance > 0
                                    ? AppColors.error
                                    : AppColors.success),
                          ],
                        ),
                      ),
                    ],
                  ),
                  _SituationList(
                    loading: _loading,
                    error: _error,
                    entries: _situation,
                    onRetry: _load,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SituationList extends StatelessWidget {
  const _SituationList({
    required this.loading,
    required this.error,
    required this.entries,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final List<SituationEntry> entries;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView(message: 'Chargement...');
    if (error != null) return ErrorView(message: error!, onRetry: onRetry);
    if (entries.isEmpty) {
      return const EmptyView(
        message: 'Aucun mouvement',
        icon: Icons.receipt_long_outlined,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => SituationTile(entry: entries[index]),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
