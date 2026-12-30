import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/client.dart';
import '../../../data/models/situation_entry.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';

/// Detail d'un client : informations, situation, operations.
class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.client});

  final Client client;

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  static const ClientRepository _repository = ClientRepository();
  List<SituationEntry> _situation = <SituationEntry>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSituation());
  }

  Future<void> _loadSituation() async {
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
      final result = await _repository.fetchSituation(profile, widget.client.code);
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

  Future<void> _openMap() async {
    final c = widget.client;
    if (!c.hasLocation) return;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${c.latitude},${c.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.client;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(c.name),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Infos'),
              Tab(text: 'Situation'),
              Tab(text: 'Operations'),
            ],
          ),
        ),
        body: Column(
          children: [
            _SummaryHeader(client: c),
            Expanded(
              child: TabBarView(
                children: [
                  _InfoTab(client: c, onOpenMap: _openMap),
                  _SituationTab(
                    loading: _loading,
                    error: _error,
                    entries: _situation,
                    onRetry: _loadSituation,
                  ),
                  _OperationsTab(entries: _situation, loading: _loading),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: _MiniStat(
              label: 'Solde',
              value: Formatters.money(client.balance),
              color: client.balance > 0 ? AppColors.error : AppColors.success,
            ),
          ),
          Expanded(
            child: _MiniStat(
              label: 'Achats',
              value: Formatters.money(client.totalPurchases),
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: _MiniStat(
              label: 'Versements',
              value: Formatters.money(client.totalPayments),
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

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
            color: color,
          ),
        ),
      ],
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({required this.client, required this.onOpenMap});

  final Client client;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final c = client;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Coordonnees',
          child: Column(
            children: [
              InfoRow(label: 'Code', value: c.code, icon: Icons.tag_rounded),
              InfoRow(
                  label: 'Telephone',
                  value: c.phone ?? '—',
                  icon: Icons.phone_rounded),
              InfoRow(
                  label: 'Wilaya', value: c.wilaya ?? '—', icon: Icons.map_rounded),
              InfoRow(
                  label: 'Commune',
                  value: c.commune ?? '—',
                  icon: Icons.location_city_rounded),
              InfoRow(
                  label: 'Adresse',
                  value: c.address ?? '—',
                  icon: Icons.home_rounded),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Identifiants fiscaux',
          child: Column(
            children: [
              InfoRow(label: 'RC', value: c.numRc ?? '—'),
              InfoRow(label: 'NIF', value: c.numIf ?? '—'),
              InfoRow(label: 'NIS', value: c.numIs ?? '—'),
              InfoRow(label: 'AI', value: c.numArt ?? '—'),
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
                  value: Formatters.money(c.totalPurchases)),
              InfoRow(
                  label: 'Total versements',
                  value: Formatters.money(c.totalPayments)),
              InfoRow(
                  label: 'Solde initial',
                  value: Formatters.money(c.initialBalance)),
              InfoRow(
                  label: 'Solde',
                  value: Formatters.money(c.balance),
                  valueColor:
                      c.balance > 0 ? AppColors.error : AppColors.success),
              InfoRow(
                  label: 'Credit autorise',
                  value: Formatters.money(c.creditLimit)),
              InfoRow(
                  label: 'Credit disponible',
                  value: Formatters.money(c.availableCredit)),
              InfoRow(label: 'Mode tarif', value: c.modeTarif ?? '—'),
            ],
          ),
        ),
        if (c.hasLocation) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onOpenMap,
            icon: const Icon(Icons.location_on_rounded),
            label: const Text('Voir sur la carte'),
          ),
        ],
      ],
    );
  }
}

class _SituationTab extends StatelessWidget {
  const _SituationTab({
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

class _OperationsTab extends StatelessWidget {
  const _OperationsTab({required this.entries, required this.loading});

  final List<SituationEntry> entries;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView();
    if (entries.isEmpty) {
      return const EmptyView(
        message: 'Aucune operation',
        icon: Icons.swap_horiz_rounded,
      );
    }
    final totalPurchases =
        entries.fold<num>(0, (sum, e) => sum + e.purchase);
    final totalPayments = entries.fold<num>(0, (sum, e) => sum + e.payments);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Resume des operations',
          child: Column(
            children: [
              InfoRow(
                  label: 'Total achats',
                  value: Formatters.money(totalPurchases)),
              InfoRow(
                  label: 'Total versements',
                  value: Formatters.money(totalPayments)),
              InfoRow(
                  label: 'Solde cumule',
                  value: entries.isEmpty
                      ? '—'
                      : Formatters.money(entries.last.cumulatedBalance),
                  valueColor: AppColors.error),
              InfoRow(
                  label: 'Nombre d\'operations',
                  value: entries.length.toString()),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ligne de situation reutilisable (client et fournisseur).
class SituationTile extends StatelessWidget {
  const SituationTile({super.key, required this.entry});

  final SituationEntry entry;

  @override
  Widget build(BuildContext context) {
    final purchase = entry.purchase;
    final payment = entry.payments;
    final hasPurchase = purchase != 0;
    final hasPayment = payment != 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.documentNumber.isEmpty
                        ? (entry.source ?? 'Operation')
                        : entry.documentNumber,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  entry.carnetDate ?? entry.time ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _Amount(
                    label: 'Achat',
                    value: purchase,
                    color: AppColors.textPrimary,
                    muted: !hasPurchase,
                  ),
                ),
                Expanded(
                  child: _Amount(
                    label: 'Versement',
                    value: payment,
                    color: AppColors.success,
                    muted: !hasPayment,
                  ),
                ),
                Expanded(
                  child: _Amount(
                    label: 'Solde',
                    value: entry.cumulatedBalance,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            if (entry.remarks != null || entry.observation != null) ...[
              const SizedBox(height: 8),
              Text(
                [entry.remarks, entry.observation]
                    .where((e) => e != null && e.isNotEmpty)
                    .join(' • '),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    required this.color,
    this.muted = false,
  });

  final String label;
  final num value;
  final Color color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
        ),
        const SizedBox(height: 2),
        Text(
          value == 0 ? '—' : Formatters.money(value),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: muted ? AppColors.textTertiary : color,
          ),
        ),
      ],
    );
  }
}
