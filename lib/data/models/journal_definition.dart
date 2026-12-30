/// Description d'un journal (procedure stockee JO_*) : parametres d'appel et
/// colonnes a afficher sous forme de fiche de donnees.
///
/// Chaque journal correspond a une procedure Firebird qui prend une date en
/// premier parametre (par defaut la date du jour) et renvoie les operations
/// de cette date.
library;

/// Type d'affichage d'une colonne.
enum JournalCellType { text, money, quantity, integer, time, date }

/// Colonne d'une fiche de journal.
class JournalColumn {
  const JournalColumn(
    this.field,
    this.label, {
    this.type = JournalCellType.text,
    this.width,
  });

  /// Nom du champ renvoye par la procedure (en majuscules).
  final String field;

  /// Libelle affiche dans l'en-tete.
  final String label;

  final JournalCellType type;

  /// Largeur fixe de la colonne (auto sinon).
  final double? width;
}

/// Total affiche en pied de fiche (valeur identique sur toutes les lignes).
class JournalTotal {
  const JournalTotal(
    this.field,
    this.label, {
    this.type = JournalCellType.money,
  });

  final String field;
  final String label;
  final JournalCellType type;
}

/// Ligne de la synthese (procedure JO_JOURNAL).
class JournalSynthesisRow {
  const JournalSynthesisRow(
    this.label, {
    this.countField,
    this.amountField,
    this.pendingField,
  });

  final String label;
  final String? countField;
  final String? amountField;
  final String? pendingField;
}

/// Definition complete d'un journal.
class JournalDefinition {
  const JournalDefinition({
    required this.id,
    required this.title,
    required this.procedure,
    required this.description,
    required this.paramTypes,
    this.extraParams = const [],
    this.columns = const [],
    this.totals = const [],
    this.synthesis = const [],
  });

  final String id;
  final String title;
  final String procedure;
  final String description;

  /// Types SQL des parametres, le premier etant toujours la date (DATE).
  final List<String> paramTypes;

  /// Valeurs des parametres suivant la date (visibilite, utilisateur...).
  final List<Object?> extraParams;

  final List<JournalColumn> columns;
  final List<JournalTotal> totals;

  /// Si non vide, le journal est affiche comme un tableau de synthese.
  final List<JournalSynthesisRow> synthesis;
}

/// Niveau de visibilite (VIS_ADMIN) : valeur elevee pour voir toutes les
/// operations, sans filtrage par profil.
const int _visAdmin = 999;

/// Motif utilisateur (PUTILISATEUR) : tout afficher.
const String _anyUser = '%';

/// Les journaux disponibles, dans l'ordre des onglets.
const List<JournalDefinition> journalDefinitions = <JournalDefinition>[
  JournalDefinition(
    id: 'journal',
    title: 'Journal',
    procedure: 'JO_JOURNAL',
    description:
        'Synthese des documents de la journee (ventes, avoirs, travaux...) '
        'avec le nombre de documents, les totaux et les bons non clotures.',
    paramTypes: <String>['DATE'],
    synthesis: <JournalSynthesisRow>[
      JournalSynthesisRow('Ventes (bons clients)',
          countField: 'N1', amountField: 'T1', pendingField: 'AT1'),
      JournalSynthesisRow('Avoirs clients',
          countField: 'N2', amountField: 'T2', pendingField: 'AT2'),
      JournalSynthesisRow('Ventes comptoir',
          countField: 'N3', amountField: 'T3', pendingField: 'AT3'),
      JournalSynthesisRow('Avoirs comptoir',
          countField: 'N4', amountField: 'T4', pendingField: 'AT4'),
      JournalSynthesisRow('GMAO - Travaux',
          countField: 'N5', amountField: 'T5', pendingField: 'AT5'),
      JournalSynthesisRow('GMAO - Bons',
          countField: 'N6', amountField: 'T6', pendingField: 'AT6'),
      JournalSynthesisRow('GMAO - Livraisons',
          countField: 'N7', amountField: 'T7', pendingField: 'AT7'),
    ],
  ),
  JournalDefinition(
    id: 'fournisseurs',
    title: 'Fournisseurs',
    procedure: 'JO_FOURNIS',
    description:
        'Mouvements des comptes fournisseurs (achats et versements) '
        'enregistres a la date choisie.',
    paramTypes: <String>['DATE', 'INTEGER'],
    extraParams: <Object?>[_visAdmin],
    columns: <JournalColumn>[
      JournalColumn('FOURNIS', 'Fournisseur', width: 180),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('ACHATS', 'Achats', type: JournalCellType.money),
      JournalColumn('VERSEMENTS', 'Versements', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('PV_OBSERVATION', 'Observation', width: 260),
      JournalColumn('CODE_FRS', 'Code frs', width: 110),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total achats'),
      JournalTotal('S2', 'Total versements'),
      JournalTotal('AE', 'Total especes'),
    ],
  ),
  JournalDefinition(
    id: 'clients',
    title: 'Clients',
    procedure: 'JO_CLIENTS',
    description:
        'Mouvements des comptes clients (achats et versements) '
        'enregistres a la date choisie.',
    paramTypes: <String>['DATE'],
    columns: <JournalColumn>[
      JournalColumn('CLIENT', 'Client', width: 180),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('ACHATS', 'Achats', type: JournalCellType.money),
      JournalColumn('VERSEMENTS', 'Versements', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('PV_OBSERVATION', 'Observation', width: 260),
      JournalColumn('CODE_VENDEUR', 'Code vendeur', width: 110),
      JournalColumn('NOM_VENDEUR', 'Vendeur', width: 140),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total achats'),
      JournalTotal('S2', 'Total versements'),
      JournalTotal('EC', 'Total especes'),
    ],
  ),
  JournalDefinition(
    id: 'vente_compt',
    title: 'Vente comptoir',
    procedure: 'JO_VENTE_COMPT',
    description:
        'Ventes comptoir (sans client) et avoirs enregistres a la date '
        'choisie.',
    paramTypes: <String>['DATE'],
    columns: <JournalColumn>[
      JournalColumn('TYPE_VENTE', 'Type', width: 100),
      JournalColumn('NUM_BON', 'No bon', width: 100),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('NBR_P', 'Nb articles',
          type: JournalCellType.integer, width: 100),
      JournalColumn('TTC', 'Montant TTC', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('OBSERVATION', 'Observation', width: 260),
      JournalColumn('NOM_VENDEUR', 'Vendeur', width: 140),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total ventes'),
      JournalTotal('VC', 'Total comptoir'),
    ],
  ),
  JournalDefinition(
    id: 'caisses',
    title: 'Caisses',
    procedure: 'JO_CAISSES',
    description:
        'Mouvements de caisse (encaissements et decaissements) enregistres '
        'a la date choisie.',
    paramTypes: <String>['DATE', 'INTEGER'],
    extraParams: <Object?>[_visAdmin],
    columns: <JournalColumn>[
      JournalColumn('LIBCAISSE', 'Caisses', width: 140),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('ENTREE', 'Encaissement', type: JournalCellType.money),
      JournalColumn('SORTIE', 'Decaissement', type: JournalCellType.money),
      JournalColumn('SOURCE', 'Source', width: 160),
      JournalColumn('NUM_SOURCE', 'No de source', width: 120),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE1', 'Caisse', width: 140),
      JournalColumn('REMARQUE', 'Remarques', width: 220),
      JournalColumn('UTILISATEUR', 'Utilisateurs', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateurs', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total encaissement'),
      JournalTotal('S2', 'Total decaissement'),
      JournalTotal('CS', 'Solde caisse'),
    ],
  ),
  JournalDefinition(
    id: 'banque',
    title: 'Banque',
    procedure: 'JO_BANQUE',
    description:
        'Mouvements bancaires (credits et debits) enregistres a la date '
        'choisie.',
    paramTypes: <String>['DATE'],
    columns: <JournalColumn>[
      JournalColumn('LIBELLE', 'Banque', width: 140),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('CREDIT', 'Credit', type: JournalCellType.money),
      JournalColumn('DEBIT', 'Debit', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('SOURCE', 'Source', width: 150),
      JournalColumn('PV_OBSERVATION', 'Observation', width: 260),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total credit'),
      JournalTotal('S2', 'Total debit'),
      JournalTotal('BQ', 'Solde banque'),
    ],
  ),
  JournalDefinition(
    id: 'charges',
    title: 'Charges',
    procedure: 'JO_CHARGES',
    description:
        'Charges et depenses enregistrees a la date choisie.',
    paramTypes: <String>['DATE', 'INTEGER', 'VARCHAR(25)'],
    extraParams: <Object?>[_visAdmin, _anyUser],
    columns: <JournalColumn>[
      JournalColumn('NUM_CHARGE', 'No charge', width: 110),
      JournalColumn('DATE_CHARGE', 'Date', type: JournalCellType.date),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('LIBELLE', 'Libelle', width: 180),
      JournalColumn('TTC', 'Montant TTC', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('OBSERVATION', 'Observation', width: 260),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total charges'),
      JournalTotal('CH', 'Total especes'),
    ],
  ),
  JournalDefinition(
    id: 'cheques',
    title: 'Cheques',
    procedure: 'JO_CHEQUES',
    description:
        'Cheques et bons encaisses a la date choisie.',
    paramTypes: <String>['DATE'],
    columns: <JournalColumn>[
      JournalColumn('NUM_CHEQUE', 'No cheque', width: 110),
      JournalColumn('TYPE_CHEQUE1', 'Type', width: 170),
      JournalColumn('DATE_CHEQUE', 'Date cheque', type: JournalCellType.date),
      JournalColumn('DATE_ENC', 'Date encaissement',
          type: JournalCellType.date),
      JournalColumn('MONTANT_CHEQUE', 'Montant', type: JournalCellType.money),
      JournalColumn('CLIENT', 'Client', width: 180),
      JournalColumn('NUM_SOURCE', 'Source', width: 150),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total cheques'),
    ],
  ),
  JournalDefinition(
    id: 'personnel',
    title: 'Personnel',
    procedure: 'JO_PERSONNEL',
    description:
        'Mouvements des comptes du personnel (achats et versements) '
        'enregistres a la date choisie.',
    paramTypes: <String>['DATE', 'INTEGER'],
    extraParams: <Object?>[_visAdmin],
    columns: <JournalColumn>[
      JournalColumn('NOM', 'Personnel', width: 180),
      JournalColumn('MATRICULE', 'Matricule', width: 110),
      JournalColumn('HEURE', 'Heure', type: JournalCellType.time),
      JournalColumn('ACHATS', 'Achats', type: JournalCellType.money),
      JournalColumn('VERSEMENTS', 'Versements', type: JournalCellType.money),
      JournalColumn('MODE_RG', 'Mode paiement', width: 130),
      JournalColumn('LIBCAISSE', 'Caisse', width: 140),
      JournalColumn('PV_OBSERVATION', 'Observation', width: 260),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total achats'),
      JournalTotal('S2', 'Total versements'),
      JournalTotal('AE', 'Total especes'),
    ],
  ),
  JournalDefinition(
    id: 'pertes',
    title: 'Pertes',
    procedure: 'JO_PERTES',
    description:
        'Pertes et casses de stock enregistrees a la date choisie.',
    paramTypes: <String>['DATE'],
    columns: <JournalColumn>[
      JournalColumn('NUM_PERTE', 'No perte', width: 110),
      JournalColumn('TYPE_PERTE', 'Type', width: 120),
      JournalColumn('DATE_PERTE', 'Date', type: JournalCellType.date),
      JournalColumn('CODE_PRODUIT', 'Code produit', width: 130),
      JournalColumn('PRODUIT', 'Produit', width: 200),
      JournalColumn('QTE', 'Quantite', type: JournalCellType.quantity),
      JournalColumn('PA_TTC', 'PA TTC', type: JournalCellType.money),
      JournalColumn('MONTANT_TTC', 'Montant TTC', type: JournalCellType.money),
      JournalColumn('OBSERVATION', 'Observation', width: 240),
      JournalColumn('UTILISATEUR', 'Utilisateur', width: 120),
      JournalColumn('NOM_ORD', 'Ordinateur', width: 150),
    ],
    totals: <JournalTotal>[
      JournalTotal('S1', 'Total pertes'),
    ],
  ),
];
