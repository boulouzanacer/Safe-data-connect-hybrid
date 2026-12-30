import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/repositories.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';
import 'product_detail_screen.dart';

/// Liste des produits : familles, recherche et scanner code-barres.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  static const String route = '/products';

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const ProductRepository _repository = ProductRepository();

  late Future<_ProductsData> _future;
  final ValueNotifier<LoadProgress> _progress =
      ValueNotifier<LoadProgress>(const LoadProgress());
  String _query = '';
  String? _family;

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
      _future = Future.value(const _ProductsData([], [], []));
      return;
    }
    _progress.value = const LoadProgress();
    _future = Future.wait([
      _repository.fetchAll(profile, onProgress: _onProgress),
      _repository.fetchFamilies(profile),
      _repository.fetchBarcodes(profile),
    ]).then((values) => _ProductsData(
          values[0] as List<Product>,
          values[1] as List<ProductFamily>,
          values[2] as List<ProductBarcode>,
        ));
  }

  void _onProgress(int loaded, int total) {
    _progress.value = LoadProgress(loaded: loaded, total: total);
  }

  List<Product> _filter(_ProductsData data) {
    var products = data.products;
    if (_family != null) {
      products = products.where((p) => p.family == _family).toList();
    }
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      products = products.where((p) {
        return p.name.toLowerCase().contains(q) ||
            p.reference.toLowerCase().contains(q) ||
            p.barcode.toLowerCase().contains(q) ||
            (p.detail ?? '').toLowerCase().contains(q);
      }).toList();
    }
    return products;
  }

  /// Recherche par code-barres (y compris synonymes) puis met a jour la liste.
  void _onScanned(_ProductsData data, String code) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;
    final synonyms = data.barcodes
        .where((b) => b.synonym == trimmed)
        .map((b) => b.barcode)
        .toList();
    final match = data.products.firstWhere(
      (p) => p.barcode == trimmed || synonyms.contains(p.barcode),
      orElse: () => data.products.firstWhere(
        (p) => p.barcode == trimmed || p.reference == trimmed,
        orElse: () => const Product(
            barcode: '', reference: '', name: 'Introuvable'),
      ),
    );
    if (match.barcode.isEmpty && match.name == 'Introuvable') {
      setState(() => _query = trimmed);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aucun produit pour $trimmed')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: match)),
    );
  }

  Future<void> _scan(_ProductsData data) async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _ScannerScreen()),
    );
    if (code != null && mounted) _onScanned(data, code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produits')),
      body: AsyncBuilder<_ProductsData>(
        future: _future,
        onRetry: () => setState(_load),
        loadingMessage: 'Chargement des produits...',
        progress: _progress,
        builder: (context, data) {
          final filtered = _filter(data);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un produit...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _family,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Famille'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Toutes'),
                          ),
                          ...data.families.map(
                            (f) => DropdownMenuItem<String?>(
                              value: f.name,
                              child: Text(f.name),
                            ),
                          ),
                        ],
                        onChanged: (value) => setState(() => _family = value),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      tooltip: 'Scanner',
                      onPressed: () => _scan(data),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      '${filtered.length} produit(s)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyView(
                        message: 'Aucun produit trouve',
                        icon: Icons.inventory_2_outlined,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) =>
                            _ProductTile(product: filtered[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductsData {
  const _ProductsData(this.products, this.families, this.barcodes);

  final List<Product> products;
  final List<ProductFamily> families;
  final List<ProductBarcode> barcodes;
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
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
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.inventory_2_rounded,
                    color: AppColors.success),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.reference} • ${product.family ?? '—'}',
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
                  Text(
                    Formatters.money(product.retailPrice1),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusChip(
                    label: 'Stock ${Formatters.quantity(product.stock)}',
                    color: product.isLowStock
                        ? AppColors.error
                        : AppColors.success,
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

/// Scanner code-barres plein ecran (mobile_scanner).
class _ScannerScreen extends StatefulWidget {
  const _ScannerScreen();

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _handled = true;
        Navigator.of(context).pop(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner un code-barres')),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
      ),
    );
  }
}
