import 'row_reader.dart';

/// Famille de produits (table FAMILLES).
class ProductFamily {
  const ProductFamily({required this.id, required this.name});

  final int id;
  final String name;

  factory ProductFamily.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return ProductFamily(id: r.integer('RECORDID'), name: r.text('FAMILLE'));
  }
}

/// Produit (table PRODUIT).
class Product {
  const Product({
    required this.barcode,
    required this.reference,
    required this.name,
    this.detail,
    this.family,
    this.purchasePrice = 0,
    this.pampPrice = 0,
    this.tva = 0,
    this.promo = 0,
    this.stock = 0,
    this.packaging = 0,
    this.retailPrice1 = 0,
    this.retailPrice2 = 0,
    this.retailPrice3 = 0,
    this.retailPrice4 = 0,
    this.retailPrice5 = 0,
    this.retailPrice6 = 0,
    this.discount1 = 0,
    this.discount2 = 0,
    this.photo,
    this.manageBatch = false,
    this.rawMaterial = false,
  });

  final String barcode;
  final String reference;
  final String name;
  final String? detail;
  final String? family;
  final num purchasePrice;
  final num pampPrice;
  final num tva;
  final num promo;
  final num stock;
  final int packaging;
  final num retailPrice1;
  final num retailPrice2;
  final num retailPrice3;
  final num retailPrice4;
  final num retailPrice5;
  final num retailPrice6;
  final num discount1;
  final num discount2;
  final String? photo;
  final bool manageBatch;
  final bool rawMaterial;

  bool get isLowStock => stock <= 0;

  factory Product.fromRow(Map<String, dynamic> row) {
    final r = RowReader(row);
    return Product(
      barcode: r.text('CODE_BARRE'),
      reference: r.text('REF_PRODUIT'),
      name: r.text('PRODUIT'),
      detail: r.string('DETAILLE'),
      family: r.string('FAMILLE'),
      purchasePrice: r.number('PA_HT'),
      pampPrice: r.number('PAMP_HT'),
      tva: r.number('TVA'),
      promo: r.number('PROMO'),
      stock: r.number('STOCK'),
      packaging: r.integer('COLISSAGE'),
      retailPrice1: r.number('PV1_HT'),
      retailPrice2: r.number('PV2_HT'),
      retailPrice3: r.number('PV3_HT'),
      retailPrice4: r.number('PV4_HT'),
      retailPrice5: r.number('PV5_HT'),
      retailPrice6: r.number('PV6_HT'),
      discount1: r.number('D1'),
      discount2: r.number('D2'),
      photo: r.string('PHOTO'),
      manageBatch: r.integer('GER_LOT') != 0,
      rawMaterial: r.integer('MAT_PREM') != 0,
    );
  }
}
