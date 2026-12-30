/// Personnalisation (branding) d'un revendeur.
///
/// Reprend a l'identique l'application historique : selon le code revendeur
/// saisi au premier lancement, un logo et des coordonnees specifiques sont
/// affiches sur l'ecran de demarrage.
class ResellerBranding {
  const ResellerBranding({
    this.logoAsset,
    this.lines = const <String>[],
  });

  /// Chemin de l'asset du logo revendeur, ou `null` si indisponible.
  final String? logoAsset;

  /// Lignes d'information (coordonnees) affichees sous le logo.
  final List<String> lines;

  /// Branding utilise lorsque le revendeur est inconnu (SAFE SOFT).
  static const ResellerBranding fallback = ResellerBranding(
    logoAsset: 'assets/resellers/logo_safe_soft_500_100.png',
    lines: <String>[
      'SARL SAFE SOFT \n Capital social : 15.000.000,00 DA',
      'Centre commercial et affaire Mohamadia Mall \n2eme étage N°1058 Alger',
      '023 80 44 44 / 023 80 45 45',
      'www.safesoft-dz.com',
    ],
  );

  /// Renvoie le branding associe au nom de revendeur [reseller].
  static ResellerBranding of(String? reseller) =>
      _byName[reseller] ?? fallback;

  static const Map<String, ResellerBranding> _byName =
      <String, ResellerBranding>{
    'SAFE SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_safe_soft_500_100.png',
      lines: <String>[
        'SARL SAFE SOFT \n Capital social : 15.000.000,00 DA',
        'Centre commercial et affaire Mohamadia Mall \n2eme étage N°1058 Alger',
        '023 80 44 44 / 023 80 45 45',
        'www.safesoft-dz.com',
      ],
    ),
    'COMPOS SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_compos_500_100.jpg',
      lines: <String>[
        'COMPOS SOLUTIONS & INTEGRATIONS',
        '05 Rue Mohamed Belkahla, Vieux kouba ,Alger',
        'Tél/Fax : 021 28 82 83 /  Mobile : +(213)  550 20 02 72',
        'Email / Site web : contact@compos-dz.com / www.compos-dz.com',
      ],
    ),
    'TIEMPO SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_tiempo_soft_500_100.png',
      lines: <String>[
        'TIEMPO SOFT',
        '96 Avenue des Frères Abdeslami \n Kouba 16050 Alger',
        'Tél / Fax: 021 40 51 01  \n Mobile: 0560 021 500 / 0560 021 503',
        'www.tiemposoft.com',
      ],
    ),
    'CHERRATA SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_cherrata_soft_500_100.png',
      lines: <String>[
        'CHERRATA SOFT',
        'Cité 600 Logts (Kharrouba) \n Mostaganem',
        'Tél / Fax : 045 207 284 / 044 590 457 \n 0550 995 092/ 0771 144 538',
        'www.cherrata.com',
      ],
    ),
    'EASY SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_easy_soft_500_100.jpg',
      lines: <String>[
        'EASY SOFT',
        'EASY SOFT',
        'Tél / Fax : 0560 93 74 84 / 0550 72 37 52',
        'Email / Site web : contact@easy-soft-dz.net / www.easy-soft-dz.net',
      ],
    ),
    'MOON SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_moon_soft_500_100.jpg',
      lines: <String>[
        'MOON SOFT',
        'CENTRE  AFFAIRE EL WOUROUD N°35 BAB DZAIR  BLIDA',
        'Tél / Fax : +(213) 542 625 339 / +(213) 025 215 237',
        'Email : a.djafri.dz@gmail.com',
      ],
    ),
    'GLOBAL TECH': ResellerBranding(
      logoAsset: 'assets/resellers/logo_global_500_100.png',
      lines: <String>[
        'GLOBAL TECH MEDIA',
        'Cité l indépendance Mellah \n W El-Oued Algérie',
        'Tél/Fax : +(213) 32 14 85 85 \n Mobile : +(213) 770 539 177',
        'www.globaltm.dz',
      ],
    ),
    'DSX SYSTEME': ResellerBranding(
      logoAsset: 'assets/resellers/logo_poliraw_500_100.png',
      lines: <String>[
        'Digital system x',
        'Centre commercial et affaire Mohamadia Mall 2eme étage N°1058 Alger',
        'Mobile : +(213) 770 481 844',
        '-',
      ],
    ),
    'PRO SOLUTION': ResellerBranding(
      logoAsset: 'assets/resellers/logo_pro_solution_500_100.jpg',
      lines: <String>[
        'PRO SOLUTION',
        'Cité Bousshaki F lot n°174 Beb Ezzouar Alger',
        'Mobile : 0770 48 18 44',
        'Email : dsxapps@gmail.com',
      ],
    ),
    'SOFT SPACE': ResellerBranding(
      logoAsset: 'assets/resellers/logo_softspace_500_100.png',
      lines: <String>[
        'SOFT SPACE',
        'LOTISSEMENT AMYOUD NOUVELLE VILLE TIZI OUZOU',
        'Mobile : SAMIR 0770 62 94 19 / 0561 72 50 54',
        'Email :  softspace-dz.com',
      ],
    ),
    'TECH POS': ResellerBranding(
      logoAsset: 'assets/resellers/logo_techpos_500_100.png',
      lines: <String>[
        'TECH POS',
        'Cité Chaabani Mohamed, N°14 \n Djelfa',
        'Tél : 0551 43 44 93',
        'www.techpos-dz.com',
      ],
    ),
    'NDHL': ResellerBranding(
      logoAsset: 'assets/resellers/logo_ndhl_500_100.jpg',
      lines: <String>[
        'SARL NDHL Service Informatique',
        '5 Rue Mohamed Belkahla, Vieux kouba ,Alger',
        'Tél/Fax : 023 80 44 44 / 023 80 45 45 /n Mobile : 0541 71 76 00 / 0661 32 33 85',
        '-',
      ],
    ),
    'IBSMAX': ResellerBranding(
      logoAsset: 'assets/resellers/logo_ibsmax_500_100.jpg',
      lines: <String>[
        'IBS MAX Informatique, Bureautique & Software',
        'N 8, Rue Ben Chaabane Mouloud, Draria - Alger',
        'Mobile : 0561 65 10 23',
        'Email / Site web : contact@ibsmax.com / www.ibsmax.com',
      ],
    ),
    'MMBOX': ResellerBranding(
      logoAsset: 'assets/resellers/logo_mmbox_500_100.jpg',
      lines: <String>[
        'EURL MULTIMEDIA BOX ALGERIA',
        '51,rue Ouled sidi elchikh belfort. El HARRACH Alger',
        'Tél / Fax :   023 82 74 70 / Mobile : 0560 20 70 00',
        'Email / Site web : eurlmultimediabox@gmail.com / www.belfortmarket.com',
      ],
    ),
    'LAGA': ResellerBranding(
      logoAsset: 'assets/resellers/logo_laga_500_100.png',
      lines: <String>[
        'GLOBAL INFO LAGA',
        'Azazga centre',
        'Mobile : 0770979813 / 0770979806',
        'Email : Globalinfolaga@gmail.com',
      ],
    ),
    'DELPHI SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_delphi_soft_500_100.png',
      lines: <String>[
        'ETS KERRICHE DELPHI',
        'CITE 104LGT EPLF N54 NOUVELLE VILLE\n TIZI OUZOU',
        'Mobile : +(213)  550 33 70 13',
        'Email : jubakerriche@yahoo.fr',
      ],
    ),
    'ACIDOMTECH': ResellerBranding(
      logoAsset: 'assets/resellers/logo_acidomtech_500_100.jpg',
      lines: <String>[
        'ACIDOM TECHNOLOGIE SOLUTIONS INFORMATIQUES',
        'Rue du 1er Novembre Willaya du CHLEF-Algerie',
        'Tél/Fax : 027 77 19 52 /n Mobile : 0550 27 72 95   /   0550 20 85 48',
        'Email :acidomtech@yahoo.fr',
      ],
    ),
    'EL KHALIL SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_universoft_500_100.jpg',
      lines: <String>[
        'UNIVERSOFT Solutions',
        '23 RUE DJEBBAR AMOR (CLAIR SOLIEL) SOUK AHRAS',
        'Mobile : 0662 84 23 52',
        'Email : AHMEDKH041@GMAIL.COM',
      ],
    ),
    'BBS': ResellerBranding(
      logoAsset: 'assets/resellers/logo_bbs_500_100.png',
      lines: <String>[
        'Dani Soft',
        'SNTP GROUPE B N°38 DAR EL BEIDA -ALGER',
        'Mobile : 0561 854 889 / 0550231440 / 0550231441',
        'Email : m.bluebird.dz@gmail.com',
      ],
    ),
    'GENERAL IT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_general_it_500_100.png',
      lines: <String>[
        'GENERAL IT',
        'EL HAMIZ',
        'Mobile    : 0550.037.000 / 0550.054.100',
        '-',
      ],
    ),
    'TIFAWT TECHNOLOGIE': ResellerBranding(
      logoAsset: 'assets/resellers/logo_tifawt_500_100.png',
      lines: <String>[
        'TIFAWT TECHNOLOGIE',
        'Cité sntp elhamiz, 16033 \n Alger',
        'Tél/Fax :  Mobile : +(213) 551 23 24 42',
        'Email : tifawttech@gmail.com',
      ],
    ),
    'DARIA COMPUTER': ResellerBranding(
      logoAsset: 'assets/resellers/logo_daria_500_100.png',
      lines: <String>['DARIA-POS', 'DARIA-POS', 'DARIA-POS', 'DARIA-POS'],
    ),
    'DATA PRO': ResellerBranding(
      logoAsset: 'assets/resellers/logo_datapro_500_100.png',
      lines: <String>[
        'DATA PRO',
        'CITE 1406 BT17 LOC N1 BOUMERDES',
        'Fax : 024 79 75 66 \n Tele : 0560 59 49 59 / 0560 14 88 07',
        'khenicheriad@gmail.com',
      ],
    ),
    'AFKAR SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_afkarsoft_500_100.png',
      lines: <String>[
        'AFKAR SOFT',
        'Promotion immobilière el-yasmine les orangers local N°10 - Rouiba',
        'Mobile : 0770 10 27 89  / 0559 33 89 04',
        'Site web : www.afkarsoft.com / www.afkarsoftstore.com',
      ],
    ),
    'AZAD ADRAR': ResellerBranding(
      logoAsset: 'assets/resellers/logo_azad_500_100.png',
      lines: <String>[
        'AZED SYSTEMS Matériel & services informatiques',
        'AZED SYSTEMS Matériel & services informatiques',
        'AZED SYSTEMS Matériel & services informatiques',
        'AZED SYSTEMS Matériel & services informatiques',
      ],
    ),
    'VAST SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_vastsoft_500_100.png',
      lines: <String>['VAST SOFT', 'VAST SOFT', 'VAST SOFT', 'VAST SOFT'],
    ),
    'EASY SOLUTION': ResellerBranding(
      logoAsset: 'assets/resellers/logo_easysolution_500_100.png',
      lines: <String>[
        'EASY SOLUTION',
        'CITE SNTV N°14 ALGER PLAGE -BORDJ EL BAAHRI',
        'ABDELMALEK 0552.70.20.87 / MOHAMED 0556.49.22.51',
        'Email : MALEK_QUASAR@YAHOO.FR',
      ],
    ),
    'CAM PLUS': ResellerBranding(
      logoAsset: 'assets/resellers/logo_cam_plus_500_100.png',
      lines: <String>[
        'HAMZI SECURITY SYSTEM CAM+',
        'Cité Emir Abdelkader \n Tebessa',
        'Tél / Fax :  +213 49 36 34 17 Mobile :  +213 667 36 95 49',
        'Email : camplushamzi@gmail.com',
      ],
    ),
    'EXPERT INFO': ResellerBranding(
      logoAsset: 'assets/resellers/logo_expert_info_500_100.png',
      lines: <String>[
        'EXPERT INFORMATIQUE',
        'CITE EL NASR BATNA',
        'Mobile : 0661 60 48 08 / 0541 42 09 61',
        'Email : nouifod@gmail.com',
      ],
    ),
    'ATLANTIC SOLUTION': ResellerBranding(),
    'KATIA QUEEN SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_queensoft_500_100.png',
      lines: <String>[
        'QUEEN SOFT SOLUTION',
        'El Eulma Setif',
        'Mobile    : 0798 33 79 70 / 0562 00 90 42',
        '-',
      ],
    ),
    'NOUH BARIKA': ResellerBranding(
      logoAsset: 'assets/resellers/logo_nouhbarika_500_100.jpg',
      lines: <String>[
        'AHMED SOFT SOLUTION',
        'Barika Batna',
        'Mobile    : 0559 10 68 76 / 0779 45 45 01',
        '-',
      ],
    ),
    'OA TECH': ResellerBranding(
      logoAsset: 'assets/resellers/logo_oatech_500_100.png',
      lines: <String>[
        'TECHNOLOGY OF SAFETY',
        'El HARRACH - BELFORT',
        'Mobile    :0554 01 47 74',
        '-',
      ],
    ),
    'MATEN AFKAR': ResellerBranding(
      logoAsset: 'assets/resellers/logo_maten_500_100.png',
      lines: <String>[
        'MATEN SOLUTION',
        'MATEN SOLUTION',
        'MATEN SOLUTION',
        'MATEN SOLUTION',
      ],
    ),
    'APEX': ResellerBranding(),
    'INFO MICRO DRIEF': ResellerBranding(
      logoAsset: 'assets/resellers/logo_brsoft_500_100.png',
      lines: <String>[
        'INFO MICRO DRIEF',
        'Relizane',
        'Nouredine  : 0770331069',
        '-',
      ],
    ),
    'BR SOFT': ResellerBranding(
      logoAsset: 'assets/resellers/logo_brsoft_500_100.png',
      lines: <String>[
        'BR SOFT SOLUTION',
        '-',
        'Rachid    :0560 9374 84 \n Ali    : 0550 06 80 68',
        '-',
      ],
    ),
    'TECHNO_INFODZ': ResellerBranding(
      logoAsset: 'assets/resellers/logo_techno_infodz_500_100.png',
      lines: <String>[
        'TECHNO INFO DZ',
        'BOUIRA',
        '0666 63 64 73',
        '-',
      ],
    ),
    'SSG SERVICES': ResellerBranding(),
  };
}
