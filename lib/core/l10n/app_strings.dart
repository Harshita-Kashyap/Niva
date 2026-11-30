import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/material.dart';

/// Lightweight translations (English + Hindi). Widgets call `context.tr('key')`,
/// which depends on [Localizations], so the whole UI updates when the language changes.
/// Sentences generated inside the domain layer (e.g. "Last done 3 days ago") are
/// still English — Hindi is marked beta for that reason.
class AppStrings {
  AppStrings(this.locale);
  final Locale locale;

  static const supported = [Locale('en'), Locale('hi')];
  static const delegate = _AppStringsDelegate();

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings) ?? AppStrings(const Locale('en'));

  bool get isHindi => locale.languageCode == 'hi';

  /// Falls back to English, then to the key itself — never throws.
  String get(String key) {
    final e = _t[key];
    if (e == null) return key;
    return isHindi ? e.$2 : e.$1;
  }

  static const _t = <String, (String, String)>{
    'nav_home': ('Home', 'होम'),
    'nav_care': ('Care', 'देखभाल'),
    'nav_rhythm': ('Rhythm', 'चक्र'),
    'nav_insights': ('Insights', 'अंतर्दृष्टि'),
    'nav_me': ('Me', 'मैं'),
    'greet_morning': ('Good morning 🌤', 'सुप्रभात 🌤'),
    'greet_afternoon': ('Good afternoon ☀️', 'नमस्ते ☀️'),
    'greet_evening': ('Good evening 🌙', 'शुभ संध्या 🌙'),
    'right_now': ('Right now', 'अभी'),
    'also_today': ('Also today', 'आज और भी'),
    'also_due': ('Also due', 'और बाकी'),
    'your_plan': ('Your plan', 'आपकी योजना'),
    'done_today': ('Done today', 'आज पूरा हुआ'),
    'next7': ('Next 7 days', 'अगले 7 दिन'),
    'log_something': ('Log something', 'कुछ दर्ज करें'),
    'what_should': ('What should I do?', 'मुझे क्या करना चाहिए?'),
    'done': ('Done', 'हो गया'),
    'edit': ('Edit', 'बदलें'),
    'resume_now': ('Resume now', 'अभी शुरू करें'),
    'vacation_mode': ('Vacation mode', 'छुट्टी मोड'),
    'how_was_today': ('How was today?', 'आज का दिन कैसा रहा?'),
    'care_title': ('Care', 'देखभाल'),
    'rhythm_title': ('Rhythm', 'चक्र'),
    'insights_title': ('Insights', 'अंतर्दृष्टि'),
    'me_title': ('Me', 'मैं'),
    'add_routine': ('Add routine', 'रूटीन जोड़ें'),
    'new_routine': ('New routine', 'नया रूटीन'),
    'edit_routine': ('Edit routine', 'रूटीन बदलें'),
    'save': ('Save', 'सहेजें'),
    'cancel': ('Cancel', 'रद्द करें'),
    'keep': ('Keep', 'रहने दें'),
    'delete': ('Delete', 'हटाएँ'),
    'add_last_period': ('Add last period', 'पिछला पीरियड जोड़ें'),
    'add_period': ('Add period', 'पीरियड जोड़ें'),
    'period_history': ('PERIOD HISTORY', 'पीरियड इतिहास'),
    'your_cycle': ('YOUR CYCLE', 'आपका चक्र'),
    'period_started': ('Period started today', 'आज पीरियड शुरू हुआ'),
    'period_ended': ('Period ended today', 'आज पीरियड खत्म हुआ'),
    'sec_personalise': ('PERSONALISE', 'अपने अनुसार'),
    'sec_calm': ('CALM CONTROLS', 'शांत नियंत्रण'),
    'sec_privacy': ('PRIVACY', 'गोपनीयता'),
    'sec_appearance': ('APPEARANCE', 'रूप-रंग'),
    'sec_data': ('YOUR DATA', 'आपका डेटा'),
    'sec_about': ('ABOUT', 'जानकारी'),
    'your_name': ('Your name', 'आपका नाम'),
    'cycle_settings': ('Cycle settings', 'चक्र सेटिंग'),
    'products': ('Products', 'उत्पाद'),
    'language': ('Language', 'भाषा'),
    'gentle_day': ('Gentle day', 'नरम दिन'),
    'quiet_hours': ('Quiet hours', 'शांत घंटे'),
    'app_lock': ('App lock', 'ऐप लॉक'),
    'private_notifs': ('Private notifications', 'निजी सूचनाएँ'),
    'do_with_me': ('Do it with me', 'मेरे साथ करें'),
    'tiny_version': ('Did a tiny version', 'छोटा रूप किया'),
    'log_other_day': ('Log for another day…', 'किसी और दिन के लिए दर्ज करें…'),
    'remind_tomorrow': ('Remind me tomorrow', 'कल याद दिलाएँ'),
    'skip_today': ('Skip today', 'आज छोड़ें'),
    'undo_skip': ('Undo skip', 'छोड़ना वापस लें'),
    'bring_back': ('Bring it back today', 'आज वापस लाएँ'),
    'pause': ('Pause', 'रोकें'),
    'resume': ('Resume', 'फिर शुरू करें'),
    'delete_routine': ('Delete routine', 'रूटीन हटाएँ'),
    'your_week': ('YOUR WEEK', 'आपका सप्ताह'),
    'mood_care': ('MOOD & CARE', 'मन और देखभाल'),
    'patterns': ('PATTERNS IN YOUR NOTES', 'आपके नोट्स के पैटर्न'),
    'what_did_you_do': ('What did you do?', 'आपने क्या किया?'),
    'this_week_focus': ('THIS WEEK\'S FOCUS', 'इस सप्ताह का फोकस'),
    'whats_matters': ('What matters this week?', 'इस सप्ताह क्या ज़रूरी है?'),
    'checked_in': ('Checked in. Thanks for noticing.', 'दर्ज हो गया। ध्यान देने के लिए धन्यवाद।'),
    'change': ('Change', 'बदलें'),
    'unlock': ('Unlock', 'खोलें'),
    'locked': ('Niva is locked', 'निवा लॉक है'),
  };

  static int get keyCount => _t.length;
  static Iterable<String> get keys => _t.keys;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => const ['en', 'hi'].contains(locale.languageCode);

  @override
  // Synchronous so the very first frame is already in the right language.
  Future<AppStrings> load(Locale locale) => SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}

extension TranslateX on BuildContext {
  String tr(String key) => AppStrings.of(this).get(key);
}
