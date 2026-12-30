/// Parametres documents lus depuis la base (`PARAMS2` / `PARAMS`).
class DocumentParams {
  const DocumentParams({
    this.price2Active = 0,
    this.price3Active = 0,
    this.price4Active = 0,
    this.price5Active = 0,
    this.price6Active = 0,
    this.pv1Title,
    this.pv2Title,
    this.pv3Title,
    this.pv4Title,
    this.pv5Title,
    this.pv6Title,
  });

  final int price2Active;
  final int price3Active;
  final int price4Active;
  final int price5Active;
  final int price6Active;
  final String? pv1Title;
  final String? pv2Title;
  final String? pv3Title;
  final String? pv4Title;
  final String? pv5Title;
  final String? pv6Title;

  bool get hasPrice2 => price2Active == 1;
  bool get hasPrice3 => price3Active == 1;
  bool get hasPrice4 => price4Active == 1;
  bool get hasPrice5 => price5Active == 1;
  bool get hasPrice6 => price6Active == 1;

  DocumentParams copyWith({
    int? price2Active,
    int? price3Active,
    int? price4Active,
    int? price5Active,
    int? price6Active,
    String? pv1Title,
    String? pv2Title,
    String? pv3Title,
    String? pv4Title,
    String? pv5Title,
    String? pv6Title,
  }) =>
      DocumentParams(
        price2Active: price2Active ?? this.price2Active,
        price3Active: price3Active ?? this.price3Active,
        price4Active: price4Active ?? this.price4Active,
        price5Active: price5Active ?? this.price5Active,
        price6Active: price6Active ?? this.price6Active,
        pv1Title: pv1Title ?? this.pv1Title,
        pv2Title: pv2Title ?? this.pv2Title,
        pv3Title: pv3Title ?? this.pv3Title,
        pv4Title: pv4Title ?? this.pv4Title,
        pv5Title: pv5Title ?? this.pv5Title,
        pv6Title: pv6Title ?? this.pv6Title,
      );

  /// Construit les parametres a partir des lignes `PARAMS2`
  /// (colonnes `PARAMETRES`, `VALEURE`).
  factory DocumentParams.fromParamRows(List<Map<String, dynamic>> rows) {
    var params = const DocumentParams();
    for (final row in rows) {
      final key = (row['PARAMETRES'] ?? '').toString().trim().toUpperCase();
      final value = (row['VALEURE'] ?? '').toString().trim();
      final flag = int.tryParse(value) ?? 0;
      switch (key) {
        case 'PRIX_2':
          params = params.copyWith(price2Active: flag);
        case 'PRIX_3':
          params = params.copyWith(price3Active: flag);
        case 'PRIX_4':
          params = params.copyWith(price4Active: flag);
        case 'PRIX_5':
          params = params.copyWith(price5Active: flag);
        case 'PRIX_6':
          params = params.copyWith(price6Active: flag);
        case 'PV1_TITRE':
          params = params.copyWith(pv1Title: value);
        case 'PV2_TITRE':
          params = params.copyWith(pv2Title: value);
        case 'PV3_TITRE':
          params = params.copyWith(pv3Title: value);
        case 'PV4_TITRE':
          params = params.copyWith(pv4Title: value);
        case 'PV5_TITRE':
          params = params.copyWith(pv5Title: value);
        case 'PV6_TITRE':
          params = params.copyWith(pv6Title: value);
      }
    }
    return params;
  }
}
