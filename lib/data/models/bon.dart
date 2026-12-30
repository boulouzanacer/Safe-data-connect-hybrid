import 'row_reader.dart';

/// Nature d'un document (utilise pour l'affichage et la mise en page).
enum BonKind { sale, purchase, saleOrder, purchaseOrder }

/// En-tete d'un document de vente / achat / commande.
///
/// Couvre les tables `BON1`, `BON_A1`, `BCC1`, `BC1`. Les colonnes sont lues
/// de facon tolerante car le tiers peut etre un client (`CLIENT`) ou un
/// fournisseur (`FOURNIS`).
class BonHeader {
  const BonHeader({
    required this.recordId,
    required this.number,
    required this.kind,
    this.date,
    this.time,
    this.partyCode = '',
    this.partyName = '',
    this.nbProducts = 0,
    this.ht = 0,
    this.tva = 0,
    this.timbre = 0,
    this.discount = 0,
    this.paid = 0,
    this.oldBalance = 0,
    this.paymentMode,
    this.totalTtc = 0,
    this.purchaseAmount = 0,
    this.priceMode,
    this.totalQty = 0,
    this.bonAmount = 0,
    this.profit = 0,
    this.remaining = 0,
    this.address,
    this.wilaya,
    this.commune,
    this.phone,
    this.numRc,
    this.numIf,
    this.numArt,
    this.numIs,
    this.stockCode,
    this.sellerCode,
    this.user,
    this.blocking,
    this.latitude,
    this.longitude,
    this.partyBalance = 0,
    this.creditLimit = 0,
  });

  final int recordId;
  final String number;
  final BonKind kind;
  final String? date;
  final String? time;
  final String partyCode;
  final String partyName;
  final int nbProducts;
  final num ht;
  final num tva;
  final num timbre;
  final num discount;
  final num paid;
  final num oldBalance;
  final String? paymentMode;
  final num totalTtc;
  final num purchaseAmount;
  final String? priceMode;
  final num totalQty;
  final num bonAmount;
  final num profit;
  final num remaining;
  final String? address;
  final String? wilaya;
  final String? commune;
  final String? phone;
  final String? numRc;
  final String? numIf;
  final String? numArt;
  final String? numIs;
  final String? stockCode;
  final String? sellerCode;
  final String? user;
  final String? blocking;
  final double? latitude;
  final double? longitude;
  final num partyBalance;
  final num creditLimit;

  bool get hasLocation => latitude != null && longitude != null;

  factory BonHeader.fromRow(Map<String, dynamic> row, BonKind kind) {
    final r = RowReader(row);
    final code = r.text('CODE_CLIENT').isEmpty
        ? r.text('CODE_FRS')
        : r.text('CODE_CLIENT');
    final name = r.text('CLIENT').isEmpty
        ? r.text('FOURNIS')
        : r.text('CLIENT');
    return BonHeader(
      recordId: r.integer('RECORDID'),
      number: r.text('NUM_BON'),
      kind: kind,
      date: r.string('DATE_BON'),
      time: r.string('HEURE'),
      partyCode: code,
      partyName: name.isEmpty ? 'VENTE-COMPTOIR' : name,
      nbProducts: r.integer('NBR_P'),
      ht: r.number('HT'),
      tva: r.number('TVA'),
      timbre: r.number('TIMBRE'),
      discount: r.number('REMISE'),
      paid: r.number('VERSER'),
      oldBalance: r.number('ANCIEN_SOLDE'),
      paymentMode: r.string('MODE_RG'),
      totalTtc: r.number('TOT_TTC'),
      purchaseAmount: r.number('MONTANT_ACHAT'),
      priceMode: r.string('MODE_TARIF'),
      totalQty: r.number('TOT_QTE'),
      bonAmount: r.number('MONTANT_BON'),
      profit: r.number('BENIFICE_BON'),
      remaining: r.number('RESTE'),
      address: r.string('ADRESSE'),
      wilaya: r.string('WILAYA'),
      commune: r.string('COMMUNE'),
      phone: r.string('TEL'),
      numRc: r.string('NUM_RC'),
      numIf: r.string('NUM_IF'),
      numArt: r.string('NUM_ART'),
      numIs: r.string('NUM_IS'),
      stockCode: r.string('CODE_DEPOT'),
      sellerCode: r.string('CODE_VENDEUR'),
      user: r.string('UTILISATEUR'),
      blocking: r.string('BLOCAGE'),
      latitude: r.has('LATITUDE') ? r.decimal('LATITUDE') : null,
      longitude: r.has('LONGITUDE') ? r.decimal('LONGITUDE') : null,
      partyBalance: r.number('SOLDE_CLIENT'),
      creditLimit: r.number('CREDIT_LIMIT'),
    );
  }
}

/// Ligne d'un document (table `BON2`, `BON_A2`, `BCC2`, `BC2`).
class BonLine {
  const BonLine({
    required this.recordId,
    required this.number,
    required this.barcode,
    required this.product,
    this.packages = 0,
    this.packaging = 0,
    this.quantity = 0,
    this.freeQuantity = 0,
    this.unitPrice = 0,
    this.tva = 0,
    this.purchasePrice = 0,
    this.stockCode,
  });

  final int recordId;
  final String number;
  final String barcode;
  final String product;
  final int packages;
  final int packaging;
  final num quantity;
  final num freeQuantity;
  final num unitPrice;
  final num tva;
  final num purchasePrice;
  final String? stockCode;

  /// Total HT de la ligne (quantite * prix unitaire).
  num get lineTotal => quantity * unitPrice;

  factory BonLine.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return BonLine(
      recordId: r.integer('RECORDID'),
      number: r.text('NUM_BON'),
      barcode: r.text('CODE_BARRE'),
      product: r.text('PRODUIT'),
      packages: r.integer('NBRE_COLIS'),
      packaging: r.integer('COLISSAGE'),
      quantity: r.number('QTE'),
      freeQuantity: r.number('QTE_GRAT'),
      unitPrice: r.number('PV_HT'),
      tva: r.number('TVA'),
      purchasePrice: r.number('PA_HT'),
      stockCode: r.string('CODE_DEPOT'),
    );
  }
}
