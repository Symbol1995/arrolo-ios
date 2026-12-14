import 'package:flutter/widgets.dart';

/// UI copy for English, German, and Arabic. Numbers stay Western digits.
class S {
  S(String lang) : lang = supported.contains(lang) ? lang : 'en';

  static const supported = ['en', 'de', 'ar'];
  static const supportedLocales = [Locale('en'), Locale('de'), Locale('ar')];

  final String lang;

  bool get isRtl => lang == 'ar';

  static S of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    return S(code);
  }

  static Set<String> get keys => stringTable['en']!.keys.toSet();

  static String raw(String lang, String key) => stringTable[lang]![key]!;

  String t(String key) => stringTable[lang]?[key] ?? stringTable['en']![key] ?? key;

  String f(String key, List<Object> args) {
    var text = t(key);
    for (var i = 0; i < args.length; i++) {
      text = text.replaceAll('{$i}', args[i].toString());
    }
    return text;
  }

  String get tagline => t('tagline');
  String get levelMap => t('levelMap');
  String get settings => t('settings');
  String level(int n) => f('level', [n]);
  String arrowsLeft(int n) => f('arrowsLeft', [n]);
  String livesLeft(int n) => f('livesLeft', [n]);
  String get undo => t('undo');
  String get hint => t('hint');
  String get restart => t('restart');
  String get next => t('next');
  String get map => t('map');
  String get retry => t('retry');
  String get winTitle => t('winTitle');
  String get winPerfect => t('winPerfect');
  String get winBody => t('winBody');
  String get failTitle => t('failTitle');
  String get failBody => t('failBody');
  String get sound => t('sound');
  String get haptics => t('haptics');
  String get theme => t('theme');
  String get themeSystem => t('themeSystem');
  String get themeLight => t('themeLight');
  String get themeDark => t('themeDark');
  String get language => t('language');
  String get restore => t('restore');
  String get restored => t('restored');
  String get restoreNone => t('restoreNone');
  String get restoreUnavailable => t('restoreUnavailable');
  String get privacy => t('privacy');
  String get privacyPolicy => t('privacyPolicy');
  String get adPrivacy => t('adPrivacy');
  String get removeAds => t('removeAds');
  String get removeAdsBody => t('removeAdsBody');
  String get proOwned => t('proOwned');
  String proPrice(String price) => f('proPrice', [price]);
  String get watchForHint => t('watchForHint');
  String get watchTitle => t('watchTitle');
  String get watchBody => t('watchBody');
  String get notNow => t('notNow');
  String get adUnavailable => t('adUnavailable');
  String get howTo => t('howTo');
  String get howToShort => t('howToShort');
  String get howToTitle => t('howToTitle');
  String get howToBody => t('howToBody');
  String get about => t('about');
  String versionLabel(String version) => f('versionLabel', [version]);
  String get offlineNote => t('offlineNote');
  String get blocked => t('blocked');
  String get languageTitle => t('languageTitle');
  String get languageBody => t('languageBody');
  String get usePhone => t('usePhone');
  String get gotIt => t('gotIt');
  String get settingsGeneral => t('settingsGeneral');
  String get settingsPro => t('settingsPro');
  String get settingsPrivacy => t('settingsPrivacy');
  String get settingsAbout => t('settingsAbout');
  String chapterName(int n) => t('chapter$n');
  String directionName(String key) => t(key);
  String arrowSemantics(String direction, int row, int col) => f('arrowSemantics', [direction, row, col]);
  String get privacyBody => t('privacyBody');
  String get locked => t('locked');
  String get testAdsNote => t('testAdsNote');
  String get clearPrevious => t('clearPrevious');
  String get close => t('close');
  String get unlimitedHints => t('unlimitedHints');
}

const stringTable = <String, Map<String, String>>{
  'en': {
    'tagline': 'Tap away, untangle and relax.',
    'levelMap': 'Level map',
    'settings': 'Settings',
    'level': 'Level {0}',
    'arrowsLeft': '{0} left',
    'livesLeft': '{0} lives left',
    'undo': 'Undo',
    'hint': 'Hint',
    'restart': 'Restart',
    'next': 'Next',
    'map': 'Map',
    'retry': 'Retry',
    'winTitle': 'Cleared',
    'winPerfect': 'Perfect',
    'winBody': 'The board is empty.',
    'failTitle': 'Out of lives',
    'failBody': 'Undo the last tap, or start this level again.',
    'sound': 'Sound',
    'haptics': 'Haptics',
    'theme': 'Theme',
    'themeSystem': 'System',
    'themeLight': 'Light',
    'themeDark': 'Dark',
    'language': 'Language',
    'restore': 'Restore purchases',
    'restored': 'Arrolo Pro is restored.',
    'restoreNone': 'No previous purchase on this Apple ID.',
    'restoreUnavailable': 'The App Store is not reachable right now.',
    'privacy': 'Privacy',
    'privacyPolicy': 'Privacy policy',
    'adPrivacy': 'Ad privacy',
    'removeAds': 'Remove ads',
    'removeAdsBody': 'One purchase. No banners, no breaks between levels, and unlimited hints.',
    'proOwned': 'Arrolo Pro is active.',
    'proPrice': '{0}',
    'watchForHint': 'Watch',
    'watchTitle': 'Unlock a hint',
    'watchBody': 'A short video earns one hint. You can dismiss it.',
    'notNow': 'Not now',
    'adUnavailable': 'No video is ready. Try again in a moment.',
    'howTo': 'How to play',
    'howToShort': 'Tap an arrow. It slides off in the direction it points when the path is clear. A blocked tap costs a life.',
    'howToTitle': 'Slide the arrows out',
    'howToBody':
        'Tap an arrow and it slides off the board in the direction it points, if the path is clear. A blocked tap costs a life. Clear every arrow to finish. Undo takes a move back. You start with a few free hints. Another arrives at the end of each chapter, or you can watch a short video. Arrolo Pro removes ads and includes unlimited hints.',
    'about': 'About',
    'versionLabel': 'Version {0}',
    'offlineNote': 'Play offline. No account.',
    'blocked': 'Blocked',
    'languageTitle': 'Choose a language',
    'languageBody': 'You can change this later in Settings.',
    'usePhone': 'Use iPhone language',
    'gotIt': 'Got it',
    'settingsGeneral': 'Play',
    'settingsPro': 'Arrolo Pro',
    'settingsPrivacy': 'Privacy',
    'settingsAbout': 'About',
    'chapter1': 'First Light',
    'chapter2': 'Soft Turns',
    'chapter3': 'Crossroads',
    'chapter4': 'Quiet Lanes',
    'chapter5': 'Woven Paths',
    'chapter6': 'Deeper Water',
    'chapter7': 'Knot Garden',
    'chapter8': 'Long Arrows',
    'chapter9': 'Still Harbor',
    'chapter10': 'Open Sky',
    'dirUp': 'up',
    'dirRight': 'right',
    'dirDown': 'down',
    'dirLeft': 'left',
    'arrowSemantics': '{0}, row {1}, column {2}',
    'privacyBody':
        'Arrolo is an offline puzzle. There is no account. Your levels, stars, and settings stay on this iPhone.\n\nIf you leave ads on, Google AdMob may use a device identifier and ad interactions to show and measure advertising. You can refuse tracking when iOS asks, change that choice under Ad privacy, or remove ads with a one-time purchase. Arrolo Pro is a non-consumable tied to your Apple ID. Restore it any time from Settings.\n\nArrolo does not sell your progress and does not ask you to sign in.',
    'locked': 'Locked',
    'testAdsNote': 'Test ads are on.',
    'clearPrevious': 'Clear the previous level first.',
    'close': 'Close',
    'unlimitedHints': 'Unlimited hints',
  },
  'de': {
    'tagline': 'Wegtippen, entwirren, entspannen.',
    'levelMap': 'Levelkarte',
    'settings': 'Einstellungen',
    'level': 'Level {0}',
    'arrowsLeft': 'noch {0}',
    'livesLeft': 'noch {0} Versuche',
    'undo': 'Rückgängig',
    'hint': 'Hinweis',
    'restart': 'Neustart',
    'next': 'Weiter',
    'map': 'Karte',
    'retry': 'Nochmal',
    'winTitle': 'Geschafft',
    'winPerfect': 'Makellos',
    'winBody': 'Das Feld ist frei.',
    'failTitle': 'Keine Versuche mehr',
    'failBody': 'Nimm den letzten Tipp zurück oder starte das Level neu.',
    'sound': 'Ton',
    'haptics': 'Haptik',
    'theme': 'Darstellung',
    'themeSystem': 'System',
    'themeLight': 'Hell',
    'themeDark': 'Dunkel',
    'language': 'Sprache',
    'restore': 'Käufe wiederherstellen',
    'restored': 'Arrolo Pro ist wiederhergestellt.',
    'restoreNone': 'Kein früherer Kauf auf diesem Apple-Konto.',
    'restoreUnavailable': 'Der App Store ist gerade nicht erreichbar.',
    'privacy': 'Datenschutz',
    'privacyPolicy': 'Datenschutzerklärung',
    'adPrivacy': 'Werbe-Datenschutz',
    'removeAds': 'Werbung entfernen',
    'removeAdsBody': 'Einmal kaufen. Keine Banner, keine Pausenwerbung, unbegrenzte Hinweise.',
    'proOwned': 'Arrolo Pro ist aktiv.',
    'proPrice': '{0}',
    'watchForHint': 'Ansehen',
    'watchTitle': 'Hinweis freischalten',
    'watchBody': 'Ein kurzes Video bringt einen Hinweis. Du kannst es schließen.',
    'notNow': 'Nicht jetzt',
    'adUnavailable': 'Gerade kein Video bereit. Versuch es gleich noch einmal.',
    'howTo': 'So wird gespielt',
    'howToShort': 'Tippe einen Pfeil an. Er gleitet in Blickrichtung vom Feld, wenn der Weg frei ist. Ein versperrter Tipp kostet ein Leben.',
    'howToTitle': 'Pfeile hinausgleiten lassen',
    'howToBody':
        'Tippe einen Pfeil an. Er gleitet in Blickrichtung vom Feld, wenn der Weg frei ist. Ein versperrter Tipp kostet ein Leben. Räume alle Pfeile ab. Rückgängig nimmt einen Zug zurück. Du startest mit ein paar kostenlosen Hinweisen. Am Ende jedes Kapitels gibt es einen weiteren, oder du siehst ein kurzes Video. Arrolo Pro entfernt die Werbung und schaltet unbegrenzte Hinweise frei.',
    'about': 'Über Arrolo',
    'versionLabel': 'Version {0}',
    'offlineNote': 'Offline spielbar. Kein Konto.',
    'blocked': 'Versperrt',
    'languageTitle': 'Sprache wählen',
    'languageBody': 'Du kannst sie später in den Einstellungen ändern.',
    'usePhone': 'iPhone-Sprache verwenden',
    'gotIt': 'Verstanden',
    'settingsGeneral': 'Spiel',
    'settingsPro': 'Arrolo Pro',
    'settingsPrivacy': 'Datenschutz',
    'settingsAbout': 'Info',
    'chapter1': 'Erstes Licht',
    'chapter2': 'Sanfte Kurven',
    'chapter3': 'Kreuzungen',
    'chapter4': 'Stille Gassen',
    'chapter5': 'Gewebte Pfade',
    'chapter6': 'Tieferes Wasser',
    'chapter7': 'Knotengarten',
    'chapter8': 'Lange Pfeile',
    'chapter9': 'Stiller Hafen',
    'chapter10': 'Offener Himmel',
    'dirUp': 'nach oben',
    'dirRight': 'nach rechts',
    'dirDown': 'nach unten',
    'dirLeft': 'nach links',
    'arrowSemantics': '{0}, Zeile {1}, Spalte {2}',
    'privacyBody':
        'Arrolo ist ein Offline-Puzzle. Es gibt kein Konto. Deine Level, Sterne und Einstellungen bleiben auf diesem iPhone.\n\nWenn Werbung an bleibt, kann Google AdMob eine Gerätekennung und Anzeigen-Interaktionen nutzen, um Werbung zu zeigen und zu messen. Du kannst das Tracking ablehnen, wenn iOS fragt, die Wahl unter Werbe-Datenschutz ändern oder Werbung mit einem Einmalkauf entfernen. Arrolo Pro ist ein nicht verbrauchbarer Kauf, gebunden an deine Apple-ID. Stelle ihn jederzeit in den Einstellungen wieder her.\n\nArrolo verkauft deinen Fortschritt nicht und verlangt keine Anmeldung.',
    'locked': 'Gesperrt',
    'testAdsNote': 'Testanzeigen sind aktiv.',
    'clearPrevious': 'Schließe zuerst das vorherige Level ab.',
    'close': 'Schließen',
    'unlimitedHints': 'Unbegrenzte Hinweise',
  },
  'ar': {
    'tagline': 'المس، فكّ التشابك، واسترخِ.',
    'levelMap': 'خريطة المستويات',
    'settings': 'الإعدادات',
    'level': 'المستوى {0}',
    'arrowsLeft': 'تبقّى {0}',
    'livesLeft': 'تبقّى {0} من المحاولات',
    'undo': 'تراجع',
    'hint': 'تلميح',
    'restart': 'إعادة',
    'next': 'التالي',
    'map': 'الخريطة',
    'retry': 'حاول مجددًا',
    'winTitle': 'أحسنت',
    'winPerfect': 'بلا أخطاء',
    'winBody': 'أصبحت اللوحة فارغة.',
    'failTitle': 'نفدت المحاولات',
    'failBody': 'تراجع عن آخر لمسة، أو أعد هذا المستوى.',
    'sound': 'الصوت',
    'haptics': 'الاهتزاز',
    'theme': 'المظهر',
    'themeSystem': 'النظام',
    'themeLight': 'فاتح',
    'themeDark': 'داكن',
    'language': 'اللغة',
    'restore': 'استعادة المشتريات',
    'restored': 'تمت استعادة أرولو برو.',
    'restoreNone': 'لا يوجد شراء سابق على حساب Apple هذا.',
    'restoreUnavailable': 'متجر التطبيقات غير متاح الآن.',
    'privacy': 'الخصوصية',
    'privacyPolicy': 'سياسة الخصوصية',
    'adPrivacy': 'خصوصية الإعلانات',
    'removeAds': 'إزالة الإعلانات',
    'removeAdsBody': 'شراء مرة واحدة. بلا شريط إعلاني، وبلا فواصل بين المستويات، وتلميحات بلا حد.',
    'proOwned': 'أرولو برو مفعّل.',
    'proPrice': '{0}',
    'watchForHint': 'شاهد',
    'watchTitle': 'افتح تلميحًا',
    'watchBody': 'فيديو قصير يمنحك تلميحًا واحدًا. يمكنك إغلاقه.',
    'notNow': 'ليس الآن',
    'adUnavailable': 'لا يوجد فيديو جاهز. حاول بعد قليل.',
    'howTo': 'طريقة اللعب',
    'howToShort': 'المس السهم لينزلق خارج اللوحة إذا كان الطريق خاليًا. اللمسة المسدودة تكلّفك محاولة.',
    'howToTitle': 'أزح الأسهم إلى الخارج',
    'howToBody':
        'المس السهم لينزلق خارج اللوحة في الاتجاه الذي يشير إليه، إذا كان الطريق خاليًا. اللمسة المسدودة تكلّفك محاولة. أزل كل الأسهم لتنهي المستوى. التراجع يعيد حركة. تبدأ ببعض التلميحات المجانية. يصل تلميح آخر في نهاية كل فصل، أو يمكنك مشاهدة فيديو قصير. أرولو برو يزيل الإعلانات ويمنحك تلميحات بلا حد.',
    'about': 'حول أرولو',
    'versionLabel': 'الإصدار {0}',
    'offlineNote': 'يعمل دون اتصال. بلا حساب.',
    'blocked': 'مسدود',
    'languageTitle': 'اختر لغة',
    'languageBody': 'يمكنك تغييرها لاحقًا من الإعدادات.',
    'usePhone': 'استخدم لغة الآيفون',
    'gotIt': 'حسنًا',
    'settingsGeneral': 'اللعب',
    'settingsPro': 'أرولو برو',
    'settingsPrivacy': 'الخصوصية',
    'settingsAbout': 'حول',
    'chapter1': 'الضوء الأول',
    'chapter2': 'منعطفات هادئة',
    'chapter3': 'مفترقات',
    'chapter4': 'أزقة هادئة',
    'chapter5': 'مسارات منسوجة',
    'chapter6': 'ماء أعمق',
    'chapter7': 'حديقة العقد',
    'chapter8': 'سهام طويلة',
    'chapter9': 'ميناء ساكن',
    'chapter10': 'سماء مفتوحة',
    'dirUp': 'إلى الأعلى',
    'dirRight': 'إلى اليمين',
    'dirDown': 'إلى الأسفل',
    'dirLeft': 'إلى اليسار',
    'arrowSemantics': '{0}، صف {1}، عمود {2}',
    'privacyBody':
        'أرولو لغز يعمل دون اتصال. لا يوجد حساب. تبقى مستوياتك ونجومك وإعداداتك على هذا الآيفون.\n\nإذا أبقيت الإعلانات، قد يستخدم Google AdMob معرّف الجهاز وتفاعلات الإعلان لعرض الإعلانات وقياسها. يمكنك رفض التتبّع عندما يسأل iOS، أو تغيير ذلك من خصوصية الإعلانات، أو إزالة الإعلانات بشراء لمرة واحدة. أرولو برو عملية شراء غير استهلاكية مرتبطة بحساب Apple. يمكنك استعادتها في أي وقت من الإعدادات.\n\nلا يبيع أرولو تقدّمك ولا يطلب منك تسجيل الدخول.',
    'locked': 'مغلق',
    'testAdsNote': 'إعلانات تجريبية مفعّلة.',
    'clearPrevious': 'أنهِ المستوى السابق أولًا.',
    'close': 'إغلاق',
    'unlimitedHints': 'تلميحات بلا حد',
  },
};
