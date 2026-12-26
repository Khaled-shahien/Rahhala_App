// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'رحّالة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonError => 'خطأ';

  @override
  String get commonUnknownError => 'خطأ غير معروف';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonLogin => 'تسجيل الدخول';

  @override
  String get commonTryAgain => 'أعد المحاولة';

  @override
  String get routerPageNotFound => 'الصفحة غير موجودة';

  @override
  String get routerGoHome => 'العودة إلى الرئيسية';

  @override
  String get splashSubtitle => 'رفيق سفرك';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingStart => 'ابدأ';

  @override
  String get onboardingTitle1 => 'اكتشف أماكن مذهلة';

  @override
  String get onboardingDesc1 => 'من النيل إلى الصحراء، رحلتك تبدأ من هنا.';

  @override
  String get onboardingTitle2 => 'صمّم رحلتك';

  @override
  String get onboardingDesc2 =>
      'اعثر على الأماكن والتجارب التي تناسبك، يومًا بيوم.';

  @override
  String get onboardingTitle3 => 'جاهز للاستكشاف؟';

  @override
  String get onboardingDesc3 => 'خطتك تبقى على هاتفك، حتى دون إنترنت.';

  @override
  String get authWelcomeBackTitle => 'مرحبًا بعودتك';

  @override
  String get authWelcomeBackSubtitle =>
      'سجّل الدخول لتجد رحلاتك وأماكنك المفضلة.';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authLoggingIn => 'جارٍ الدخول...';

  @override
  String get authLogIn => 'تسجيل الدخول';

  @override
  String authWelcomeBackUser(Object name) {
    return 'مرحبًا بعودتك، $name!';
  }

  @override
  String get authCreateAccountTitle => 'إنشاء حساب';

  @override
  String get authCreateAccountSubtitle =>
      'تبقى رحلاتك وأماكنك المفضلة معك على كل هاتف.';

  @override
  String get authFullNameLabel => 'الاسم الكامل';

  @override
  String get authPhoneLabel => 'رقم الهاتف';

  @override
  String get authConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get authCountryLabel => 'الدولة';

  @override
  String get authCountryHint => 'اختر دولتك';

  @override
  String get authCreatingAccount => 'جارٍ إنشاء الحساب...';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authAlreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get authWelcomeSlogan => 'لكل مكان حكاية، فابدأ حكايتك اليوم.';

  @override
  String get authDontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get authForgotPasswordTitle => 'نسيت كلمة المرور؟';

  @override
  String get authForgotPasswordDesc =>
      'أدخل بريدك الإلكتروني، وسنرسل لك رمزًا لاختيار كلمة مرور جديدة.';

  @override
  String get authSendingCode => 'جارٍ الإرسال...';

  @override
  String get authSendCode => 'إرسال الرمز';

  @override
  String get authVerifyCodeTitle => 'أدخل الرمز';

  @override
  String get authVerified => 'الرمز صحيح';

  @override
  String get authEnterOtp => 'أدخل الرمز المكوّن من 6 أرقام.';

  @override
  String get authContinue => 'متابعة';

  @override
  String get authResetPasswordTitle => 'كلمة مرور جديدة';

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authConfirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get authResetting => 'جارٍ الحفظ...';

  @override
  String get authResetPassword => 'حفظ كلمة المرور الجديدة';

  @override
  String get authUpdating => 'جارٍ الحفظ...';

  @override
  String get authNewPasswordMustDiffer =>
      'اختر كلمة مرور لم تستخدمها هنا من قبل.';

  @override
  String get authCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get authPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get passwordRule8Chars => '8 أحرف أو أكثر';

  @override
  String get passwordRuleUppercase => 'حرف إنجليزي كبير (A إلى Z)';

  @override
  String get passwordRuleLowercase => 'حرف إنجليزي صغير (a إلى z)';

  @override
  String get passwordRuleNumber => 'رقم';

  @override
  String get passwordRuleSpecial => 'رمز مثل ! أو @';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profilePreferences => 'التفضيلات';

  @override
  String get profileEdit => 'تعديل بياناتي';

  @override
  String get profileChangePassword => 'تغيير كلمة المرور';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileAppearance => 'المظهر';

  @override
  String get profileLogout => 'تسجيل الخروج';

  @override
  String get profileDeleteAccount => 'حذف الحساب';

  @override
  String get profileDeleteAccountConfirm => 'هل تريد حذف حسابك نهائيًا؟';

  @override
  String get profileLogoutConfirm => 'هل تريد تسجيل الخروج؟';

  @override
  String get profileDeleteAction => 'حذف';

  @override
  String get profileLogoutAction => 'خروج';

  @override
  String get homeWelcomeGuest => 'أهلًا بك!';

  @override
  String homeWelcomeUser(Object name) {
    return 'أهلًا، $name!';
  }

  @override
  String get navHome => 'استكشف';

  @override
  String get navProfile => 'حسابي';

  @override
  String get tripTypeCustom => 'رحلة داخل مصر';

  @override
  String get tripTypeCustomDesc => 'اختر المكان وعدد الأيام.';

  @override
  String get tripTypeGeneral => 'رحلة إلى أي بلد';

  @override
  String get tripTypeGeneralDesc =>
      'اختر البلد والميزانية وما تحبه، ويكتب الذكاء الاصطناعي الخطة.';

  @override
  String get chatbotName => 'أنيس';

  @override
  String get chatbotWelcome => 'أنا أنيس، مساعدك في السفر';

  @override
  String get chatbotHelp => 'اسألني أي شيء عن رحلتك القادمة.';

  @override
  String get chatbotSuggestion1 => 'خطط لي برنامج 5 أيام في القاهرة';

  @override
  String get chatbotSuggestion2 => 'خطط لي جولة ثقافية في الأقصر';

  @override
  String get chatbotSuggestion3 => 'ما أفضل الشواطئ القريبة من الغردقة؟';

  @override
  String get chatbotClearTitle => 'حذف هذه المحادثة؟';

  @override
  String get chatbotClearMessage =>
      'ستُحذف كل الرسائل، ولا يمكن التراجع عن ذلك.';

  @override
  String get chatbotTypeMessage => 'اكتب رسالتك';

  @override
  String get nearbyTitle => 'أماكن قريبة';

  @override
  String get nearbyGettingLocation => 'جارٍ تحديد موقعك...';

  @override
  String get nearbyFindingPlaces => 'جارٍ البحث عن أماكن حولك...';

  @override
  String get nearbyPermissionTitle => 'ماذا يوجد حولك؟';

  @override
  String get nearbyPermissionDesc =>
      'يحتاج رحّالة إلى موقعك ليعرض المقاهي والمطاعم والمعالم القريبة.';

  @override
  String get nearbyAllowAccess => 'السماح بالموقع';

  @override
  String get nearbyLoginRequired => 'سجّل الدخول لترى ما حولك';

  @override
  String get nearbyLoginMessage => 'الأماكن القريبة تحتاج إلى حساب.';

  @override
  String get nearbyPermDenied => 'لا يستطيع رحّالة استخدام موقعك';

  @override
  String get nearbyPermPermanentDenied =>
      'اسمح بالموقع لرحّالة من إعدادات الهاتف ثم عد إلى هنا.';

  @override
  String nearbyPlacesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكان قريب',
      many: '$count مكانًا قريبًا',
      few: '$count أماكن قريبة',
      two: 'مكانان قريبان',
      one: 'مكان واحد قريب',
      zero: 'لا أماكن قريبة',
    );
    return '$_temp0';
  }

  @override
  String get nearbyNoPlaces => 'لا توجد أماكن من هذا النوع حولك';

  @override
  String get nearbyCategoryAll => 'الكل';

  @override
  String get tripHistoryTitle => 'الرحلات المخططة';

  @override
  String get tripHistoryNoPlans => 'لا توجد رحلات بعد';

  @override
  String get tripHistoryNoPlansDesc =>
      'اختر إحدى الطريقتين بالأعلى. تبقى الخطة على هذا الهاتف، حتى دون إنترنت.';

  @override
  String tripHistoryDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String tripHistoryCreated(String timeAgo) {
    return 'خُططت $timeAgo';
  }

  @override
  String get tripInfoWhereToGo => 'إلى أين تريد الذهاب؟';

  @override
  String get tripInfoSelectCountry => 'اختر دولة';

  @override
  String get tripInfoWhenToGo => 'في أي فصل؟';

  @override
  String get tripBudgetTitle => 'ما ميزانيتك؟';

  @override
  String get tripBudgetLess5000 => 'أقل من 5,000 جنيه';

  @override
  String get tripBudgetFrom5kTo10k => 'من 5,000 إلى 10,000 جنيه';

  @override
  String get tripBudgetFrom10kTo15k => 'من 10,000 إلى 15,000 جنيه';

  @override
  String get tripBudgetFrom15kTo20k => 'من 15,000 إلى 20,000 جنيه';

  @override
  String get tripBudgetMoreThan20k => 'أكثر من 20,000 جنيه';

  @override
  String get tripInterestsTitle => 'ماذا تحب؟';

  @override
  String get tripInterestNature => 'الطبيعة';

  @override
  String get tripInterestAdventure => 'المغامرة';

  @override
  String get tripInterestRelaxation => 'الاسترخاء';

  @override
  String get tripInterestHistorical => 'أماكن تاريخية';

  @override
  String get tripInterestMorning => 'أنشطة صباحية';

  @override
  String get tripInterestNight => 'أنشطة ليلية';

  @override
  String get tripInterestShopping => 'التسوق';

  @override
  String get tripInterestHiddenGems => 'أماكن غير معروفة';

  @override
  String get commonNext => 'التالي';

  @override
  String get customTripWhereToGo => 'إلى أين تريد الذهاب؟';

  @override
  String get customTripSelectGovernorate => 'اختر محافظة';

  @override
  String get customTripHowManyDays => 'كم عدد الأيام؟';

  @override
  String get editProfileTitle => 'تعديل بياناتي';

  @override
  String get editProfileFullName => 'الاسم الكامل';

  @override
  String get editProfileEmail => 'البريد الإلكتروني';

  @override
  String get editProfileBirthDate => 'تاريخ الميلاد';

  @override
  String get editProfileBirthDateHint => 'اختر التاريخ';

  @override
  String get editProfileGender => 'الجنس';

  @override
  String get editProfileGenderHint => 'اختر';

  @override
  String get editProfileGenderMale => 'ذكر';

  @override
  String get editProfileGenderFemale => 'أنثى';

  @override
  String get editProfileGenderOther => 'آخر';

  @override
  String get editProfilePhone => 'رقم الهاتف';

  @override
  String get editProfileCountry => 'الدولة';

  @override
  String get editProfileCountryHint => 'اختر دولتك';

  @override
  String get editProfileSearchCountry => 'ابحث عن دولة';

  @override
  String get editProfileSaveChanges => 'حفظ التغييرات';

  @override
  String get editProfileSaving => 'جارٍ الحفظ...';

  @override
  String get editProfileChooseGallery => 'اختر من المعرض';

  @override
  String get editProfileTakePhoto => 'التقط صورة';

  @override
  String get editProfileSaved => 'تم الحفظ';

  @override
  String get editProfileUpdated => 'تم التحديث';

  @override
  String get favouritesTitle => 'المفضلة';

  @override
  String get favouritesSubtitle => 'الأماكن التي تريد أن تتذكرها';

  @override
  String get favouritesEmpty => 'لا توجد مفضلات بعد';

  @override
  String favouritesSavedOn(Object date) {
    return 'أُضيف في $date';
  }

  @override
  String get homeLoadingMorePlaces => 'جارٍ تحميل المزيد من الأماكن...';

  @override
  String get homeNoPlaces => 'لا توجد أماكن الآن';

  @override
  String get homeLoadMoreError =>
      'تعذر تحميل المزيد من الأماكن. حاول مرة أخرى.';

  @override
  String get homeFavouriteError => 'تعذر تحديث المفضلة. حاول مرة أخرى.';

  @override
  String get reviewSubmitTitle => 'ما رأيك في المكان؟';

  @override
  String get reviewHint => 'ماذا يفيد غيرك أن يعرف؟';

  @override
  String get reviewUpdateHint => 'ماذا يفيد غيرك أن يعرف؟';

  @override
  String get reviewEditTitle => 'تعديل تقييمك';

  @override
  String get reviewUpdate => 'حفظ';

  @override
  String get reviewSelectRating => 'اختر عدد النجوم أولًا.';

  @override
  String get reviewEnterComment => 'اكتب بضع كلمات.';

  @override
  String get reviewSubmit => 'إرسال';

  @override
  String get reviewDeleteTitle => 'حذف تقييمك؟';

  @override
  String get reviewDeleteMessage => 'لا يمكن التراجع عن ذلك.';

  @override
  String get reviewEditTooltip => 'تعديل التقييم';

  @override
  String get reviewDeleteTooltip => 'حذف التقييم';

  @override
  String get imageSearchHint => 'ابحث بصورة';

  @override
  String get imageSearchSearching => 'جارٍ البحث...';

  @override
  String get imageSearchMatchingPlaces => 'أماكن مشابهة';

  @override
  String get imageSearchNoMatches => 'لا توجد أماكن مشابهة';

  @override
  String get imageSearchTryAnotherImage => 'جرّب صورة أخرى';

  @override
  String get tripLoadingSubtitle => 'نخطط رحلتك';

  @override
  String get tripLoadingPreference => 'نقرأ إجاباتك...';

  @override
  String get tripLoadingHiddenGems => 'نبحث عن أماكن مميزة...';

  @override
  String get tripLoadingItinerary => 'نرتب الأيام...';

  @override
  String get tripLoadingExperiences => 'نضيف المواعيد والتكاليف...';

  @override
  String get tripLoadingAlmostReady => 'أوشكنا على الانتهاء...';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.';

  @override
  String get errorTimeout => 'استغرق الأمر وقتًا طويلًا. حاول مرة أخرى.';

  @override
  String get errorSessionExpired => 'سجّل الدخول مرة أخرى للمتابعة.';

  @override
  String get errorForbidden => 'حسابك لا يسمح بهذا الإجراء.';

  @override
  String get errorNotFound => 'هذا لم يعد متاحًا.';

  @override
  String get errorServer => 'حدث خطأ من جانبنا. حاول مرة أخرى لاحقًا.';

  @override
  String get errorParsing => 'تعذرت قراءة الرد. حاول مرة أخرى.';

  @override
  String get errorCancelled => 'تم إلغاء الطلب.';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get errorValidation => 'راجع البيانات التي أدخلتها.';

  @override
  String get errorLoginMissingToken => 'تعذر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get errorSessionSaveFailed =>
      'تعذر حفظ تسجيل الدخول على هذا الهاتف. حاول مرة أخرى.';

  @override
  String get errorImageSearchFailed =>
      'تعذر البحث بهذه الصورة. جرّب صورة أخرى.';

  @override
  String get errorCameraUnavailable => 'تعذر فتح الكاميرا. حاول مرة أخرى.';

  @override
  String get errorGalleryUnavailable => 'تعذر فتح الصور. حاول مرة أخرى.';

  @override
  String get errorProfileLoadFailed => 'تعذر تحميل بياناتك. حاول مرة أخرى.';

  @override
  String get errorProfileSaveFailed => 'تعذر حفظ التغييرات. حاول مرة أخرى.';

  @override
  String get errorPhotoUploadFailed => 'تعذر رفع الصورة. حاول مرة أخرى.';

  @override
  String get errorTripsLoadFailed => 'تعذر تحميل الرحلات.';

  @override
  String get errorTripDetailsLoadFailed => 'تعذر تحميل الرحلة.';

  @override
  String get errorTripRegenerateFailed => 'تعذر إنشاء نسخة أخرى.';

  @override
  String get errorTripSaveFailed => 'تعذر حفظ الرحلة.';

  @override
  String get errorPlaceDetailsLoadFailed => 'تعذر تحميل المكان. حاول مرة أخرى.';

  @override
  String get errorLocationServiceDisabled => 'شغّل خدمة الموقع في هاتفك أولًا.';

  @override
  String get errorLocationUnavailable => 'تعذر تحديد موقعك. حاول مرة أخرى.';

  @override
  String get validationNameRequired => 'أدخل اسمك.';

  @override
  String get validationNameTooShort => 'الاسم 3 أحرف على الأقل.';

  @override
  String get validationEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get validationEmailInvalid => 'البريد الإلكتروني غير مكتمل.';

  @override
  String get validationPhoneRequired => 'أدخل رقم هاتفك.';

  @override
  String get validationPhoneInvalid => 'رقم الهاتف غير مكتمل.';

  @override
  String get validationPasswordTooShort => 'كلمة المرور 8 أحرف على الأقل.';

  @override
  String get validationPasswordUppercase => 'أضف حرفًا إنجليزيًا كبيرًا.';

  @override
  String get validationPasswordLowercase => 'أضف حرفًا إنجليزيًا صغيرًا.';

  @override
  String get validationPasswordNumber => 'أضف رقمًا.';

  @override
  String get validationPasswordSpecial => 'أضف رمزًا مثل ! أو @.';

  @override
  String get validationConfirmPasswordRequired => 'أدخل كلمة المرور مرة أخرى.';

  @override
  String get validationPasswordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get favouritesLoginRequired => 'سجّل الدخول لعرض المفضلة.';

  @override
  String get favouritesRemoved => 'تمت الإزالة من المفضلة.';

  @override
  String get favouritesRemoveFailed => 'تعذرت إزالة هذا المكان. حاول مرة أخرى.';

  @override
  String get reviewSubmitted => 'شكرًا على تقييمك.';

  @override
  String get reviewUpdated => 'تم تعديل تقييمك.';

  @override
  String get reviewDeleted => 'تم حذف تقييمك.';

  @override
  String get reviewLoginRequired => 'سجّل الدخول لكتابة تقييم.';

  @override
  String get reviewUpdateFailed => 'تعذر تعديل التقييم. حاول مرة أخرى.';

  @override
  String get reviewDeleteFailed => 'تعذر حذف التقييم. حاول مرة أخرى.';

  @override
  String get tripNavGpsDisabled => 'شغّل خدمة الموقع في هاتفك أولًا.';

  @override
  String get tripNavPermissionDenied => 'يحتاج الإرشاد إلى معرفة مكانك.';

  @override
  String get tripNavPermissionDeniedForever =>
      'اسمح لرحّالة بمعرفة الموقع من الإعدادات.';

  @override
  String get tripNavLiveUpdatesFailed => 'لا يُحدَّث مكانك في الوقت الحالي.';

  @override
  String get tripNavNoRoute => 'لم نجد طريقًا. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get tripNavLocationUnavailable => 'تعذر تحديد مكانك.';

  @override
  String get tripNavArrived => 'وصلت إلى آخر محطة في هذا اليوم.';

  @override
  String get tripNavNextLegFailed => 'تعذر تحميل الطريق إلى المحطة التالية.';

  @override
  String get tripNavRouteRecalculated => 'هذا طريق جديد.';

  @override
  String get updateRequiredTitle => 'التحديث مطلوب';

  @override
  String get updateRequiredMessage => 'ثبّت الإصدار الجديد من رحّالة للمتابعة.';

  @override
  String get updateNow => 'حدّث الآن';

  @override
  String get maintenanceTitle => 'تحت الصيانة';

  @override
  String get maintenanceMessage => 'نجري بعض التحسينات. عد إلينا قريبًا.';

  @override
  String get a11yNavProfile => 'حسابي';

  @override
  String get a11yOpenAssistant => 'اسأل أنيس، مساعد السفر';

  @override
  String get a11yProfilePhoto => 'الصورة الشخصية';

  @override
  String get tripDetailsSave => 'حفظ في حسابي';

  @override
  String get tripDetailsSaving => 'جارٍ الحفظ...';

  @override
  String get tripDetailsSaved => 'الرحلة محفوظة في حسابك.';

  @override
  String get tripDetailsRegenerateTitle => 'إنشاء نسخة أخرى';

  @override
  String get tripDetailsRegenerateBody =>
      'ستُخطط كل الأيام من جديد. يمكنك استرجاع النسخة الحالية بعد ذلك.';

  @override
  String get tripDetailsRegenerate => 'خطط من جديد';

  @override
  String get tripDetailsRegenerated => 'هذه نسخة أخرى.';

  @override
  String get tripDetailsBudgetTips => 'لتوفير المال';

  @override
  String get tripDetailsTravelTips => 'معلومات مفيدة';

  @override
  String get tripDetailsEmergencyContacts => 'أرقام الطوارئ';

  @override
  String tripDetailsDay(int day) {
    return 'اليوم $day';
  }

  @override
  String tripDetailsTotalCost(String cost) {
    return 'حوالي $cost';
  }

  @override
  String get tripNavFollowRoute => 'اتبع المسار';

  @override
  String tripNavContinueFor(String distance) {
    return '$distance حتى المنعطف التالي';
  }

  @override
  String get tripNavRecenter => 'أظهر مكاني';

  @override
  String get tripNavRerouting => 'نبحث عن طريق جديد...';

  @override
  String get tripNavStart => 'ابدأ الإرشاد';

  @override
  String get tripNavEnd => 'إيقاف الإرشاد';

  @override
  String get tripNavMute => 'إيقاف الصوت';

  @override
  String get tripNavUnmute => 'تشغيل الصوت';

  @override
  String get nearbyOpenNow => 'مفتوح الآن';

  @override
  String get nearbyClosed => 'مغلق';

  @override
  String get nearbyCategoryRestaurant => 'مطاعم';

  @override
  String get nearbyCategoryCafe => 'مقاهٍ';

  @override
  String get nearbyCategoryShopping => 'تسوق';

  @override
  String get nearbyCategoryEmergency => 'طوارئ';

  @override
  String get nearbyCategorySupermarket => 'سوبر ماركت';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get errorTripNotCreated =>
      'تعذر إعداد الخطة هذه المرة. حاول مرة أخرى.';

  @override
  String get tripStillPreparingTitle => 'ما زلنا نجهّز رحلتك';

  @override
  String get tripStillPreparingBody =>
      'ستجد الخطة في تبويب \"رحلاتي\" عندما تجهز.';

  @override
  String get tripReady => 'رحلتك جاهزة';

  @override
  String get tripOpen => 'فتح';

  @override
  String get tripDetailsInAccount => 'محفوظة في حسابك';

  @override
  String get tripHistoryOffline =>
      'هذه الرحلات الموجودة على هاتفك. تعذر الوصول إلى حسابك.';

  @override
  String get tripHistoryOnThisPhone => 'على هذا الهاتف فقط';

  @override
  String get tripHistoryDeleted => 'حُذفت الرحلة';

  @override
  String get tripAnotherPreparing =>
      'إجاباتك محفوظة هنا. ابدأ هذه الرحلة عندما تجهز الرحلة الأخرى.';

  @override
  String get tripDetailsRestorePrevious => 'استرجاع النسخة السابقة';

  @override
  String get appearanceSystem => 'مثل الهاتف';

  @override
  String get appearanceLight => 'فاتح';

  @override
  String get appearanceDark => 'داكن';

  @override
  String get linkOpenFailed => 'لا يوجد تطبيق على هذا الهاتف يمكنه فتح هذا.';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get openInMaps => 'فتح في الخرائط';

  @override
  String dayAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'منذ $days يوم',
      many: 'منذ $days يومًا',
      few: 'منذ $days أيام',
      two: 'منذ يومين',
      one: 'أمس',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String distanceMeters(String meters) {
    return '$meters م';
  }

  @override
  String distanceKilometers(String kilometers) {
    return '$kilometers كم';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get navFavourites => 'المفضلة';

  @override
  String get navNearby => 'حولي';

  @override
  String get navTrips => 'رحلاتي';

  @override
  String get authAccountCreated => 'حسابك جاهز.';

  @override
  String get authCheckingCode => 'جارٍ التحقق من الرمز...';

  @override
  String get authCodeHint =>
      'قد يستغرق وصول الرمز دقيقة. ابحث أيضًا في مجلد الرسائل غير المرغوب فيها.';

  @override
  String get authCodeLabel => 'الرمز المكوّن من 6 أرقام';

  @override
  String authCodeSentTo(String email) {
    return 'أرسلنا رمزًا إلى $email.';
  }

  @override
  String get authContinueAsGuest => 'المتابعة كضيف';

  @override
  String get authLogInOrSignUp => 'تسجيل الدخول أو إنشاء حساب';

  @override
  String get authPasswordChanged => 'تم تغيير كلمة المرور.';

  @override
  String get validationCountryRequired => 'اختر البلد.';

  @override
  String get homeTitle => 'إلى أين رحلتك القادمة؟';

  @override
  String get homeSearchHint => 'ابحث عن مكان أو بلد';

  @override
  String get homeClearSearch => 'مسح البحث';

  @override
  String get homeLoadFailed => 'تعذر تحميل الأماكن.';

  @override
  String get homeNoMatches => 'لا توجد أماكن مطابقة';

  @override
  String get homeNoMatchesHint => 'جرّب كلمة أخرى أو اختر كل البلدان.';

  @override
  String get homeShowAllPlaces => 'عرض كل الأماكن';

  @override
  String homePlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكان',
      many: '$count مكانًا',
      few: '$count أماكن',
      two: 'مكانان',
      one: 'مكان واحد',
      zero: 'لا أماكن',
    );
    return '$_temp0';
  }

  @override
  String get favouritesLoginToSave => 'سجّل الدخول لحفظ أماكنك المفضلة.';

  @override
  String get favouritesGuestTitle => 'احتفظ بالأماكن التي تعجبك';

  @override
  String get favouritesGuestMessage =>
      'مع حساب، تجد أماكنك المفضلة على كل هاتف تستخدمه.';

  @override
  String get favouritesEmptyHint => 'اضغط على القلب في أي مكان لتجده هنا.';

  @override
  String get favouritesExplore => 'استكشف الأماكن';

  @override
  String placeAddFavourite(String name) {
    return 'إضافة $name إلى المفضلة';
  }

  @override
  String placeRemoveFavourite(String name) {
    return 'إزالة $name من المفضلة';
  }

  @override
  String get placeActivities => 'أنشطة';

  @override
  String get placeHotels => 'فنادق';

  @override
  String get placeRestaurants => 'مطاعم';

  @override
  String get placeReviews => 'التقييمات';

  @override
  String get placeNoReviews => 'لا توجد تقييمات بعد. كن أول من يكتب.';

  @override
  String ratingOutOfFive(String rating) {
    return '$rating من 5 نجوم';
  }

  @override
  String ratingGive(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars نجمة',
      many: '$stars نجمة',
      few: '$stars نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String ratingBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا تقييمات',
    );
    return '$_temp0';
  }

  @override
  String get reviewSending => 'جارٍ الإرسال...';

  @override
  String nearbyDirectionsTo(String name) {
    return 'الاتجاهات إلى $name';
  }

  @override
  String get nearbyRefresh => 'البحث مرة أخرى';

  @override
  String get nearbyYouAreHere => 'أنت هنا';

  @override
  String get profileLogoutNote => 'رحلاتك المحفوظة في الحساب تبقى كما هي.';

  @override
  String get profileDeleteAccountNote =>
      'سيُحذف حسابك وكل ما فيه، وكذلك الرحلات الموجودة على هذا الهاتف. لا يمكن التراجع عن ذلك.';

  @override
  String get profileAccountDeleted => 'تم حذف حسابك.';

  @override
  String get profileLicences => 'تراخيص البرمجيات مفتوحة المصدر';

  @override
  String get profileGuestTitle => 'أنت هنا كضيف';

  @override
  String get profileGuestMessage =>
      'سجّل الدخول لحفظ رحلاتك وأماكنك المفضلة في حساب.';

  @override
  String get editProfileChangePhoto => 'تغيير الصورة';

  @override
  String get editProfileDiscardTitle => 'الخروج دون حفظ؟';

  @override
  String get editProfileDiscard => 'خروج';

  @override
  String get chatbotSend => 'إرسال';

  @override
  String get chatbotTyping => 'أنيس يكتب';

  @override
  String get chatbotSuggestion4 => 'رتّب لي جولة أكل محلي في الإسكندرية';

  @override
  String get chatbotSuggestion5 => 'خطط لي عطلة قصيرة بميزانية محدودة';

  @override
  String get chatbotSuggestion6 => 'ما أفضل وقت لزيارة سيوة؟';

  @override
  String get chatbotSuggestion7 => 'اقترح رحلة تناسب الأطفال';

  @override
  String get chatbotSuggestion8 => 'ماذا آخذ معي لرحلة صحراوية؟';

  @override
  String get chatbotSuggestion9 => 'اقترح أماكن هادئة بعيدة عن الزحام';

  @override
  String get tripsTitle => 'رحلاتي';

  @override
  String get tripsSubtitle => 'خطط للرحلة القادمة';

  @override
  String get tripsGuestNote => 'هذه الرحلات على هذا الهاتف فقط.';

  @override
  String tripDelete(String name) {
    return 'حذف الرحلة إلى $name';
  }

  @override
  String tripStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get tripPlanIt => 'خطط رحلتي';

  @override
  String get tripFewerDays => 'يوم أقل';

  @override
  String get tripMoreDays => 'يوم إضافي';

  @override
  String get seasonWinter => 'الشتاء';

  @override
  String get seasonWinterMonths => 'من ديسمبر إلى فبراير';

  @override
  String get seasonSpring => 'الربيع';

  @override
  String get seasonSpringMonths => 'من مارس إلى مايو';

  @override
  String get seasonSummer => 'الصيف';

  @override
  String get seasonSummerMonths => 'من يونيو إلى أغسطس';

  @override
  String get seasonAutumn => 'الخريف';

  @override
  String get seasonAutumnMonths => 'من سبتمبر إلى نوفمبر';

  @override
  String get tripInterestsHint => 'اختر واحدًا أو أكثر.';

  @override
  String get tripLoadingLeaveHint =>
      'قد يستغرق هذا دقيقة. يمكنك مغادرة هذه الصفحة، وسنخبرك عندما تجهز الخطة.';

  @override
  String get tripShare => 'مشاركة الخطة';

  @override
  String tripShareTitle(String destination, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يومًا',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$destination: $_temp0';
  }

  @override
  String get tripMore => 'المزيد';

  @override
  String get tripMakingNewVersion => 'جارٍ إنشاء نسخة أخرى';

  @override
  String get tripLoginToSave => 'سجّل الدخول لحفظها في حساب';

  @override
  String get tripStartDate => 'تاريخ البداية';

  @override
  String get tripChooseStart => 'متى تسافر؟';

  @override
  String get tripChooseStartHint => 'أضف تاريخًا لترى الخطة يومًا بيوم.';

  @override
  String get tripChangeDate => 'تغيير التاريخ';

  @override
  String get tripRemoveDate => 'إزالة التاريخ';

  @override
  String tripDateRange(String first, String last) {
    return '$first – $last';
  }

  @override
  String tripStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'تبدأ بعد $days يوم',
      many: 'تبدأ بعد $days يومًا',
      few: 'تبدأ بعد $days أيام',
      two: 'تبدأ بعد يومين',
      one: 'تبدأ غدًا',
    );
    return '$_temp0';
  }

  @override
  String tripTodayIsDay(int day) {
    return 'اليوم هو اليوم $day';
  }

  @override
  String get tripIsOver => 'انتهت هذه الرحلة';

  @override
  String tripStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محطة',
      many: '$count محطة',
      few: '$count محطات',
      two: 'محطتان',
      one: 'محطة واحدة',
      zero: 'لا محطات',
    );
    return '$_temp0';
  }

  @override
  String tripStopsVisited(int done, int total) {
    return 'زرت $done من $total';
  }

  @override
  String get tripStopVisited => 'زرته';

  @override
  String get tripStopDirections => 'الاتجاهات';

  @override
  String tripTransport(String method, String from, String to) {
    return '$method من $from إلى $to';
  }

  @override
  String get tripOpenRouteMap => 'فتح خريطة هذا اليوم';

  @override
  String get tripCall => 'اتصال';

  @override
  String get packingTitle => 'قائمة الحقيبة';

  @override
  String get packingEmptyHint => 'اكتب ما ستأخذه معك.';

  @override
  String packingProgress(int packed, int total) {
    return 'جهّزت $packed من $total';
  }

  @override
  String get packingDone => 'كل شيء في الحقيبة';

  @override
  String get packingAddLabel => 'ماذا ستأخذ معك؟';

  @override
  String get packingAdd => 'إضافة';

  @override
  String get packingAddAll => 'إضافة الكل';

  @override
  String get packingIdeas => 'أفكار لهذه الرحلة';

  @override
  String packingAlreadyThere(String name) {
    return '$name في القائمة بالفعل.';
  }

  @override
  String packingRemove(String name) {
    return 'إزالة $name';
  }

  @override
  String packingRemoved(String name) {
    return 'أُزيل: $name';
  }

  @override
  String get packingDocuments => 'جواز السفر أو البطاقة';

  @override
  String get packingMoney => 'نقود وبطاقات';

  @override
  String get packingCharger => 'شاحن الهاتف';

  @override
  String get packingPowerBank => 'باور بانك';

  @override
  String get packingMedicines => 'أدوية';

  @override
  String get packingClothes => 'ملابس';

  @override
  String get packingWalkingShoes => 'حذاء مريح للمشي';

  @override
  String get packingToiletries => 'أدوات العناية الشخصية';

  @override
  String get packingJacket => 'سترة ثقيلة';

  @override
  String get packingUmbrella => 'مظلة';

  @override
  String get packingSunscreen => 'واقي شمس';

  @override
  String get packingHat => 'قبعة ونظارة شمس';

  @override
  String get packingSwimwear => 'ملابس سباحة';

  @override
  String get packingBookingCopies => 'نسخ من الحجوزات';

  @override
  String get packingPlugAdapter => 'محوّل كهرباء';

  @override
  String tripNavNextStop(String name) {
    return 'المحطة التالية: $name';
  }

  @override
  String get timeMorning => 'صباحًا';

  @override
  String get timeNoon => 'ظهرًا';

  @override
  String get timeAfternoon => 'بعد الظهر';

  @override
  String get timeEvening => 'مساءً';

  @override
  String get timeNight => 'ليلًا';

  @override
  String get wayWalk => 'سيرًا على الأقدام';

  @override
  String get wayTaxi => 'تاكسي';

  @override
  String get wayCar => 'سيارة';

  @override
  String get wayBus => 'أوتوبيس';

  @override
  String get wayMetro => 'مترو';

  @override
  String get wayTrain => 'قطار';

  @override
  String get wayBoat => 'مركب';

  @override
  String get wayFlight => 'طيران';
}
