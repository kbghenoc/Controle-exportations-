import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';

void main() => runApp(const AppControle());

// ===========================================================================
// MODELE : 13 formulaires, 120 champs, chacun avec son code
// ===========================================================================

class FormDef {
  final int id;
  final String code;
  final String titre;
  final String pages;
  final List<String> champs;
  const FormDef(this.id, this.code, this.titre, this.pages, this.champs);
}

const formulaires = <FormDef>[
  FormDef(1, 'F01', 'Expedition initiale', 'p.1', [
    'lot', 'exportateurMine', 'designation', 'colis', 'typeColis',
    'masseNetteKg',
  ]),
  FormDef(2, 'F02', 'Declaration Douane', 'p.2, p.4', [
    'numeroDeclaration', 'declarant', 'acheteur', 'codeNc', 'lot', 'colis',
    'typeColis', 'masseNetteKg', 'valeurDouaneUsd', 'dateDeclaration',
  ]),
  FormDef(3, 'F03', 'Bon de sortie Douane', 'p.3', [
    'camion', 'remorque', 'chauffeur', 'frontiere', 'lot', 'masseNetteKg',
  ]),
  FormDef(4, 'F04', 'Paiements et quittance', 'p.5, p.6, p.7', [
    'numeroQuittance', 'montantTotalPayeUsd', 'banquePaiement',
    'lignesPaiements',
  ]),
  FormDef(5, 'F05', 'Autorisation Mines', 'p.8', [
    'dateAutorisation', 'valeurMinesUsd', 'paysTransit', 'lot', 'acheteur',
  ]),
  FormDef(6, 'F06', 'CEEC Licence et Evaluation', 'p.9, p.10', [
    'numeroLicenceExport', 'dateAutorisation', 'valeurCeecUsd', 'acheteur',
    'lot', 'purete', 'autresProduitsPourcent', 'numeroScelle',
  ]),
  FormDef(71, 'F07-A', 'PV terrain - Tous services', 'p.11', [
    'datePv', 'numeroPv', 'lot', 'colis', 'typeColis', 'masseNetteKg',
    'unitePoids', 'purete', 'itineraire',
  ]),
  FormDef(72, 'F07-B', 'PV terrain - CEEC', 'p.16', [
    'datePv', 'numeroPv', 'lot', 'colis', 'typeColis', 'masseNetteKg',
    'chauffeur', 'acheteur', 'numeroScelle',
  ]),
  FormDef(73, 'F07-C', 'PV terrain - DGDA', 'p.17', [
    'datePv', 'numeroPv', 'lot', 'colis', 'typeColis', 'masseNetteKg',
    'unitePoids', 'camion', 'designation',
  ]),
  FormDef(74, 'F07-D', 'PV terrain - Commerce', 'p.18', [
    'datePv', 'numeroPv', 'lot', 'colis', 'typeColis', 'masseNetteKg',
    'unitePoids', 'chauffeur', 'raturesVisibles',
  ]),
  FormDef(8, 'F08', 'PV de prelevement', 'p.12', [
    'datePrelevement', 'substanceDeclaree', 'lot', 'prelevePar',
    'servicesPresents',
  ]),
  FormDef(9, 'F09', 'Laboratoire prive choisi', 'p.13, p.14', [
    'laboratoire', 'accreditation', 'numeroCertificatLabo', 'lot',
    'typeColis', 'prelevePar', 'purete', 'resultatCo', 'chauffeur',
  ]),
  FormDef(10, 'F10', 'Radioactivite CGEA', 'p.15', [
    'acheteur', 'lot', 'masseNetteKg', 'debitDose', 'activiteBqKg',
    'teneurPpm', 'numeroFicheAnalyse', 'observations',
  ]),
  FormDef(11, 'F11', 'Facture et Packing List', 'p.19, p.20', [
    'numeroFacture', 'acheteur', 'numeroLicenceExport', 'lot', 'typeColis',
    'masseNetteKg', 'masseBruteKg', 'masseBrutePackingKg',
    'prixUnitaireUsdKg', 'valeurFactureUsd', 'banquePaiement',
  ]),
  FormDef(12, 'F12', 'Fiche OGEFREM FERE', 'p.21', [
    'typeColis', 'typeTransport', 'valeurFobUsd', 'paiementFret', 'fretUsd',
  ]),
  FormDef(13, 'F13', 'Convoi et Non-Objection', 'p.22, p.23', [
    'quantiteDeclaree', 'nombreCamionsListe', 'poidsTotalGroupeKg',
    'valeurGlobaleGroupeUsd', 'lot', 'datePassageFrontiere',
    'poidsDeclareT',
  ]),
];

const champsPartages = [
  'lot', 'colis', 'typeColis', 'masseNetteKg', 'acheteur', 'chauffeur',
  'camion', 'designation', 'purete', 'numeroLicenceExport',
];

const libelles = <String, String>{
  'lot': 'Reference du lot', 'colis': 'Nombre de colis',
  'typeColis': 'Type de colis', 'masseNetteKg': 'Masse nette (kg)',
  'masseBruteKg': 'Masse brute facture (kg)',
  'masseBrutePackingKg': 'Masse brute packing list (kg)',
  'acheteur': 'Acheteur / destinataire', 'chauffeur': 'Chauffeur',
  'camion': 'Plaque camion', 'remorque': 'Plaque remorque',
  'designation': 'Designation', 'purete': 'Purete Cu (%)',
  'numeroLicenceExport': 'Numero de licence export',
  'valeurFactureUsd': 'Valeur facture (USD)',
  'valeurDouaneUsd': 'Valeur Douane (USD)',
  'valeurCeecUsd': 'Valeur CEEC (USD)',
  'valeurMinesUsd': 'Valeur Mines (USD)',
  'numeroScelle': 'Numero de scelle',
  'datePassageFrontiere': 'Date passage frontiere',
  'lignesPaiements': 'Lignes de paiement (date ; montant ; reference)',
  'resultatCo': 'Resultat cobalt Co (%)',
  'laboratoire': 'Nom du laboratoire prive',
};

String libelle(String c) => libelles[c] ?? c;

// ===========================================================================
// THEME DARK
// ===========================================================================

const fond = Color(0xFF0B0F14);
const carte = Color(0xFF151C24);
const bordure = Color(0xFF243140);
const accent = Color(0xFF2DD4BF);
const texteSecondaire = Color(0xFF94A3B8);

ThemeData themeDark() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: fond,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      surface: carte,
      onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: fond,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: carte,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: bordure),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: carte,
      labelStyle: const TextStyle(color: texteSecondaire),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: bordure),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: bordure),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: const Color(0xFF04211C),
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: bordure),
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: carte,
      indicatorColor: Color(0xFF123B35),
      labelTextStyle:
          WidgetStatePropertyAll(TextStyle(color: Colors.white)),
    ),
  );
}

// ===========================================================================
// ALERTES
// ===========================================================================

enum Niveau { rouge, orange, info }

class Alerte {
  final String code;
  final Niveau niveau;
  final String titre;
  final String detail;
  const Alerte(this.code, this.niveau, this.titre, this.detail);
  String get niveauTexte => niveau == Niveau.rouge
      ? 'ROUGE'
      : niveau == Niveau.orange
          ? 'ORANGE'
          : 'INFO';
  Color get couleur => niveau == Niveau.rouge
      ? const Color(0xFFF87171)
      : niveau == Niveau.orange
          ? const Color(0xFFFBBF24)
          : const Color(0xFF60A5FA);
  IconData get icone => niveau == Niveau.rouge
      ? Icons.error
      : niveau == Niveau.orange
          ? Icons.warning_amber
          : Icons.info;
}

// ===========================================================================
// APPLICATION + LANCEMENT DARK
// ===========================================================================

class AppControle extends StatelessWidget {
  const AppControle({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle des Exportations',
      debugShowCheckedModeBanner: false,
      theme: themeDark(),
      home: const SplashDark(),
    );
  }
}

class SplashDark extends StatefulWidget {
  const SplashDark({super.key});
  @override
  State<SplashDark> createState() => _SplashState();
}

class _SplashState extends State<SplashDark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) _ouvrir();
    });
  }

  void _ouvrir() {
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const PageAccueil(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fond,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          final largeur = MediaQuery.of(context).size.width - 96;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: t,
                  child: Transform.scale(
                    scale: 0.75 + 0.25 * t,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: carte,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: accent, width: 1.5),
                      ),
                      child: const Icon(Icons.verified_user,
                          size: 64, color: accent),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Opacity(
                  opacity: t,
                  child: const Text('CONTROLE\nDES EXPORTATIONS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          height: 1.3)),
                ),
                const SizedBox(height: 12),
                Opacity(
                  opacity: t,
                  child: const Text('Inspection - Analyse - Rapport',
                      style: TextStyle(color: texteSecondaire, fontSize: 15)),
                ),
                const SizedBox(height: 56),
                SizedBox(
                  width: largeur,
                  height: 56,
                  child: Stack(children: [
                    Positioned(
                        left: 0,
                        right: 0,
                        top: 32,
                        child: Container(height: 3, color: bordure)),
                    Positioned(
                        left: 0,
                        top: 32,
                        child: Container(
                            height: 3, width: largeur * t, color: accent)),
                    Positioned(
                        left: (largeur - 34) * t,
                        top: 0,
                        child: const Icon(Icons.local_shipping,
                            size: 34, color: Colors.white)),
                  ]),
                ),
                const SizedBox(height: 24),
                TextButton(
                    onPressed: _ouvrir,
                    child: const Text('Passer',
                        style: TextStyle(color: texteSecondaire))),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ===========================================================================
// PAGE PRINCIPALE
// ===========================================================================

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});
  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  final Map<String, TextEditingController> _ctrl = {};
  int _formActif = 11;
  int _onglet = 0;
  String _codeInspection = '';
  List<Map<String, dynamic>> _inspections = [];

  @override
  void initState() {
    super.initState();
    _codeInspection = _nouveauCode();
    _chargerBase();
  }

  String _nouveauCode() {
    final d = DateTime.now();
    String deux(int n) => n.toString().padLeft(2, '0');
    return 'INSP-${d.year}${deux(d.month)}${deux(d.day)}-'
        '${deux(d.hour)}${deux(d.minute)}${deux(d.second)}';
  }

  TextEditingController ctrl(int id, String champ) => _ctrl.putIfAbsent(
        '$id:$champ',
        () => TextEditingController(text: _exemple['$id:$champ'] ?? ''),
      );

  String valeur(int id, String champ) => ctrl(id, champ).text.trim();

  static const _exemple = <String, String>{
    '2:acheteur': 'SHANGHAI RUIPENG', '2:typeColis': 'Palettes',
    '2:masseNetteKg': '36686', '2:valeurDouaneUsd': '351485.89',
    '2:lot': 'CGL25/3/103', '2:colis': '19',
    '3:chauffeur': '', '3:camion': 'T850DZV',
    '5:valeurMinesUsd': '341807.10', '5:dateAutorisation': '03/06/2025',
    '6:numeroLicenceExport': 'DEC1577081', '6:valeurCeecUsd': '351664',
    '6:acheteur': 'SHANJIN RUIPENG', '6:autresProduitsPourcent': '0.01',
    '6:numeroScelle': '',
    '71:itineraire': 'USA',
    '72:typeColis': 'paquets', '72:numeroScelle': '',
    '72:chauffeur': 'MUSSA JUMA ASWILE', '72:acheteur': 'SHANJIN RUIPENG',
    '73:lot': '', '73:numeroPv': '', '73:masseNetteKg': '36620',
    '73:unitePoids': '', '73:colis': '19',
    '74:masseNetteKg': '36620', '74:unitePoids': 'Tonnes',
    '74:chauffeur': 'MUSSA JUMA', '74:raturesVisibles': 'oui',
    '74:typeColis': 'paquets',
    '8:substanceDeclaree': 'Cobalt et Cu', '8:datePrelevement': '28/05/2025',
    '8:prelevePar': 'Services de l\'Etat',
    '9:laboratoire': 'Laboratoire prive', '9:accreditation': 'ISO/IEC 17025',
    '9:purete': '99.99', '9:resultatCo': '', '9:typeColis': 'Bundles',
    '9:prelevePar': 'Laboratoire prive',
    '9:chauffeur': 'MUSSA JUMA ASWILE',
    '10:acheteur': 'SHANJING RUIPENG', '10:observations': 'OK',
    '10:activiteBqKg': '-', '10:teneurPpm': '-',
    '10:numeroFicheAnalyse': '-', '10:masseNetteKg': '36620',
    '11:acheteur': 'SHANJING RUIPENG SHANGHAI TRADING CO. LTD',
    '11:numeroLicenceExport': 'DEC1517780-D26A2B9E-EB',
    '11:masseNetteKg': '36620', '11:masseBruteKg': '36686',
    '11:masseBrutePackingKg': '36666', '11:prixUnitaireUsdKg': '9.53490',
    '11:valeurFactureUsd': '349168.04', '11:typeColis': 'Bundles/Bags',
    '11:lot': 'CGL25/3/103',
    '11:banquePaiement': 'Bank of China (Hong Kong) Limited',
    '12:typeColis': 'CARTON(S)', '12:typeTransport': 'Routier VRAC/BULK',
    '12:valeurFobUsd': '349168.04', '12:paiementFret': 'PREPAID',
    '12:fretUsd': '0',
    '13:quantiteDeclaree': '6', '13:poidsTotalGroupeKg': '203480',
    '13:valeurGlobaleGroupeUsd': '1940161.45',
    '13:nombreCamionsListe': '12', '13:datePassageFrontiere': '',
    '13:poidsDeclareT': '36.620', '13:lot': 'CGL25/3/103',
  };

  // -------------------------------------------------------------------------
  // MOTEUR D'ALERTES
  // -------------------------------------------------------------------------

  String _normaliser(String v) =>
      v.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  double? _nombre(String v) => double.tryParse(v.replaceAll(',', '.'));

  List<Alerte> analyser() {
    final brut = <(Niveau, String, String)>[];

    for (final champ in champsPartages) {
      final parValeur = <String, List<String>>{};
      for (final f in formulaires) {
        if (!f.champs.contains(champ)) continue;
        final v = valeur(f.id, champ);
        if (v.isEmpty) continue;
        parValeur.putIfAbsent(_normaliser(v), () => []).add(f.pages);
      }
      if (parValeur.length > 1) {
        brut.add((
          Niveau.orange,
          '${libelle(champ)} : ${parValeur.length} valeurs differentes',
          parValeur.entries
              .map((e) => '"${e.key}" ${e.value.join(', ')}')
              .join(' ; ')
        ));
      }
    }

    final prix = <String, String>{
      'Mines p.8': valeur(5, 'valeurMinesUsd'),
      'Facture p.19': valeur(11, 'valeurFactureUsd'),
      'Douane p.2': valeur(2, 'valeurDouaneUsd'),
      'CEEC p.9': valeur(6, 'valeurCeecUsd'),
    }..removeWhere((_, v) => v.isEmpty);
    if (prix.values.map(_normaliser).toSet().length > 1) {
      brut.add((
        Niveau.rouge,
        'Plusieurs prix pour le meme lot',
        prix.entries.map((e) => '${e.key} : ${e.value} USD').join(' ; ')
      ));
    }

    final net = _nombre(valeur(11, 'masseNetteKg'));
    final pu = _nombre(valeur(11, 'prixUnitaireUsdKg'));
    final vf = _nombre(valeur(11, 'valeurFactureUsd'));
    if (net != null && pu != null && vf != null && (net * pu - vf).abs() > 1) {
      brut.add((
        Niveau.rouge,
        'Calcul facture incorrect',
        '$net x $pu = ${(net * pu).toStringAsFixed(2)} contre $vf declare'
      ));
    }
    final brutF = _nombre(valeur(11, 'masseBruteKg'));
    final brutP = _nombre(valeur(11, 'masseBrutePackingKg'));
    if (brutF != null && brutP != null && brutF != brutP) {
      brut.add((
        Niveau.orange,
        'Deux poids bruts chez le meme emetteur (p.19/p.20)',
        'Facture $brutF kg ; packing list $brutP kg ; ecart ${brutF - brutP} kg'
      ));
    }

    void regle(bool c, Niveau n, String t, String d) {
      if (c) brut.add((n, t, d));
    }

    regle(valeur(73, 'lot').isEmpty, Niveau.rouge,
        'PV sans numero de lot (p.17)',
        'Impossible de prouver quel vehicule ce pointage concerne');
    regle(valeur(73, 'numeroPv').isEmpty, Niveau.orange,
        'PV sans numero (p.17)', 'Document officiel non numerote');
    regle(valeur(3, 'chauffeur').isEmpty && valeur(9, 'chauffeur').isNotEmpty,
        Niveau.orange, 'Chauffeur absent au bon de sortie (p.3)',
        'Pourtant identifie ailleurs : ${valeur(9, 'chauffeur')}');
    regle(valeur(72, 'numeroScelle').isEmpty, Niveau.rouge,
        'Scellage sans numero (p.16)',
        'Aucun controle possible a la frontiere');
    regle(
        valeur(10, 'observations').toUpperCase() == 'OK' &&
            (valeur(10, 'activiteBqKg') == '-' ||
                valeur(10, 'activiteBqKg').isEmpty),
        Niveau.rouge,
        'Radioactivite OK sans mesures (p.15)',
        'Activite, teneur et fiche d\'analyse absentes');
    regle(
        valeur(8, 'substanceDeclaree').toLowerCase().contains('cobalt') &&
            valeur(9, 'resultatCo').isEmpty,
        Niveau.rouge,
        'Cobalt mentionne, jamais analyse (p.12/p.13)',
        'Le laboratoire prive ne teste que le cuivre');
    regle(
        valeur(8, 'prelevePar').isNotEmpty &&
            valeur(9, 'prelevePar').isNotEmpty &&
            _normaliser(valeur(8, 'prelevePar')) !=
                _normaliser(valeur(9, 'prelevePar')),
        Niveau.orange,
        'Qui a preleve l\'echantillon ? (p.12/p.13)',
        '${valeur(8, 'prelevePar')} contre ${valeur(9, 'prelevePar')}');
    regle(
        valeur(74, 'unitePoids').toLowerCase().startsWith('tonne') &&
            (_nombre(valeur(74, 'masseNetteKg')) ?? 0) > 1000,
        Niveau.rouge,
        'Erreur d\'unite (p.18)',
        '${valeur(74, 'masseNetteKg')} tonnes ecrites au lieu de kg');
    regle(valeur(74, 'raturesVisibles') == 'oui', Niveau.orange,
        'Ratures sur document qui les interdit (p.18)',
        'Caduc selon sa propre mention');
    regle(
        valeur(12, 'paiementFret') == 'PREPAID' &&
            (_nombre(valeur(12, 'fretUsd')) ?? 1) == 0,
        Niveau.orange,
        'Fret prepaid a 0 USD (p.21)',
        'Fret non declare');
    regle(valeur(13, 'datePassageFrontiere').isEmpty, Niveau.orange,
        'Aucune preuve de passage frontiere (p.23)',
        'Le dossier ne prouve pas la sortie');
    regle(
        valeur(13, 'quantiteDeclaree') == '6' &&
            valeur(13, 'nombreCamionsListe') == '12',
        Niveau.orange,
        '6 lots autorises, 12 lots listes (p.22/p.23)',
        'La moitie du convoi sans autorisation dans le dossier');
    regle(valeur(11, 'banquePaiement').toLowerCase().contains('hong kong'),
        Niveau.info, 'Paiement a l\'etranger (p.19)',
        'Suivi du rapatriement des recettes a verifier');

    brut.sort((a, b) => a.$1.index.compareTo(b.$1.index));
    return [
      for (var i = 0; i < brut.length; i++)
        Alerte('AL-${(i + 1).toString().padLeft(3, '0')}', brut[i].$1,
            brut[i].$2, brut[i].$3)
    ];
  }

  // -------------------------------------------------------------------------
  // BASE DE DONNEES LOCALE - PERMANENTE
  // -------------------------------------------------------------------------

  Future<Directory> get _dossierBase async {
    final dir = await getApplicationDocumentsDirectory();
    final dossier = Directory('${dir.path}/controle_base');
    if (!await dossier.exists()) {
      await dossier.create(recursive: true);
    }
    return dossier;
  }

  Future<File> get _fichierBase async {
    final dossier = await _dossierBase;
    return File('${dossier.path}/inspections.json');
  }

  Future<Directory> get _dossierRapports async {
    final dir = await getApplicationDocumentsDirectory();
    final dossier = Directory('${dir.path}/rapports_export');
    if (!await dossier.exists()) {
      await dossier.create(recursive: true);
    }
    return dossier;
  }

  Future<void> _chargerBase() async {
    try {
      final fichier = await _fichierBase;
      if (await fichier.exists()) {
        final liste = jsonDecode(await fichier.readAsString()) as List;
        setState(() =>
            _inspections = liste.cast<Map<String, dynamic>>());
      }
    } catch (_) {}
  }

  Future<void> _sauverBase() async {
    final fichier = await _fichierBase;
    await fichier.writeAsString(jsonEncode(_inspections));
  }

  Map<String, String> _valeursActuelles() => {
        for (final f in formulaires)
          for (final c in f.champs) '${f.id}:$c': valeur(f.id, c),
      };

  Future<void> _enregistrerInspection() async {
    final alertes = analyser();
    _inspections.removeWhere((i) => i['code'] == _codeInspection);
    _inspections.insert(0, {
      'code': _codeInspection,
      'lot': valeur(11, 'lot'),
      'date': DateTime.now().toIso8601String(),
      'rouges': alertes.where((a) => a.niveau == Niveau.rouge).length,
      'oranges': alertes.where((a) => a.niveau == Niveau.orange).length,
      'alertes': alertes
          .map((a) => '${a.code} [${a.niveauTexte}] ${a.titre} : ${a.detail}')
          .toList(),
      'valeurs': _valeursActuelles(),
    });
    await _sauverBase();
    setState(() {});
    _message('Inspection $_codeInspection enregistree');
  }

  void _chargerInspection(Map<String, dynamic> inspection) {
    final valeurs = (inspection['valeurs'] as Map).cast<String, dynamic>();
    valeurs.forEach((cle, v) {
      final parties = cle.split(':');
      ctrl(int.parse(parties[0]), parties[1]).text = v.toString();
    });
    setState(() {
      _codeInspection = inspection['code'] as String;
      _onglet = 1;
    });
    _message('Inspection $_codeInspection chargee');
  }

  Future<void> _supprimerInspection(String code) async {
    _inspections.removeWhere((i) => i['code'] == code);
    await _sauverBase();
    setState(() {});
    _message('Inspection $code supprimee');
  }

  Future<void> _toutEffacer() async {
    _inspections = [];
    await _sauverBase();
    setState(() {});
    _message('Base de donnees videe');
  }

  void _nouvelleInspection() {
    for (final c in _ctrl.values) {
      c.text = '';
    }
    setState(() {
      _codeInspection = _nouveauCode();
      _onglet = 1;
    });
  }

  // -------------------------------------------------------------------------
  // CONFIRMATION AVANT SUPPRESSION
  // -------------------------------------------------------------------------

  Future<void> _confirmerSuppression(String code) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette inspection ?'),
        content: Text(
            'Tu vas supprimer $code.\nCette action est irreversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF87171)),
            child: const Text('Oui, supprimer',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _supprimerInspection(code);
    }
  }

  Future<void> _confirmerToutEffacer() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('TOUT SUPPRIMER ?'),
        content: Text(
            'Tu vas supprimer ${_inspections.length} inspection(s).\nTu ne pourras plus les recuperer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF87171)),
            child: const Text('Oui, tout effacer',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _toutEffacer();
    }
  }

  void _message(String texte) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texte)));
    }
  }

  // -------------------------------------------------------------------------
  // RAPPORT PDF (genere sans package)
  // -------------------------------------------------------------------------

  String _ascii(String s) {
    const remplacements = {
      'é': 'e', 'è': 'e', 'ê': 'e', 'à': 'a', 'ù': 'u', 'ô': 'o',
      'î': 'i', 'ç': 'c', 'É': 'E', 'À': 'A',
    };
    var r = s;
    remplacements.forEach((k, v) => r = r.replaceAll(k, v));
    return r.replaceAll(RegExp(r'[^\x20-\x7E]'), '');
  }

  List<int> _pdfDepuisLignes(List<String> lignes) {
    const parPage = 44;
    final pages = <List<String>>[];
    for (var i = 0; i < lignes.length; i += parPage) {
      pages.add(lignes.sublist(
          i, i + parPage > lignes.length ? lignes.length : i + parPage));
    }
    if (pages.isEmpty) pages.add(['Rapport vide']);

    final objets = <String>[];
    objets.add('<< /Type /Catalog /Pages 2 0 R >>');
    final enfants = [
      for (var i = 0; i < pages.length; i++) '${3 + i * 2} 0 R'
    ].join(' ');
    objets.add('<< /Type /Pages /Kids [$enfants] /Count ${pages.length} >>');
    final policeId = 3 + pages.length * 2;
    for (var i = 0; i < pages.length; i++) {
      objets.add('<< /Type /Page /Parent 2 0 R '
          '/MediaBox [0 0 595 842] '
          '/Resources << /Font << /F1 $policeId 0 R >> >> '
          '/Contents ${4 + i * 2} 0 R >>');
      final flux = StringBuffer('BT /F1 11 Tf 48 790 Td 15 TL\n');
      for (final ligne in pages[i]) {
        final propre = _ascii(ligne)
            .replaceAll('\\', '\\\\')
            .replaceAll('(', '\\(')
            .replaceAll(')', '\\)');
        flux.writeln('($propre) Tj T*');
      }
      flux.write('ET');
      objets.add('<< /Length ${flux.length} >>\nstream\n$flux\nendstream');
    }
    objets.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');

    final sortie = StringBuffer('%PDF-1.4\n');
    final positions = <int>[];
    for (var i = 0; i < objets.length; i++) {
      positions.add(sortie.length);
      sortie.write('${i + 1} 0 obj\n${objets[i]}\nendobj\n');
    }
    final debutXref = sortie.length;
    sortie.write('xref\n0 ${objets.length + 1}\n');
    sortie.write('0000000000 65535 f \n');
    for (final p in positions) {
      sortie.write('${p.toString().padLeft(10, '0')} 00000 n \n');
    }
    sortie.write('trailer\n<< /Size ${objets.length + 1} /Root 1 0 R >>\n'
        'startxref\n$debutXref\n%%EOF');
    return latin1.encode(sortie.toString());
  }

  List<String> _lignesRapportActuel() {
    final alertes = analyser();
    final lignes = <String>[
      'RAPPORT DE CONTROLE DES EXPORTATIONS',
      '',
      'Code inspection : $_codeInspection',
      'Lot : ${valeur(11, 'lot')}',
      'Date : ${DateTime.now()}',
      'Alertes rouges : ${alertes.where((a) => a.niveau == Niveau.rouge).length}',
      'Alertes oranges : ${alertes.where((a) => a.niveau == Niveau.orange).length}',
      '',
      'INCOHERENCES',
      '',
    ];
    for (final a in alertes) {
      lignes.add('${a.code} [${a.niveauTexte}] ${a.titre}');
      lignes.add('    ${a.detail}');
    }
    lignes.addAll(['', 'DONNEES PAR FORMULAIRE', '']);
    for (final f in formulaires) {
      final remplies =
          f.champs.where((c) => valeur(f.id, c).isNotEmpty).toList();
      if (remplies.isEmpty) continue;
      lignes.add('${f.code} - ${f.titre} (${f.pages})');
      for (final c in remplies) {
        lignes.add('    ${libelle(c)} : ${valeur(f.id, c)}');
      }
      lignes.add('');
    }
    return lignes;
  }

  // --- PDF ACTUEL : CREER + PARTAGER + OUVRIR ---

  Future<File> _creerPdfActuelFichier() async {
    final dossier = await _dossierRapports;
    final nom = 'RAPPORT_${_codeInspection}.pdf';
    final fichier = File('${dossier.path}/$nom');
    await fichier.writeAsBytes(_pdfDepuisLignes(_lignesRapportActuel()));
    return fichier;
  }

  Future<void> _exporterPdfActuel() async {
    final fichier = await _creerPdfActuelFichier();
    _message('PDF cree : ${fichier.path}');
  }

  Future<void> _partagerPdfActuel() async {
    final fichier = await _creerPdfActuelFichier();
    await Share.shareXFiles(
      [XFile(fichier.path)],
      text: 'Rapport de controle - Lot ${valeur(11, 'lot')} - $_codeInspection',
      subject: 'Rapport de controle exportation',
    );
  }

  Future<void> _ouvrirPdfActuel() async {
    final fichier = await _creerPdfActuelFichier();
    final resultat = await OpenFilex.open(fichier.path);
    if (resultat.type != ResultType.done) {
      _message('Impossible d\'ouvrir le PDF. Installe un lecteur PDF.');
    }
  }

  // --- PDF GENERAL : CREER + PARTAGER ---

  Future<File> _creerPdfGeneralFichier() async {
    final lignes = <String>[
      'RAPPORT GENERAL - TOUTES LES INSPECTIONS',
      'Nombre d\'inspections : ${_inspections.length}',
      'Date : ${DateTime.now()}',
      '',
    ];
    for (final i in _inspections) {
      lignes.addAll([
        '--------------------------------------------------',
        'Code : ${i['code']}',
        'Lot : ${i['lot']}',
        'Date : ${i['date']}',
        'Rouges : ${i['rouges']}   Oranges : ${i['oranges']}',
        '',
      ]);
      for (final a in (i['alertes'] as List)) {
        lignes.add(a.toString());
      }
      lignes.add('');
    }
    final dossier = await _dossierRapports;
    final fichier = File('${dossier.path}/RAPPORT_GENERAL.pdf');
    await fichier.writeAsBytes(_pdfDepuisLignes(lignes));
    return fichier;
  }

  Future<void> _exporterPdfToutes() async {
    final fichier = await _creerPdfGeneralFichier();
    _message('PDF general cree : ${fichier.path}');
  }

  Future<void> _partagerPdfToutes() async {
    final fichier = await _creerPdfGeneralFichier();
    await Share.shareXFiles([XFile(fichier.path)],
        text: 'Rapport general - ${_inspections.length} inspections');
  }

  Future<void> _exporterBaseJson() async {
    final dossier = await _dossierRapports;
    final fichier = File('${dossier.path}/base_inspections.json');
    await fichier.writeAsString(
        const JsonEncoder.withIndent('  ').convert(_inspections));
    await Clipboard.setData(ClipboardData(text: fichier.path));
    _message('Base exportee : ${fichier.path}');
  }

  // -------------------------------------------------------------------------
  // INTERFACE
  // -------------------------------------------------------------------------

  Widget _carteStat(String titre, String v, IconData icone, Color couleur) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Icon(icone, color: couleur, size: 34),
          const SizedBox(height: 12),
          Text(v,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(titre,
              textAlign: TextAlign.center,
              style: const TextStyle(color: texteSecondaire)),
        ]),
      ),
    );
  }

  Widget _dashboard(List<Alerte> alertes) {
    final rouges = alertes.where((a) => a.niveau == Niveau.rouge).length;
    final oranges = alertes.where((a) => a.niveau == Niveau.orange).length;
    var total = 0, remplis = 0;
    for (final f in formulaires) {
      for (final c in f.champs) {
        total++;
        if (valeur(f.id, c).isNotEmpty) remplis++;
      }
    }
    final avancement = total == 0 ? 0.0 : remplis / total;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(_codeInspection,
            style: const TextStyle(color: accent, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Lot ${valeur(11, 'lot')}',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        const Text('Inspection en cours',
            style: TextStyle(color: texteSecondaire, fontSize: 16)),
        const SizedBox(height: 24),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _carteStat('Alertes rouges', '$rouges', Icons.error,
                const Color(0xFFF87171)),
            _carteStat('Alertes oranges', '$oranges', Icons.warning_amber,
                const Color(0xFFFBBF24)),
            _carteStat('Prix facture USD', valeur(11, 'valeurFactureUsd'),
                Icons.payments, accent),
            _carteStat('Masse nette kg', valeur(11, 'masseNetteKg'),
                Icons.scale, const Color(0xFF60A5FA)),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saisie : $remplis / $total champs '
                    '(${(avancement * 100).round()} %)'),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: avancement,
                    minHeight: 12,
                    backgroundColor: bordure,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 14),
                Text('Inspections en base : ${_inspections.length}',
                    style: const TextStyle(color: texteSecondaire)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => setState(() => _onglet = 1),
          icon: const Icon(Icons.edit_note),
          label: const Text('Ouvrir les 13 formulaires'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _enregistrerInspection,
          icon: const Icon(Icons.save),
          label: const Text('Enregistrer dans la base'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _exporterPdfActuel,
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Rapport PDF de cette inspection'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _partagerPdfActuel,
          icon: const Icon(Icons.share),
          label: const Text('Partager le PDF (WhatsApp)'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _ouvrirPdfActuel,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Ouvrir le PDF'),
        ),
      ],
    );
  }

  Widget _carteAlerte(Alerte a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: carte,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: a.couleur.withOpacity(0.55), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: a.couleur.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(a.icone, color: a.couleur, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${a.code} - ${a.niveauTexte}',
                    style: TextStyle(
                        color: a.couleur,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1)),
                const SizedBox(height: 6),
                Text(a.titre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text(a.detail,
                    style: const TextStyle(
                        color: texteSecondaire, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _saisie(List<Alerte> alertes) {
    final form = formulaires.firstWhere((f) => f.id == _formActif);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DropdownButtonFormField<int>(
          value: _formActif,
          isExpanded: true,
          decoration: const InputDecoration(
              labelText: 'Formulaire (13 au total, 120 champs)'),
          items: formulaires
              .map((f) => DropdownMenuItem(
                  value: f.id,
                  child: Text('${f.code} - ${f.titre} (${f.pages})',
                      overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: (v) => setState(() => _formActif = v!),
        ),
        const SizedBox(height: 24),
        for (final champ in form.champs)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextField(
              controller: ctrl(form.id, champ),
              maxLines: champ.startsWith('lignes') ? 4 : 1,
              decoration: InputDecoration(labelText: libelle(champ)),
              onChanged: (_) => setState(() {}),
            ),
          ),
        const SizedBox(height: 16),
        Text('Alertes (${alertes.length})',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 18),
        for (final a in alertes) _carteAlerte(a),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _enregistrerInspection,
          icon: const Icon(Icons.save),
          label: const Text('Enregistrer dans la base'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _exporterPdfActuel,
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Rapport PDF de cette inspection'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _partagerPdfActuel,
          icon: const Icon(Icons.share),
          label: const Text('Partager le PDF (WhatsApp)'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _ouvrirPdfActuel,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Ouvrir le PDF'),
        ),
      ],
    );
  }

  Widget _base() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Base de donnees',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('${_inspections.length} inspection(s) enregistree(s)',
            style: const TextStyle(color: texteSecondaire)),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _nouvelleInspection,
          icon: const Icon(Icons.add),
          label: const Text('Nouvelle inspection'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _inspections.isEmpty ? null : _exporterPdfToutes,
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Exporter toutes en PDF'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _inspections.isEmpty ? null : _partagerPdfToutes,
          icon: const Icon(Icons.share),
          label: const Text('Partager le rapport general'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _inspections.isEmpty ? null : _exporterBaseJson,
          icon: const Icon(Icons.download),
          label: const Text('Exporter la base (JSON)'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _inspections.isEmpty ? null : _confirmerToutEffacer,
          icon: const Icon(Icons.delete_forever,
              color: Color(0xFFF87171)),
          label: const Text('Tout supprimer',
              style: TextStyle(color: Color(0xFFF87171))),
        ),
        const SizedBox(height: 28),
        if (_inspections.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aucune inspection enregistree pour le moment.',
                  style: TextStyle(color: texteSecondaire)),
            ),
          ),
        for (final i in _inspections)
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i['code'].toString(),
                      style: const TextStyle(
                          color: accent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Lot ${i['lot']}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                      'Rouges : ${i['rouges']}   Oranges : ${i['oranges']}',
                      style: const TextStyle(color: texteSecondaire)),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _chargerInspection(i),
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Ouvrir'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _confirmerSuppression(i['code'].toString()),
                        icon: const Icon(Icons.delete,
                            color: Color(0xFFF87171)),
                        label: const Text('Supprimer',
                            style: TextStyle(color: Color(0xFFF87171))),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final alertes = analyser();
    return Scaffold(
      appBar: AppBar(title: const Text('Controle des Exportations')),
      body: _onglet == 0
          ? _dashboard(alertes)
          : _onglet == 1
              ? _saisie(alertes)
              : _base(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (i) => setState(() => _onglet = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.edit_note), label: 'Formulaires'),
          NavigationDestination(
              icon: Icon(Icons.storage), label: 'Base'),
        ],
      ),
    );
  }
}
