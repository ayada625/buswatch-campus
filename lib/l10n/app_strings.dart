import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Tous les textes de l'application, en français et en arabe.
/// Dans un widget : `context.tr.history`.
///
/// Les données (noms des lignes et des arrêts, états) restent enregistrées en
/// français dans SQLite ; elles sont seulement traduites à l'affichage.
abstract class AppStrings {
  const AppStrings();

  static const LocalizationsDelegate<AppStrings> delegate = _Delegate();

  static const List<Locale> supportedLocales = [Locale('fr'), Locale('ar')];

  // Menu et accueil
  String get tagline;
  String get menuTagline;
  String get home;
  String get reportBus;
  String get historyMenu;
  String get history;
  String get statistics;
  String get map;
  String get language;
  String get campus;
  String get searchHint;
  String get loadDataError;
  String get loadError;
  String get retry;
  String get busLines;
  String get noResult;
  String get latestReports;
  String get seeAll;
  String get noRecentReport;
  String get unknownStop;
  String get favoriteError;
  String get addFavorite;
  String get removeFavorite;
  String stopCount(int n);

  // Détail d'une ligne
  String lineTitle(String code);
  String get noStops;
  String get passed;
  String get seenHere;
  String eta(String time);
  String minutesFromPrevious(int minutes);
  String get noRecentReportLine;
  String get beFirst;
  String get live;
  String busSeenAt(String stop);
  String get atTerminus;
  String nextStop(String stop);
  String get brokenWarning;

  // Historique et statistiques
  String get today;
  String get yesterday;
  String get all;
  String get emptyHistory;
  String get emptyFilter;
  String reportCount(int n);
  String reportNoun(int n);
  String get statesBreakdown;
  String get allReports;
  String get noReportYet;

  // Formulaire
  String get newReport;
  String get linesError;
  String get stopsError;
  String get reportSaved;
  String get saveError;
  String get formIntro;
  String get line;
  String get stop;
  String get chooseLineFirst;
  String get loading;
  String get chooseLine;
  String get chooseStop;
  String get busState;
  String get chooseState;
  String get crowd;
  String get chooseCrowd;
  String retryIn(String time);
  String get send;

  // Carte
  String get mapKeyMissingTitle;
  String get mapKeyMissingText;
  String get openRoute;
  String get openStop;
  String get approximatePosition;
  String get positionToComplete;
  String get mapOpenError;

  // Valeurs
  /// Libellé d'un état : `PASSAGE`, `COMPLET`, `RETARD` ou `PANNE`.
  String status(String code);

  /// Libellé des puces du formulaire.
  String statusChip(String code);
  String crowdLabel(int level);
  String get justNow;
  String minutesAgo(int n);
  String hoursAgo(int n);
  String daysAgo(int n);
  String lineName(String french);
  String stopName(String french);
}

class FrStrings extends AppStrings {
  const FrStrings();

  @override
  String get tagline => 'Où est mon bus ? Suivez-le en direct.';
  @override
  String get menuTagline => 'Signalez, suivez, arrivez à l\'heure.';
  @override
  String get home => 'Accueil';
  @override
  String get reportBus => 'Signaler un bus';
  @override
  String get historyMenu => 'Historique des signalements';
  @override
  String get history => 'Historique';
  @override
  String get statistics => 'Statistiques';
  @override
  String get map => 'Carte';
  @override
  String get language => 'Langue';
  @override
  String get campus => 'Campus de Nador';
  @override
  String get searchHint => 'Rechercher une ligne ou un arrêt';
  @override
  String get loadDataError => 'Erreur de chargement des données';
  @override
  String get loadError => 'Erreur de chargement';
  @override
  String get retry => 'Réessayer';
  @override
  String get busLines => 'Lignes de bus';
  @override
  String get noResult => 'Aucun résultat pour cette recherche';
  @override
  String get latestReports => 'Derniers signalements';
  @override
  String get seeAll => 'Tout voir';
  @override
  String get noRecentReport => 'Aucun signalement récent';
  @override
  String get unknownStop => 'Arrêt inconnu';
  @override
  String get favoriteError => 'Impossible de modifier les favoris.';
  @override
  String get addFavorite => 'Ajouter aux favoris';
  @override
  String get removeFavorite => 'Retirer des favoris';
  @override
  String stopCount(int n) => '$n arrêts';

  @override
  String lineTitle(String code) => 'Ligne $code';
  @override
  String get noStops => 'Aucun arrêt pour cette ligne';
  @override
  String get passed => 'Passé';
  @override
  String get seenHere => 'Bus signalé ici';
  @override
  String eta(String time) => 'ETA $time';
  @override
  String minutesFromPrevious(int minutes) =>
      '+$minutes min depuis l\'arrêt précédent';
  @override
  String get noRecentReportLine => 'Aucun signalement récent pour cette ligne';
  @override
  String get beFirst => 'Soyez le premier à signaler un bus !';
  @override
  String get live => 'EN DIRECT';
  @override
  String busSeenAt(String stop) => 'Bus vu à $stop';
  @override
  String get atTerminus => 'Le bus est au terminus.';
  @override
  String nextStop(String stop) => 'Prochain arrêt : $stop';
  @override
  String get brokenWarning =>
      '⚠ Bus signalé en panne : les heures affichées sont indicatives.';

  @override
  String get today => 'Aujourd\'hui';
  @override
  String get yesterday => 'Hier';
  @override
  String get all => 'Tous';
  @override
  String get emptyHistory => 'Aucun signalement dans l\'historique';
  @override
  String get emptyFilter => 'Aucun signalement pour ce filtre';
  @override
  String reportCount(int n) => '$n ${reportNoun(n)}';
  @override
  String reportNoun(int n) => n > 1 ? 'signalements' : 'signalement';
  @override
  String get statesBreakdown => 'Répartition des états';
  @override
  String get allReports => 'Tous les signalements enregistrés';
  @override
  String get noReportYet => 'Aucun signalement pour le moment';

  @override
  String get newReport => 'Nouveau signalement';
  @override
  String get linesError => 'Impossible de charger les lignes.';
  @override
  String get stopsError => 'Impossible de charger les arrêts.';
  @override
  String get reportSaved => 'Signalement enregistré. Merci !';
  @override
  String get saveError => 'Échec de l\'enregistrement. Veuillez réessayer.';
  @override
  String get formIntro =>
      'Où est le bus ? Aidez les autres étudiants en partageant '
      'sa situation en temps réel.';
  @override
  String get line => 'Ligne';
  @override
  String get stop => 'Arrêt';
  @override
  String get chooseLineFirst => 'Choisissez d\'abord une ligne';
  @override
  String get loading => 'Chargement…';
  @override
  String get chooseLine => 'Choisissez une ligne';
  @override
  String get chooseStop => 'Choisissez un arrêt';
  @override
  String get busState => 'État du bus';
  @override
  String get chooseState => 'Choisissez un état';
  @override
  String get crowd => 'Affluence';
  @override
  String get chooseCrowd => 'Choisissez une affluence';
  @override
  String retryIn(String time) => 'Réessayez dans $time';
  @override
  String get send => 'Envoyer le signalement';

  @override
  String get mapKeyMissingTitle => 'Clé Google Maps à ajouter';
  @override
  String get mapKeyMissingText =>
      'La carte s\'affichera ici dès qu\'une clé sera ajoutée '
      '(voir le README). En attendant, les arrêts s\'ouvrent dans '
      'l\'application Google Maps.';
  @override
  String get openRoute => 'Voir l\'itinéraire dans Google Maps';
  @override
  String get openStop => 'Ouvrir dans Google Maps';
  @override
  String get approximatePosition => 'Position approximative';
  @override
  String get positionToComplete => 'Recherché par son nom';
  @override
  String get mapOpenError => 'Impossible d\'ouvrir Google Maps.';

  @override
  String status(String code) => switch (code.toUpperCase()) {
    'PASSAGE' => 'Passage',
    'RETARD' => 'Retard',
    'COMPLET' => 'Complet',
    'PANNE' => 'Panne',
    _ => code,
  };
  @override
  String statusChip(String code) => code;
  @override
  String crowdLabel(int level) => switch (level) {
    1 => 'Faible',
    2 => 'Moyenne',
    3 => 'Élevée',
    _ => '?',
  };
  @override
  String get justNow => 'à l\'instant';
  @override
  String minutesAgo(int n) => 'il y a $n min';
  @override
  String hoursAgo(int n) => 'il y a $n h';
  @override
  String daysAgo(int n) => 'il y a $n j';
  @override
  String lineName(String french) => french;
  @override
  String stopName(String french) => french;
}

class ArStrings extends AppStrings {
  const ArStrings();

  @override
  String get tagline => 'فين وصل الطوبيس؟ تبعو مباشرة.';
  @override
  String get menuTagline => 'بلّغ، تابع، ووصل في الوقت.';
  @override
  String get home => 'الرئيسية';
  @override
  String get reportBus => 'التبليغ عن حافلة';
  @override
  String get historyMenu => 'سجل البلاغات';
  @override
  String get history => 'السجل';
  @override
  String get statistics => 'الإحصائيات';
  @override
  String get map => 'الخريطة';
  @override
  String get language => 'اللغة';
  @override
  String get campus => 'الحرم الجامعي بالناظور';
  @override
  String get searchHint => 'ابحث عن خط أو محطة';
  @override
  String get loadDataError => 'خطأ أثناء تحميل البيانات';
  @override
  String get loadError => 'خطأ أثناء التحميل';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get busLines => 'خطوط الحافلات';
  @override
  String get noResult => 'لا توجد نتيجة لهذا البحث';
  @override
  String get latestReports => 'آخر البلاغات';
  @override
  String get seeAll => 'عرض الكل';
  @override
  String get noRecentReport => 'لا يوجد بلاغ حديث';
  @override
  String get unknownStop => 'محطة غير معروفة';
  @override
  String get favoriteError => 'تعذر تعديل المفضلة.';
  @override
  String get addFavorite => 'إضافة إلى المفضلة';
  @override
  String get removeFavorite => 'إزالة من المفضلة';
  @override
  String stopCount(int n) => Intl.plural(
    n,
    one: 'محطة واحدة',
    two: 'محطتان',
    few: '$n محطات',
    many: '$n محطة',
    other: '$n محطة',
    locale: 'ar',
  );

  @override
  String lineTitle(String code) => 'الخط $code';
  @override
  String get noStops => 'لا توجد محطات في هذا الخط';
  @override
  String get passed => 'تم المرور';
  @override
  String get seenHere => 'الحافلة هنا';
  @override
  String eta(String time) => 'الوصول $time';
  @override
  String minutesFromPrevious(int minutes) => '+$minutes د من المحطة السابقة';
  @override
  String get noRecentReportLine => 'لا يوجد بلاغ حديث لهذا الخط';
  @override
  String get beFirst => 'كن أول من يبلّغ عن الحافلة!';
  @override
  String get live => 'مباشر';
  @override
  String busSeenAt(String stop) => 'شوهدت الحافلة في $stop';
  @override
  String get atTerminus => 'الحافلة في المحطة النهائية.';
  @override
  String nextStop(String stop) => 'المحطة التالية: $stop';
  @override
  String get brokenWarning => '⚠ الحافلة معطلة: الأوقات المعروضة تقريبية.';

  @override
  String get today => 'اليوم';
  @override
  String get yesterday => 'أمس';
  @override
  String get all => 'الكل';
  @override
  String get emptyHistory => 'لا يوجد أي بلاغ في السجل';
  @override
  String get emptyFilter => 'لا يوجد بلاغ بهذه الحالة';
  @override
  String reportCount(int n) => Intl.plural(
    n,
    zero: 'لا توجد بلاغات',
    one: 'بلاغ واحد',
    two: 'بلاغان',
    few: '$n بلاغات',
    many: '$n بلاغًا',
    other: '$n بلاغ',
    locale: 'ar',
  );
  @override
  String reportNoun(int n) => Intl.plural(
    n,
    one: 'بلاغ',
    two: 'بلاغان',
    few: 'بلاغات',
    many: 'بلاغًا',
    other: 'بلاغ',
    locale: 'ar',
  );
  @override
  String get statesBreakdown => 'توزيع الحالات';
  @override
  String get allReports => 'جميع البلاغات المسجلة';
  @override
  String get noReportYet => 'لا يوجد أي بلاغ حاليا';

  @override
  String get newReport => 'بلاغ جديد';
  @override
  String get linesError => 'تعذر تحميل الخطوط.';
  @override
  String get stopsError => 'تعذر تحميل المحطات.';
  @override
  String get reportSaved => 'تم تسجيل البلاغ. شكرا!';
  @override
  String get saveError => 'فشل التسجيل. المرجو إعادة المحاولة.';
  @override
  String get formIntro =>
      'فين وصلت الحافلة؟ ساعد باقي الطلبة بمشاركة حالتها في الوقت الحقيقي.';
  @override
  String get line => 'الخط';
  @override
  String get stop => 'المحطة';
  @override
  String get chooseLineFirst => 'اختر الخط أولا';
  @override
  String get loading => 'جار التحميل…';
  @override
  String get chooseLine => 'اختر خطا';
  @override
  String get chooseStop => 'اختر محطة';
  @override
  String get busState => 'حالة الحافلة';
  @override
  String get chooseState => 'اختر الحالة';
  @override
  String get crowd => 'الازدحام';
  @override
  String get chooseCrowd => 'اختر درجة الازدحام';
  @override
  String retryIn(String time) => 'أعد المحاولة بعد $time';
  @override
  String get send => 'إرسال البلاغ';

  @override
  String get mapKeyMissingTitle => 'يجب إضافة مفتاح Google Maps';
  @override
  String get mapKeyMissingText =>
      'ستظهر الخريطة هنا بمجرد إضافة المفتاح (انظر ملف README). '
      'في انتظار ذلك، يمكن فتح المحطات في تطبيق Google Maps.';
  @override
  String get openRoute => 'عرض المسار في Google Maps';
  @override
  String get openStop => 'فتح في Google Maps';
  @override
  String get approximatePosition => 'موقع تقريبي';
  @override
  String get positionToComplete => 'البحث بالاسم';
  @override
  String get mapOpenError => 'تعذر فتح Google Maps.';

  @override
  String status(String code) => switch (code.toUpperCase()) {
    'PASSAGE' => 'مرور',
    'RETARD' => 'تأخر',
    'COMPLET' => 'ممتلئة',
    'PANNE' => 'عطب',
    _ => code,
  };
  @override
  String statusChip(String code) => status(code);
  @override
  String crowdLabel(int level) => switch (level) {
    1 => 'ضعيف',
    2 => 'متوسط',
    3 => 'مرتفع',
    _ => '?',
  };
  @override
  String get justNow => 'الآن';
  @override
  String minutesAgo(int n) => 'منذ $n د';
  @override
  String hoursAgo(int n) => 'منذ $n س';
  @override
  String daysAgo(int n) => 'منذ $n ي';

  /// Noms français de la base -> arabe. Un nom absent reste en français.
  static const Map<String, String> _places = {
    'Gare Nador Ville': 'محطة الناظور المدينة',
    'Gare': 'المحطة',
    'Centre-Ville': 'وسط المدينة',
    'Bd Mohammed V': 'شارع محمد الخامس',
    'Hôpital Hassani': 'مستشفى الحسني',
    'EST Nador': 'المدرسة العليا للتكنولوجيا',
    'Selouane Centre': 'سلوان المركز',
    'Selouane': 'سلوان',
    'Bouarg': 'بوعرك',
    'Ihaddaden': 'إحدادن',
    'FPN Nador': 'الكلية متعددة التخصصات',
    'FPN': 'الكلية متعددة التخصصات',
    'Cité Universitaire': 'الحي الجامعي',
    'Beni Ensar': 'بني أنصار',
    'Port de Nador': 'ميناء الناظور',
    'Corniche Marchica': 'كورنيش مارتشيكا',
    'Corniche': 'الكورنيش',
    'Lâari Cheikh': 'لعري الشيخ',
    'Hay Al Matar': 'حي المطار',
    'Ouled Mimoun': 'أولاد ميمون',
  };

  @override
  String stopName(String french) => _places[french] ?? french;

  /// "Ligne 1 : Gare — Centre-Ville" -> "الخط 1 : المحطة — وسط المدينة".
  @override
  String lineName(String french) {
    final match = RegExp(r'^Ligne\s+(\w+)\s*:\s*(.+)$').firstMatch(french);
    if (match == null) return french;
    final places = match.group(2)!.split(' — ').map(stopName).join(' — ');
    return '${lineTitle(match.group(1)!)} : $places';
  }
}

class _Delegate extends LocalizationsDelegate<AppStrings> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'fr' || locale.languageCode == 'ar';

  @override
  Future<AppStrings> load(Locale locale) => SynchronousFuture(
    locale.languageCode == 'ar' ? const ArStrings() : const FrStrings(),
  );

  @override
  bool shouldReload(_Delegate old) => false;
}

extension AppStringsContext on BuildContext {
  /// Textes dans la langue choisie (français si rien n'est configuré).
  AppStrings get tr =>
      Localizations.of<AppStrings>(this, AppStrings) ?? const FrStrings();
}
