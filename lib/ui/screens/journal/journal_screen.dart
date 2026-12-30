import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/error_messages.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/journal_definition.dart';
import '../../../data/models/server_profile.dart';
import '../../../data/repositories/journal_repository.dart';
import '../../../state/app_state.dart';
import '../../widgets/common.dart';

/// Rubrique Journal : consulte les operations d'une date donnee (par defaut
/// la date du jour) pour chaque journal (procedure JO_*).
///
/// Un onglet par journal presente une fiche de donnees explicative : titre,
/// description, tableau des operations et totaux. Le nombre d'operations de
/// la date est affiche dans le libelle de l'onglet (ex. `Clients (3)`).
///
/// Seuls les journaux ayant des operations pour la date sont affiches : un
/// onglet sans resultat est masque (la synthese `Journal` reste toujours
/// presente).
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  static const String route = '/journal';

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  static const JournalRepository _repository = JournalRepository();

  DateTime _date = DateTime.now();

  /// Journal actuellement affiche (identifiant de definition).
  String _selectedId = journalDefinitions.first.id;

  /// Etat de chargement de chaque journal (par identifiant).
  final Map<String, _JournalLoad> _loads = <String, _JournalLoad>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startLoads());
  }

  bool get _isToday {
    final now = DateTime.now();
    return _sameDay(now, _date);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// (Re)charge tous les journaux pour la date courante.
  void _startLoads() {
    if (!mounted) return;
    final profile = context.read<AppState>().activeProfile;
    final date = _date;
    setState(() {
      for (final definition in journalDefinitions) {
        _loads[definition.id] = const _JournalLoad.loading();
      }
    });
    if (profile == null) {
      setState(() {
        for (final definition in journalDefinitions) {
          _loads[definition.id] =
              const _JournalLoad.data(<Map<String, dynamic>>[]);
        }
      });
      return;
    }
    for (final definition in journalDefinitions) {
      _loadOne(definition, profile, date);
    }
  }

  /// Charge un journal ; ignore le resultat si la date a change entre-temps.
  Future<void> _loadOne(
    JournalDefinition definition,
    ServerProfile profile,
    DateTime date,
  ) async {
    try {
      final rows = await _repository.fetch(profile, definition, date);
      if (!mounted || !_sameDay(date, _date)) return;
      setState(() => _loads[definition.id] = _JournalLoad.data(rows));
    } catch (error) {
      if (!mounted || !_sameDay(date, _date)) return;
      setState(() => _loads[definition.id] = _JournalLoad.error(error));
    }
  }

  void _retry(JournalDefinition definition) {
    final profile = context.read<AppState>().activeProfile;
    if (profile == null) return;
    setState(() => _loads[definition.id] = const _JournalLoad.loading());
    _loadOne(definition, profile, _date);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Date du journal',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null && !_sameDay(picked, _date)) {
      setState(() => _date = picked);
      _startLoads();
    }
  }

  void _goToday() {
    if (_isToday) return;
    setState(() => _date = DateTime.now());
    _startLoads();
  }

  /// Libelle d'onglet, avec le nombre d'operations une fois charge.
  ///
  /// La synthese (`JO_JOURNAL`) renvoie toujours une ligne unique : aucun
  /// compteur n'est affiche pour cet onglet.
  String _tabLabel(JournalDefinition definition) {
    if (definition.synthesis.isNotEmpty) return definition.title;
    final count = _loads[definition.id]?.rows?.length;
    return count == null ? definition.title : '${definition.title} ($count)';
  }

  /// Journaux a afficher : la synthese est toujours presente, ainsi que les
  /// journaux en cours de chargement, en erreur ou contenant des operations.
  /// Un journal charge sans operation est masque.
  List<JournalDefinition> get _visibleDefinitions => journalDefinitions
      .where((definition) =>
          definition.synthesis.isNotEmpty ||
          (_loads[definition.id]?.hasContent ?? true))
      .toList();

  @override
  Widget build(BuildContext context) {
    final visible = _visibleDefinitions;
    final selected = visible.firstWhere(
      (definition) => definition.id == _selectedId,
      orElse: () => visible.first,
    );
    final key = '${_date.year}-${_date.month}-${_date.day}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        bottom: _JournalTabs(
          definitions: visible,
          selectedId: selected.id,
          labelFor: _tabLabel,
          onSelected: (definition) {
            if (definition.id == _selectedId) return;
            setState(() => _selectedId = definition.id);
          },
        ),
      ),
      body: Column(
        children: [
          _DateBar(
            date: _date,
            isToday: _isToday,
            onPick: _pickDate,
            onToday: _goToday,
          ),
          Expanded(
            child: _JournalView(
              key: ValueKey<String>('${selected.id}-$key'),
              definition: selected,
              load: _loads[selected.id],
              onRetry: () => _retry(selected),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barre d'onglets dynamique : seuls les journaux a afficher sont presents.
class _JournalTabs extends StatelessWidget implements PreferredSizeWidget {
  const _JournalTabs({
    required this.definitions,
    required this.selectedId,
    required this.labelFor,
    required this.onSelected,
  });

  final List<JournalDefinition> definitions;
  final String selectedId;
  final String Function(JournalDefinition definition) labelFor;
  final ValueChanged<JournalDefinition> onSelected;

  static const double _height = 48;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: definitions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final definition = definitions[index];
          final selected = definition.id == selectedId;
          return Center(
            child: ChoiceChip(
              label: Text(labelFor(definition)),
              selected: selected,
              onSelected: (_) => onSelected(definition),
              selectedColor: AppColors.infoLight,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color:
                    selected ? AppColors.primaryDark : AppColors.textSecondary,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Etat de chargement d'un journal.
class _JournalLoad {
  const _JournalLoad.loading()
      : rows = null,
        error = null,
        loading = true;

  const _JournalLoad.data(this.rows)
      : error = null,
        loading = false;

  const _JournalLoad.error(this.error)
      : rows = null,
        loading = false;

  final List<Map<String, dynamic>>? rows;
  final Object? error;
  final bool loading;

  /// Vrai si le journal doit rester visible : en cours de chargement, en
  /// erreur (nouvelle tentative possible) ou contenant des operations.
  bool get hasContent => loading || error != null || (rows?.isNotEmpty ?? false);
}

/// Barre de selection de la date (par defaut la date du jour).
class _DateBar extends StatelessWidget {
  const _DateBar({
    required this.date,
    required this.isToday,
    required this.onPick,
    required this.onToday,
  });

  final DateTime date;
  final bool isToday;
  final VoidCallback onPick;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.infoLight,
      child: InkWell(
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.calendar_month_rounded,
                  color: AppColors.primaryDark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Operations du',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      _formatLongDate(date),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isToday)
                TextButton(
                  onPressed: onToday,
                  child: const Text('Aujourd\'hui'),
                ),
              const Icon(Icons.edit_calendar_rounded,
                  size: 20, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

const List<String> _weekDays = <String>[
  'lundi',
  'mardi',
  'mercredi',
  'jeudi',
  'vendredi',
  'samedi',
  'dimanche',
];

const List<String> _months = <String>[
  'janvier',
  'fevrier',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'aout',
  'septembre',
  'octobre',
  'novembre',
  'decembre',
];

/// Formate une date en toutes lettres (ex. `lundi 30 decembre 2026`).
String _formatLongDate(DateTime date) {
  final weekday = _weekDays[date.weekday - 1];
  final month = _months[date.month - 1];
  return '$weekday ${date.day} $month ${date.year}';
}

/// Onglet d'un journal : affiche la fiche selon l'etat de chargement.
class _JournalView extends StatelessWidget {
  const _JournalView({
    super.key,
    required this.definition,
    required this.load,
    required this.onRetry,
  });

  final JournalDefinition definition;
  final _JournalLoad? load;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final state = load ?? const _JournalLoad.loading();
    if (state.loading) {
      return LoadingView(
        message: 'Chargement du journal ${definition.title}...',
      );
    }
    if (state.error != null) {
      return ErrorView(
        message: ErrorMessages.describe(state.error),
        onRetry: onRetry,
      );
    }
    return _JournalFiche(
      definition: definition,
      rows: state.rows ?? const <Map<String, dynamic>>[],
    );
  }
}

/// Fiche de donnees d'un journal : description + tableau + totaux.
class _JournalFiche extends StatelessWidget {
  const _JournalFiche({required this.definition, required this.rows});

  final JournalDefinition definition;
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        _DescriptionBox(
          title: definition.title,
          description: definition.description,
          count: rows.length,
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: EmptyView(
              message: 'Aucune operation pour cette date',
              icon: Icons.event_busy_rounded,
            ),
          )
        else if (definition.synthesis.isNotEmpty)
          _SynthesisTable(definition: definition, rows: rows)
        else ...[
          _OperationsTable(definition: definition, rows: rows),
          if (definition.totals.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _TotalsBar(definition: definition, rows: rows),
          ],
        ],
      ],
    );
  }
}

/// En-tete explicatif de la fiche.
class _DescriptionBox extends StatelessWidget {
  const _DescriptionBox({
    required this.title,
    required this.description,
    required this.count,
  });

  final String title;
  final String description;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.infoLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.menu_book_rounded,
                size: 22, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                StatusChip(
                  label: '$count operation(s)',
                  color: AppColors.primaryDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tableau des operations d'un journal (defilement horizontal).
class _OperationsTable extends StatelessWidget {
  const _OperationsTable({required this.definition, required this.rows});

  final JournalDefinition definition;
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStatePropertyAll<Color>(
          AppColors.primaryDark.withValues(alpha: 0.06),
        ),
        headingTextStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
        dataTextStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        columnSpacing: 16,
        horizontalMargin: 12,
        dataRowMinHeight: 40,
        dataRowMaxHeight: 64,
        columns: <DataColumn>[
          for (final column in definition.columns)
            DataColumn(
              label: SizedBox(
                width: _widthFor(column),
                child: Text(column.label),
              ),
            ),
        ],
        rows: <DataRow>[
          for (final row in rows)
            DataRow(
              cells: <DataCell>[
                for (final column in definition.columns)
                  DataCell(
                    SizedBox(
                      width: _widthFor(column),
                      child: Text(
                        _format(row[column.field], column.type),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Tableau de synthese (procedure JO_JOURNAL).
class _SynthesisTable extends StatelessWidget {
  const _SynthesisTable({required this.definition, required this.rows});

  final JournalDefinition definition;
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    final row = rows.first;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStatePropertyAll<Color>(
          AppColors.primaryDark.withValues(alpha: 0.06),
        ),
        headingTextStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
        dataTextStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        columnSpacing: 16,
        horizontalMargin: 12,
        columns: const <DataColumn>[
          DataColumn(label: SizedBox(width: 190, child: Text('Document'))),
          DataColumn(
            numeric: true,
            label: SizedBox(width: 90, child: Text('Nombre')),
          ),
          DataColumn(
            numeric: true,
            label: SizedBox(width: 150, child: Text('Montant TTC')),
          ),
          DataColumn(
            numeric: true,
            label: SizedBox(width: 110, child: Text('Non clotures')),
          ),
        ],
        rows: <DataRow>[
          for (final item in definition.synthesis)
            DataRow(
              cells: <DataCell>[
                DataCell(SizedBox(width: 190, child: Text(item.label))),
                DataCell(SizedBox(
                  width: 90,
                  child: Text(
                    Formatters.number(_asNum(row[item.countField])),
                    textAlign: TextAlign.right,
                  ),
                )),
                DataCell(SizedBox(
                  width: 150,
                  child: Text(
                    Formatters.money(_asNum(row[item.amountField])),
                    textAlign: TextAlign.right,
                  ),
                )),
                DataCell(SizedBox(
                  width: 110,
                  child: Text(
                    Formatters.number(_asNum(row[item.pendingField])),
                    textAlign: TextAlign.right,
                  ),
                )),
              ],
            ),
        ],
      ),
    );
  }
}

/// Pied de fiche : totaux de la journee.
class _TotalsBar extends StatelessWidget {
  const _TotalsBar({required this.definition, required this.rows});

  final JournalDefinition definition;
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    final row = rows.first;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final total in definition.totals)
          _TotalCard(
            label: total.label,
            value: _format(row[total.field], total.type),
          ),
      ],
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Largeur d'une colonne (auto selon le type si non precisee).
double _widthFor(JournalColumn column) {
  if (column.width != null) return column.width!;
  switch (column.type) {
    case JournalCellType.money:
      return 130;
    case JournalCellType.quantity:
      return 100;
    case JournalCellType.integer:
      return 90;
    case JournalCellType.time:
      return 90;
    case JournalCellType.date:
      return 110;
    case JournalCellType.text:
      return 160;
  }
}

num? _asNum(dynamic value) => value is num ? value : null;

/// Formate une valeur selon le type de la colonne.
String _format(dynamic value, JournalCellType type) {
  switch (type) {
    case JournalCellType.money:
      return Formatters.money(_asNum(value));
    case JournalCellType.quantity:
      return Formatters.quantity(_asNum(value));
    case JournalCellType.integer:
      return Formatters.number(_asNum(value));
    case JournalCellType.time:
      if (value is Duration) return Formatters.time(value);
      return value?.toString() ?? '';
    case JournalCellType.date:
      if (value is DateTime) return Formatters.date(value);
      return value?.toString() ?? '';
    case JournalCellType.text:
      return value?.toString() ?? '';
  }
}
