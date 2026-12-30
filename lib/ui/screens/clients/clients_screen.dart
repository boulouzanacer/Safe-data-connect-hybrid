import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/client.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import 'client_detail_screen.dart';

/// Liste des clients avec recherche.
class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  static const String route = '/clients';

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  static const ClientRepository _repository = ClientRepository();

  late Future<List<Client>> _future;
  final ValueNotifier<LoadProgress> _progress =
      ValueNotifier<LoadProgress>(const LoadProgress());
  String _query = '';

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
      _future = Future.value(<Client>[]);
      return;
    }
    _progress.value = const LoadProgress();
    _future = _repository.fetchAll(profile, onProgress: _onProgress);
  }

  void _onProgress(int loaded, int total) {
    _progress.value = LoadProgress(loaded: loaded, total: total);
  }

  List<Client> _filter(List<Client> clients) {
    if (_query.isEmpty) return clients;
    final q = _query.toLowerCase();
    return clients.where((c) {
      return c.code.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q) ||
          (c.phone ?? '').contains(q) ||
          (c.wilaya ?? '').toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clients')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Rechercher un client...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: AsyncBuilder<List<Client>>(
              future: _future,
              onRetry: () => setState(_load),
              loadingMessage: 'Chargement des clients...',
              progress: _progress,
              builder: (context, clients) {
                final filtered = _filter(clients);
                if (filtered.isEmpty) {
                  return const EmptyView(
                    message: 'Aucun client trouve',
                    icon: Icons.people_outline_rounded,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) =>
                      _ClientTile(client: filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClientDetailScreen(client: client),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.infoLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.storefront_rounded,
                    color: AppColors.primaryDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${client.code} • ${client.wilaya ?? '—'}',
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
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MoneyText(value: client.balance),
                  if (client.hasLocation)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.location_on_rounded,
                          size: 16, color: AppColors.primary),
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
