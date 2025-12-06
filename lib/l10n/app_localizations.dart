import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const _localizedStrings = {
    'en': {
      'app_tagline': 'AI-Powered Email Management',
      'signin_google': 'Sign in with Google',
      'logout': 'Logout',
      'logging_out': 'Logging out...',
      'change_language': 'Change language',
      'sign_in_failed': 'Sign in failed. Please try again.',
      'get_started': 'Get Started',
      'next': 'Next',
      'landing_title_1': "Your Inbox is a Mess.\nWe'll Clean It Up",
      'landing_desc_1':
          'MailerX helps busy families and professionals manage their emails in seconds, not hours.',
      'landing_title_2': 'Translate Emails Instantly',
      'landing_desc_2':
          'Seamlessly translate any email to any language. Communicate with anyone, anywhere.',
      'landing_title_3': 'Generate Smart Replies',
      'landing_desc_3':
          'Get professional, context-aware email replies drafted for you in one click.',
      'landing_title_4': 'Summarize Long Email Threads',
      'landing_desc_4':
          'Cut through the noise and get concise summaries of long email threads instantly.',
      'search_hint': 'Search by sender...',
      'filter_all': 'All',
      'filter_unread': 'Unread',
      'filter_read': 'Read',
      'no_emails': 'No emails found',
      'unknown_sender': 'Unknown',
      'no_subject': '(No subject)',
      'ai_assistant': 'AI Assistant',
      'ai_prompt': 'What do you want AI to do?',
      'action_summarize': 'Summarize',
      'action_translate': 'Translate',
      'action_translate_summary': 'Translate Summary',
      'action_reply': 'Reply',
      'processing': 'Processing...',
      'summary': 'Summary',
      'translated_summary': 'Translated Summary ({lang})',
      'edit_reply': 'Edit Your Reply',
      'reply_hint': 'Adjust your reply before sending...',
      'cancel': 'Cancel',
      'sending': 'Sending...',
      'send_reply': 'Send Reply',
      'reply_sent': 'Reply sent successfully',
      'failed_to_send': 'Failed to send: {error}',
      'ai_limit': 'AI limit reached. Please upgrade your plan.',
      'ai_failed': 'Failed to run {label}: {error}',
      'subject_label': 'Subject:',
      'change_language_label': 'Language',
      'tools_summary': 'Available tools summary',
      'translation_generations': 'translation generations',
      'reply_generations': 'reply generations',
      'summary_generations': 'summary generations',
      'subscribe_tagline': 'Unlock more features and boost your productivity',
      'subscribe_cta': 'Subscribe',
      'subscription_plan': 'Subscription plan',
      'upgrade_plan': 'Upgrade your plan',
      'upgrading_plan': 'Upgrading to {plan} plan',
      'plan_free': 'Free',
      'plan_standard': 'Standard',
      'plan_premium': 'Premium',
      'feature_reply': '{count} generating automatic reply',
      'feature_translate': '{count} email translating',
      'feature_summary': '{count} email summarizing',
      'remaining_ai_requests': 'AI requests remaining',
      'upgrade_to_continue': 'Limit reached, please upgrade to continue.',
    },
    'fr': {
      'app_tagline': 'Gestion des e-mails par IA',
      'signin_google': 'Se connecter avec Google',
      'logout': 'Se déconnecter',
      'logging_out': 'Déconnexion...',
      'change_language': 'Changer de langue',
      'sign_in_failed': 'La connexion a échoué. Veuillez réessayer.',
      'get_started': 'Commencer',
      'next': 'Suivant',
      'landing_title_1': "Votre boîte est en désordre.\nNous allons la ranger",
      'landing_desc_1':
          'MailerX aide les familles et les pros à gérer leurs e-mails en secondes, pas en heures.',
      'landing_title_2': 'Traduisez vos e-mails instantanément',
      'landing_desc_2':
          'Traduisez n’importe quel e-mail dans n’importe quelle langue. Communiquez partout.',
      'landing_title_3': 'Générez des réponses intelligentes',
      'landing_desc_3':
          'Obtenez des réponses professionnelles et contextualisées en un clic.',
      'landing_title_4': 'Résumez de longs fils de mails',
      'landing_desc_4':
          'Allez à l’essentiel avec des résumés concis de vos longues conversations.',
      'search_hint': 'Rechercher par expéditeur...',
      'filter_all': 'Tous',
      'filter_unread': 'Non lus',
      'filter_read': 'Lus',
      'no_emails': 'Aucun e-mail trouvé',
      'unknown_sender': 'Inconnu',
      'no_subject': '(Sans objet)',
      'ai_assistant': 'Assistant IA',
      'ai_prompt': "Que voulez-vous que l'IA fasse ?",
      'action_summarize': 'Résumer',
      'action_translate': 'Traduire',
      'action_translate_summary': 'Traduire le résumé',
      'action_reply': 'Répondre',
      'processing': 'Traitement...',
      'summary': 'Résumé',
      'translated_summary': 'Résumé traduit ({lang})',
      'edit_reply': 'Modifiez votre réponse',
      'reply_hint': 'Ajustez votre réponse avant envoi...',
      'cancel': 'Annuler',
      'sending': 'Envoi...',
      'send_reply': 'Envoyer la réponse',
      'reply_sent': 'Réponse envoyée avec succès',
      'failed_to_send': "Échec de l'envoi : {error}",
      'ai_limit': 'Limite IA atteinte. Veuillez mettre à niveau votre offre.',
      'ai_failed': 'Échec de {label} : {error}',
      'subject_label': 'Objet :',
      'change_language_label': 'Langue',
      'tools_summary': 'Résumé des outils disponibles',
      'translation_generations': 'générations de traduction',
      'reply_generations': 'générations de réponse',
      'summary_generations': 'générations de résumé',
      'subscribe_tagline':
          'Débloquez plus de fonctionnalités et gagnez en productivité',
      'subscribe_cta': "S'abonner",
      'subscription_plan': "Offre d'abonnement",
      'upgrade_plan': 'Améliorez votre offre',
      'upgrading_plan': 'Passage à l’offre {plan}',
      'plan_free': 'Gratuit',
      'plan_standard': 'Standard',
      'plan_premium': 'Premium',
      'feature_reply': '{count} réponses automatiques',
      'feature_translate': '{count} traductions d’e-mails',
      'feature_summary': '{count} résumés d’e-mails',
      'remaining_ai_requests': 'Requêtes IA restantes',
      'upgrade_to_continue': 'Limite atteinte, mettez à niveau pour continuer.',
    },
    'ar': {
      'app_tagline': 'إدارة البريد بالذكاء الاصطناعي',
      'signin_google': 'تسجيل الدخول عبر جوجل',
      'logout': 'تسجيل الخروج',
      'logging_out': 'جارٍ تسجيل الخروج...',
      'change_language': 'تغيير اللغة',
      'sign_in_failed': 'فشل تسجيل الدخول، حاول مرة أخرى.',
      'get_started': 'ابدأ الآن',
      'next': 'التالي',
      'landing_title_1': 'علبتك فوضى.\nسنعيد ترتيبها',
      'landing_desc_1':
          'MailerX يساعد العائلات والمحترفين على إدارة البريد في ثوانٍ بدل ساعات.',
      'landing_title_2': 'ترجم الرسائل فوراً',
      'landing_desc_2':
          'ترجم أي بريد لأي لغة. تواصل مع الجميع في أي مكان.',
      'landing_title_3': 'أنشئ ردوداً ذكية',
      'landing_desc_3':
          'احصل على ردود احترافية وملائمة للسياق بضغطة واحدة.',
      'landing_title_4': 'لخص سلاسل الرسائل الطويلة',
      'landing_desc_4':
          'تجاوز الضوضاء واحصل على ملخصات مختصرة للسلاسل الطويلة فوراً.',
      'search_hint': 'ابحث حسب المرسل...',
      'filter_all': 'الكل',
      'filter_unread': 'غير مقروء',
      'filter_read': 'مقروء',
      'no_emails': 'لا توجد رسائل',
      'unknown_sender': 'غير معروف',
      'no_subject': '(بدون موضوع)',
      'ai_assistant': 'مساعد الذكاء الاصطناعي',
      'ai_prompt': 'ماذا تريد من الذكاء الاصطناعي أن يفعل؟',
      'action_summarize': 'تلخيص',
      'action_translate': 'ترجمة',
      'action_translate_summary': 'ترجمة الملخص',
      'action_reply': 'رد',
      'processing': 'جاري المعالجة...',
      'summary': 'ملخص',
      'translated_summary': 'ملخص مترجم ({lang})',
      'edit_reply': 'حرر ردك',
      'reply_hint': 'عدّل ردك قبل الإرسال...',
      'cancel': 'إلغاء',
      'sending': 'جارٍ الإرسال...',
      'send_reply': 'إرسال الرد',
      'reply_sent': 'تم إرسال الرد بنجاح',
      'failed_to_send': 'فشل الإرسال: {error}',
      'ai_limit': 'تم بلوغ حد الذكاء الاصطناعي. الرجاء ترقية خطتك.',
      'ai_failed': 'تعذر تنفيذ {label}: {error}',
      'subject_label': 'الموضوع:',
      'change_language_label': 'اللغة',
      'tools_summary': 'ملخص الأدوات المتاحة',
      'translation_generations': 'عمليات ترجمة',
      'reply_generations': 'عمليات رد',
      'summary_generations': 'عمليات تلخيص',
      'subscribe_tagline': 'افتح مزيداً من الميزات وزد إنتاجيتك',
      'subscribe_cta': 'اشترك',
      'subscription_plan': 'خطة الاشتراك',
      'upgrade_plan': 'قم بترقية خطتك',
      'upgrading_plan': 'جارٍ الترقية إلى خطة {plan}',
      'plan_free': 'مجانية',
      'plan_standard': 'قياسية',
      'plan_premium': 'مميزة',
      'feature_reply': '{count} إنشاء ردود تلقائية',
      'feature_translate': '{count} ترجمة رسائل',
      'feature_summary': '{count} تلخيص رسائل',
      'remaining_ai_requests': 'الطلبات المتبقية للذكاء الاصطناعي',
      'upgrade_to_continue': 'تم بلوغ الحد، يرجى الترقية للاستمرار.',
    },
  };

  String _t(String key) {
    final lang = locale.languageCode;
    return _localizedStrings[lang]?[key] ??
        _localizedStrings['en']![key] ??
        key;
  }

  String get appTagline => _t('app_tagline');
  String get signinGoogle => _t('signin_google');
  String get logout => _t('logout');
  String get loggingOut => _t('logging_out');
  String get changeLanguage => _t('change_language');
  String get signInFailed => _t('sign_in_failed');
  String get getStarted => _t('get_started');
  String get next => _t('next');
  List<String> get landingTitles => [
        _t('landing_title_1'),
        _t('landing_title_2'),
        _t('landing_title_3'),
        _t('landing_title_4'),
      ];
  List<String> get landingDescriptions => [
        _t('landing_desc_1'),
        _t('landing_desc_2'),
        _t('landing_desc_3'),
        _t('landing_desc_4'),
      ];
  String get searchHint => _t('search_hint');
  String get filterAll => _t('filter_all');
  String get filterUnread => _t('filter_unread');
  String get filterRead => _t('filter_read');
  String get noEmails => _t('no_emails');
  String get unknownSender => _t('unknown_sender');
  String get noSubject => _t('no_subject');
  String get aiAssistant => _t('ai_assistant');
  String get aiPrompt => _t('ai_prompt');
  String get actionSummarize => _t('action_summarize');
  String get actionTranslate => _t('action_translate');
  String get actionTranslateSummary => _t('action_translate_summary');
  String get actionReply => _t('action_reply');
  String get processing => _t('processing');
  String get summary => _t('summary');
  String translatedSummary(String lang) =>
      _t('translated_summary').replaceAll('{lang}', lang);
  String get editReply => _t('edit_reply');
  String get replyHint => _t('reply_hint');
  String get cancel => _t('cancel');
  String get sending => _t('sending');
  String get sendReply => _t('send_reply');
  String get replySent => _t('reply_sent');
  String failedToSend(String error) =>
      _t('failed_to_send').replaceAll('{error}', error);
  String get aiLimit => _t('ai_limit');
  String aiFailed(String label, String error) => _t('ai_failed')
      .replaceAll('{label}', label)
      .replaceAll('{error}', error);
  String get subjectLabel => _t('subject_label');
  String get changeLanguageLabel => _t('change_language_label');
  String get toolsSummary => _t('tools_summary');
  String get translationGenerations => _t('translation_generations');
  String get replyGenerations => _t('reply_generations');
  String get summaryGenerations => _t('summary_generations');
  String get subscribeTagline => _t('subscribe_tagline');
  String get subscribeCta => _t('subscribe_cta');
  String get subscriptionPlan => _t('subscription_plan');
  String get upgradePlan => _t('upgrade_plan');
  String upgradingPlan(String plan) =>
      _t('upgrading_plan').replaceAll('{plan}', plan);
  String get planFree => _t('plan_free');
  String get planStandard => _t('plan_standard');
  String get planPremium => _t('plan_premium');
  String featureReply(String count) =>
      _t('feature_reply').replaceAll('{count}', count);
  String featureTranslate(String count) =>
      _t('feature_translate').replaceAll('{count}', count);
  String featureSummary(String count) =>
      _t('feature_summary').replaceAll('{count}', count);
  String get remainingAiRequests => _t('remaining_ai_requests');
  String get upgradeToContinue => _t('upgrade_to_continue');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'fr', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
