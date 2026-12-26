import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rahhala'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get commonUnknownError;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get commonLogin;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @routerPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get routerPageNotFound;

  /// No description provided for @routerGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to the start page'**
  String get routerGoHome;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your travel companion'**
  String get splashSubtitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onboardingStart;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Discover amazing places'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'From the Nile to the desert, your journey starts here.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Design your trip'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Find the places and experiences that suit you, day by day.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Ready to explore?'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Your plan stays on your phone, also without internet.'**
  String get onboardingDesc3;

  /// No description provided for @authWelcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBackTitle;

  /// No description provided for @authWelcomeBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to find your trips and favourite places.'**
  String get authWelcomeBackSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotPassword;

  /// No description provided for @authLoggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get authLoggingIn;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogIn;

  /// No description provided for @authWelcomeBackUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String authWelcomeBackUser(Object name);

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your trips and favourite places stay with you on every phone.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullNameLabel;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm the password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get authCountryLabel;

  /// No description provided for @authCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Select your country'**
  String get authCountryHint;

  /// No description provided for @authCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating the account...'**
  String get authCreatingAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccount;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authWelcomeSlogan.
  ///
  /// In en, this message translates to:
  /// **'Every place has a story. Start yours today.'**
  String get authWelcomeSlogan;

  /// No description provided for @authDontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authDontHaveAccount;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address. We send you a code to choose a new password.'**
  String get authForgotPasswordDesc;

  /// No description provided for @authSendingCode.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get authSendingCode;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send the code'**
  String get authSendCode;

  /// No description provided for @authVerifyCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get authVerifyCodeTitle;

  /// No description provided for @authVerified.
  ///
  /// In en, this message translates to:
  /// **'Code accepted'**
  String get authVerified;

  /// No description provided for @authEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit code.'**
  String get authEnterOtp;

  /// No description provided for @authContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authResetPasswordTitle;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm the new password'**
  String get authConfirmNewPassword;

  /// No description provided for @authResetting.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get authResetting;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Save the new password'**
  String get authResetPassword;

  /// No description provided for @authUpdating.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get authUpdating;

  /// No description provided for @authNewPasswordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that you have not used here before.'**
  String get authNewPasswordMustDiffer;

  /// No description provided for @authCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get authCurrentPassword;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the password.'**
  String get authPasswordRequired;

  /// No description provided for @passwordRule8Chars.
  ///
  /// In en, this message translates to:
  /// **'8 or more characters'**
  String get passwordRule8Chars;

  /// No description provided for @passwordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter (A to Z)'**
  String get passwordRuleUppercase;

  /// No description provided for @passwordRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter (a to z)'**
  String get passwordRuleLowercase;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'A symbol such as ! or @'**
  String get passwordRuleSpecial;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogout;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your account for good?'**
  String get profileDeleteAccountConfirm;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of your account?'**
  String get profileLogoutConfirm;

  /// No description provided for @profileDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileDeleteAction;

  /// No description provided for @profileLogoutAction.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileLogoutAction;

  /// No description provided for @homeWelcomeGuest.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get homeWelcomeGuest;

  /// No description provided for @homeWelcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String homeWelcomeUser(Object name);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navHome;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @tripTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'A trip inside Egypt'**
  String get tripTypeCustom;

  /// No description provided for @tripTypeCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the place and the number of days.'**
  String get tripTypeCustomDesc;

  /// No description provided for @tripTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'A trip to any country'**
  String get tripTypeGeneral;

  /// No description provided for @tripTypeGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the country, the budget and what you like. AI writes the plan.'**
  String get tripTypeGeneralDesc;

  /// No description provided for @chatbotName.
  ///
  /// In en, this message translates to:
  /// **'ANIS'**
  String get chatbotName;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'I am ANIS, your travel assistant'**
  String get chatbotWelcome;

  /// No description provided for @chatbotHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about your next trip.'**
  String get chatbotHelp;

  /// No description provided for @chatbotSuggestion1.
  ///
  /// In en, this message translates to:
  /// **'Plan 5 days in Cairo'**
  String get chatbotSuggestion1;

  /// No description provided for @chatbotSuggestion2.
  ///
  /// In en, this message translates to:
  /// **'Plan a cultural tour in Luxor'**
  String get chatbotSuggestion2;

  /// No description provided for @chatbotSuggestion3.
  ///
  /// In en, this message translates to:
  /// **'Which beaches near Hurghada are the best?'**
  String get chatbotSuggestion3;

  /// No description provided for @chatbotClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation?'**
  String get chatbotClearTitle;

  /// No description provided for @chatbotClearMessage.
  ///
  /// In en, this message translates to:
  /// **'All messages are deleted. This cannot be undone.'**
  String get chatbotClearMessage;

  /// No description provided for @chatbotTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatbotTypeMessage;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby places'**
  String get nearbyTitle;

  /// No description provided for @nearbyGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Finding out where you are...'**
  String get nearbyGettingLocation;

  /// No description provided for @nearbyFindingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Looking for places around you...'**
  String get nearbyFindingPlaces;

  /// No description provided for @nearbyPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'What is around you?'**
  String get nearbyPermissionTitle;

  /// No description provided for @nearbyPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Rahhala needs your location to show cafes, restaurants and sights nearby.'**
  String get nearbyPermissionDesc;

  /// No description provided for @nearbyAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get nearbyAllowAccess;

  /// No description provided for @nearbyLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Log in to see what is around you'**
  String get nearbyLoginRequired;

  /// No description provided for @nearbyLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'Nearby places need an account.'**
  String get nearbyLoginMessage;

  /// No description provided for @nearbyPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Rahhala may not use your location'**
  String get nearbyPermDenied;

  /// No description provided for @nearbyPermPermanentDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow location for Rahhala in the settings of the phone, then come back.'**
  String get nearbyPermPermanentDenied;

  /// No description provided for @nearbyPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 place nearby} other{{count} places nearby}}'**
  String nearbyPlacesFound(int count);

  /// No description provided for @nearbyNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places of this kind around you'**
  String get nearbyNoPlaces;

  /// No description provided for @nearbyCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get nearbyCategoryAll;

  /// No description provided for @tripHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned trips'**
  String get tripHistoryTitle;

  /// No description provided for @tripHistoryNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripHistoryNoPlans;

  /// No description provided for @tripHistoryNoPlansDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose one of the two ways above. The plan stays on this phone, also without internet.'**
  String get tripHistoryNoPlansDesc;

  /// No description provided for @tripHistoryDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String tripHistoryDaysCount(int count);

  /// No description provided for @tripHistoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Planned {timeAgo}'**
  String tripHistoryCreated(String timeAgo);

  /// No description provided for @tripInfoWhereToGo.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to go?'**
  String get tripInfoWhereToGo;

  /// No description provided for @tripInfoSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select a country'**
  String get tripInfoSelectCountry;

  /// No description provided for @tripInfoWhenToGo.
  ///
  /// In en, this message translates to:
  /// **'In which season?'**
  String get tripInfoWhenToGo;

  /// No description provided for @tripBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your budget?'**
  String get tripBudgetTitle;

  /// No description provided for @tripBudgetLess5000.
  ///
  /// In en, this message translates to:
  /// **'Less than 5,000 EGP'**
  String get tripBudgetLess5000;

  /// No description provided for @tripBudgetFrom5kTo10k.
  ///
  /// In en, this message translates to:
  /// **'5,000 to 10,000 EGP'**
  String get tripBudgetFrom5kTo10k;

  /// No description provided for @tripBudgetFrom10kTo15k.
  ///
  /// In en, this message translates to:
  /// **'10,000 to 15,000 EGP'**
  String get tripBudgetFrom10kTo15k;

  /// No description provided for @tripBudgetFrom15kTo20k.
  ///
  /// In en, this message translates to:
  /// **'15,000 to 20,000 EGP'**
  String get tripBudgetFrom15kTo20k;

  /// No description provided for @tripBudgetMoreThan20k.
  ///
  /// In en, this message translates to:
  /// **'More than 20,000 EGP'**
  String get tripBudgetMoreThan20k;

  /// No description provided for @tripInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you like?'**
  String get tripInterestsTitle;

  /// No description provided for @tripInterestNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get tripInterestNature;

  /// No description provided for @tripInterestAdventure.
  ///
  /// In en, this message translates to:
  /// **'Adventure'**
  String get tripInterestAdventure;

  /// No description provided for @tripInterestRelaxation.
  ///
  /// In en, this message translates to:
  /// **'Relaxation'**
  String get tripInterestRelaxation;

  /// No description provided for @tripInterestHistorical.
  ///
  /// In en, this message translates to:
  /// **'Historical sites'**
  String get tripInterestHistorical;

  /// No description provided for @tripInterestMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning activities'**
  String get tripInterestMorning;

  /// No description provided for @tripInterestNight.
  ///
  /// In en, this message translates to:
  /// **'Night life'**
  String get tripInterestNight;

  /// No description provided for @tripInterestShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get tripInterestShopping;

  /// No description provided for @tripInterestHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get tripInterestHiddenGems;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @customTripWhereToGo.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to go?'**
  String get customTripWhereToGo;

  /// No description provided for @customTripSelectGovernorate.
  ///
  /// In en, this message translates to:
  /// **'Select a governorate'**
  String get customTripSelectGovernorate;

  /// No description provided for @customTripHowManyDays.
  ///
  /// In en, this message translates to:
  /// **'How many days?'**
  String get customTripHowManyDays;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get editProfileFullName;

  /// No description provided for @editProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get editProfileEmail;

  /// No description provided for @editProfileBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get editProfileBirthDate;

  /// No description provided for @editProfileBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get editProfileBirthDateHint;

  /// No description provided for @editProfileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get editProfileGender;

  /// No description provided for @editProfileGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get editProfileGenderHint;

  /// No description provided for @editProfileGenderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get editProfileGenderMale;

  /// No description provided for @editProfileGenderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get editProfileGenderFemale;

  /// No description provided for @editProfileGenderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get editProfileGenderOther;

  /// No description provided for @editProfilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get editProfilePhone;

  /// No description provided for @editProfileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get editProfileCountry;

  /// No description provided for @editProfileCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Select your country'**
  String get editProfileCountryHint;

  /// No description provided for @editProfileSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search for a country'**
  String get editProfileSearchCountry;

  /// No description provided for @editProfileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save the changes'**
  String get editProfileSaveChanges;

  /// No description provided for @editProfileSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get editProfileSaving;

  /// No description provided for @editProfileChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get editProfileChooseGallery;

  /// No description provided for @editProfileTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get editProfileTakePhoto;

  /// No description provided for @editProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get editProfileSaved;

  /// No description provided for @editProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get editProfileUpdated;

  /// No description provided for @favouritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your favourites'**
  String get favouritesTitle;

  /// No description provided for @favouritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The places you want to remember'**
  String get favouritesSubtitle;

  /// No description provided for @favouritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet'**
  String get favouritesEmpty;

  /// No description provided for @favouritesSavedOn.
  ///
  /// In en, this message translates to:
  /// **'Saved on {date}'**
  String favouritesSavedOn(Object date);

  /// No description provided for @homeLoadingMorePlaces.
  ///
  /// In en, this message translates to:
  /// **'Loading more places...'**
  String get homeLoadingMorePlaces;

  /// No description provided for @homeNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places at the moment'**
  String get homeNoPlaces;

  /// No description provided for @homeLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not load more places. Please try again.'**
  String get homeLoadMoreError;

  /// No description provided for @homeFavouriteError.
  ///
  /// In en, this message translates to:
  /// **'Could not update your favourites. Please try again.'**
  String get homeFavouriteError;

  /// No description provided for @reviewSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get reviewSubmitTitle;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'What should others know?'**
  String get reviewHint;

  /// No description provided for @reviewUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'What should others know?'**
  String get reviewUpdateHint;

  /// No description provided for @reviewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get reviewEditTitle;

  /// No description provided for @reviewUpdate.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get reviewUpdate;

  /// No description provided for @reviewSelectRating.
  ///
  /// In en, this message translates to:
  /// **'Choose the number of stars first.'**
  String get reviewSelectRating;

  /// No description provided for @reviewEnterComment.
  ///
  /// In en, this message translates to:
  /// **'Please write a few words.'**
  String get reviewEnterComment;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reviewSubmit;

  /// No description provided for @reviewDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your review?'**
  String get reviewDeleteTitle;

  /// No description provided for @reviewDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get reviewDeleteMessage;

  /// No description provided for @reviewEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get reviewEditTooltip;

  /// No description provided for @reviewDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get reviewDeleteTooltip;

  /// No description provided for @imageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search with a photo'**
  String get imageSearchHint;

  /// No description provided for @imageSearchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get imageSearchSearching;

  /// No description provided for @imageSearchMatchingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Similar places'**
  String get imageSearchMatchingPlaces;

  /// No description provided for @imageSearchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No similar places found'**
  String get imageSearchNoMatches;

  /// No description provided for @imageSearchTryAnotherImage.
  ///
  /// In en, this message translates to:
  /// **'Try another photo'**
  String get imageSearchTryAnotherImage;

  /// No description provided for @tripLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Planning your trip'**
  String get tripLoadingSubtitle;

  /// No description provided for @tripLoadingPreference.
  ///
  /// In en, this message translates to:
  /// **'Reading your answers...'**
  String get tripLoadingPreference;

  /// No description provided for @tripLoadingHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Looking for special places...'**
  String get tripLoadingHiddenGems;

  /// No description provided for @tripLoadingItinerary.
  ///
  /// In en, this message translates to:
  /// **'Putting the days together...'**
  String get tripLoadingItinerary;

  /// No description provided for @tripLoadingExperiences.
  ///
  /// In en, this message translates to:
  /// **'Adding times and costs...'**
  String get tripLoadingExperiences;

  /// No description provided for @tripLoadingAlmostReady.
  ///
  /// In en, this message translates to:
  /// **'Almost ready...'**
  String get tripLoadingAlmostReady;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This took too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Please log in again to continue.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your account may not do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorParsing.
  ///
  /// In en, this message translates to:
  /// **'The answer could not be read. Please try again.'**
  String get errorParsing;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check what you entered.'**
  String get errorValidation;

  /// No description provided for @errorLoginMissingToken.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get errorLoginMissingToken;

  /// No description provided for @errorSessionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The login could not be saved on this phone. Please try again.'**
  String get errorSessionSaveFailed;

  /// No description provided for @errorImageSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not search with this image. Please try another photo.'**
  String get errorImageSearchFailed;

  /// No description provided for @errorCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened. Please try again.'**
  String get errorCameraUnavailable;

  /// No description provided for @errorGalleryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The photos could not be opened. Please try again.'**
  String get errorGalleryUnavailable;

  /// No description provided for @errorProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be loaded. Please try again.'**
  String get errorProfileLoadFailed;

  /// No description provided for @errorProfileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your changes could not be saved. Please try again.'**
  String get errorProfileSaveFailed;

  /// No description provided for @errorPhotoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be uploaded. Please try again.'**
  String get errorPhotoUploadFailed;

  /// No description provided for @errorTripsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your trips could not be loaded.'**
  String get errorTripsLoadFailed;

  /// No description provided for @errorTripDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This trip could not be loaded.'**
  String get errorTripDetailsLoadFailed;

  /// No description provided for @errorTripRegenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Another version could not be made.'**
  String get errorTripRegenerateFailed;

  /// No description provided for @errorTripSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The trip could not be saved.'**
  String get errorTripSaveFailed;

  /// No description provided for @errorPlaceDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This place could not be loaded. Please try again.'**
  String get errorPlaceDetailsLoadFailed;

  /// No description provided for @errorLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location on your phone first.'**
  String get errorLocationServiceDisabled;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not find out where you are. Please try again.'**
  String get errorLocationUnavailable;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'The name needs at least 3 letters.'**
  String get validationNameTooShort;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'This email address is not complete.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number.'**
  String get validationPhoneRequired;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'This phone number is not complete.'**
  String get validationPhoneInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 8 characters.'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Add an uppercase letter.'**
  String get validationPasswordUppercase;

  /// No description provided for @validationPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Add a lowercase letter.'**
  String get validationPasswordLowercase;

  /// No description provided for @validationPasswordNumber.
  ///
  /// In en, this message translates to:
  /// **'Add a number.'**
  String get validationPasswordNumber;

  /// No description provided for @validationPasswordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Add a symbol such as ! or @.'**
  String get validationPasswordSpecial;

  /// No description provided for @validationConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the password again.'**
  String get validationConfirmPasswordRequired;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords are not the same.'**
  String get validationPasswordsMismatch;

  /// No description provided for @favouritesLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your favourites.'**
  String get favouritesLoginRequired;

  /// No description provided for @favouritesRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favourites.'**
  String get favouritesRemoved;

  /// No description provided for @favouritesRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'This place could not be removed. Please try again.'**
  String get favouritesRemoveFailed;

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your review.'**
  String get reviewSubmitted;

  /// No description provided for @reviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your review was changed.'**
  String get reviewUpdated;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your review was deleted.'**
  String get reviewDeleted;

  /// No description provided for @reviewLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Log in to write a review.'**
  String get reviewLoginRequired;

  /// No description provided for @reviewUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Your review could not be changed. Please try again.'**
  String get reviewUpdateFailed;

  /// No description provided for @reviewDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Your review could not be deleted. Please try again.'**
  String get reviewDeleteFailed;

  /// No description provided for @tripNavGpsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location on your phone first.'**
  String get tripNavGpsDisabled;

  /// No description provided for @tripNavPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Guidance needs to know where you are.'**
  String get tripNavPermissionDenied;

  /// No description provided for @tripNavPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Allow location for Rahhala in the settings.'**
  String get tripNavPermissionDeniedForever;

  /// No description provided for @tripNavLiveUpdatesFailed.
  ///
  /// In en, this message translates to:
  /// **'Your position is not updated at the moment.'**
  String get tripNavLiveUpdatesFailed;

  /// No description provided for @tripNavNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No way was found. Check the connection and try again.'**
  String get tripNavNoRoute;

  /// No description provided for @tripNavLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not find out where you are.'**
  String get tripNavLocationUnavailable;

  /// No description provided for @tripNavArrived.
  ///
  /// In en, this message translates to:
  /// **'You have reached the last stop of the day.'**
  String get tripNavArrived;

  /// No description provided for @tripNavNextLegFailed.
  ///
  /// In en, this message translates to:
  /// **'The way to the next stop could not be loaded.'**
  String get tripNavNextLegFailed;

  /// No description provided for @tripNavRouteRecalculated.
  ///
  /// In en, this message translates to:
  /// **'Here is a new way.'**
  String get tripNavRouteRecalculated;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Install the new version of Rahhala to go on.'**
  String get updateRequiredMessage;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceMessage.
  ///
  /// In en, this message translates to:
  /// **'We are making improvements. Please come back soon.'**
  String get maintenanceMessage;

  /// No description provided for @a11yNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get a11yNavProfile;

  /// No description provided for @a11yOpenAssistant.
  ///
  /// In en, this message translates to:
  /// **'Ask ANIS, the travel assistant'**
  String get a11yOpenAssistant;

  /// No description provided for @a11yProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get a11yProfilePhoto;

  /// No description provided for @tripDetailsSave.
  ///
  /// In en, this message translates to:
  /// **'Save to my account'**
  String get tripDetailsSave;

  /// No description provided for @tripDetailsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get tripDetailsSaving;

  /// No description provided for @tripDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'The trip is in your account.'**
  String get tripDetailsSaved;

  /// No description provided for @tripDetailsRegenerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Make another version'**
  String get tripDetailsRegenerateTitle;

  /// No description provided for @tripDetailsRegenerateBody.
  ///
  /// In en, this message translates to:
  /// **'All days are planned again. You can bring the current version back afterwards.'**
  String get tripDetailsRegenerateBody;

  /// No description provided for @tripDetailsRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Plan again'**
  String get tripDetailsRegenerate;

  /// No description provided for @tripDetailsRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Here is another version.'**
  String get tripDetailsRegenerated;

  /// No description provided for @tripDetailsBudgetTips.
  ///
  /// In en, this message translates to:
  /// **'Saving money'**
  String get tripDetailsBudgetTips;

  /// No description provided for @tripDetailsTravelTips.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get tripDetailsTravelTips;

  /// No description provided for @tripDetailsEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers'**
  String get tripDetailsEmergencyContacts;

  /// No description provided for @tripDetailsDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String tripDetailsDay(int day);

  /// No description provided for @tripDetailsTotalCost.
  ///
  /// In en, this message translates to:
  /// **'About {cost}'**
  String tripDetailsTotalCost(String cost);

  /// No description provided for @tripNavFollowRoute.
  ///
  /// In en, this message translates to:
  /// **'Follow the route'**
  String get tripNavFollowRoute;

  /// No description provided for @tripNavContinueFor.
  ///
  /// In en, this message translates to:
  /// **'{distance} to the next turn'**
  String tripNavContinueFor(String distance);

  /// No description provided for @tripNavRecenter.
  ///
  /// In en, this message translates to:
  /// **'Show where I am'**
  String get tripNavRecenter;

  /// No description provided for @tripNavRerouting.
  ///
  /// In en, this message translates to:
  /// **'Looking for a new way...'**
  String get tripNavRerouting;

  /// No description provided for @tripNavStart.
  ///
  /// In en, this message translates to:
  /// **'Start guidance'**
  String get tripNavStart;

  /// No description provided for @tripNavEnd.
  ///
  /// In en, this message translates to:
  /// **'Stop guidance'**
  String get tripNavEnd;

  /// No description provided for @tripNavMute.
  ///
  /// In en, this message translates to:
  /// **'Turn the voice off'**
  String get tripNavMute;

  /// No description provided for @tripNavUnmute.
  ///
  /// In en, this message translates to:
  /// **'Turn the voice on'**
  String get tripNavUnmute;

  /// No description provided for @nearbyOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get nearbyOpenNow;

  /// No description provided for @nearbyClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get nearbyClosed;

  /// No description provided for @nearbyCategoryRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get nearbyCategoryRestaurant;

  /// No description provided for @nearbyCategoryCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get nearbyCategoryCafe;

  /// No description provided for @nearbyCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get nearbyCategoryShopping;

  /// No description provided for @nearbyCategoryEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get nearbyCategoryEmergency;

  /// No description provided for @nearbyCategorySupermarket.
  ///
  /// In en, this message translates to:
  /// **'Supermarket'**
  String get nearbyCategorySupermarket;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @errorTripNotCreated.
  ///
  /// In en, this message translates to:
  /// **'We could not make a plan this time. Please try again.'**
  String get errorTripNotCreated;

  /// No description provided for @tripStillPreparingTitle.
  ///
  /// In en, this message translates to:
  /// **'We are still working on your trip'**
  String get tripStillPreparingTitle;

  /// No description provided for @tripStillPreparingBody.
  ///
  /// In en, this message translates to:
  /// **'You will find the plan under Trips when it is ready.'**
  String get tripStillPreparingBody;

  /// No description provided for @tripReady.
  ///
  /// In en, this message translates to:
  /// **'Your trip is ready'**
  String get tripReady;

  /// No description provided for @tripOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tripOpen;

  /// No description provided for @tripDetailsInAccount.
  ///
  /// In en, this message translates to:
  /// **'Saved to your account'**
  String get tripDetailsInAccount;

  /// No description provided for @tripHistoryOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing the trips on this phone. We could not reach your account.'**
  String get tripHistoryOffline;

  /// No description provided for @tripHistoryOnThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get tripHistoryOnThisPhone;

  /// No description provided for @tripHistoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Trip deleted'**
  String get tripHistoryDeleted;

  /// No description provided for @tripAnotherPreparing.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay here. Start this trip when the other one is ready.'**
  String get tripAnotherPreparing;

  /// No description provided for @tripDetailsRestorePrevious.
  ///
  /// In en, this message translates to:
  /// **'Bring back the previous version'**
  String get tripDetailsRestorePrevious;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this.'**
  String get linkOpenFailed;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @dayAgo.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{today} =1{yesterday} other{{days} days ago}}'**
  String dayAgo(int days);

  /// No description provided for @distanceMeters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String distanceMeters(String meters);

  /// No description provided for @distanceKilometers.
  ///
  /// In en, this message translates to:
  /// **'{kilometers} km'**
  String distanceKilometers(String kilometers);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHours(int hours, int minutes);

  /// No description provided for @navFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get navFavourites;

  /// No description provided for @navNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get navNearby;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @authAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready.'**
  String get authAccountCreated;

  /// No description provided for @authCheckingCode.
  ///
  /// In en, this message translates to:
  /// **'Checking the code...'**
  String get authCheckingCode;

  /// No description provided for @authCodeHint.
  ///
  /// In en, this message translates to:
  /// **'The code can take a minute. Look in the spam folder too.'**
  String get authCodeHint;

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}.'**
  String authCodeSentTo(String email);

  /// No description provided for @authContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueAsGuest;

  /// No description provided for @authLogInOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get authLogInOrSignUp;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get authPasswordChanged;

  /// No description provided for @validationCountryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a country.'**
  String get validationCountryRequired;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to next?'**
  String get homeTitle;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place or country'**
  String get homeSearchHint;

  /// No description provided for @homeClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get homeClearSearch;

  /// No description provided for @homeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The places could not be loaded.'**
  String get homeLoadFailed;

  /// No description provided for @homeNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching places'**
  String get homeNoMatches;

  /// No description provided for @homeNoMatchesHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word or choose all countries.'**
  String get homeNoMatchesHint;

  /// No description provided for @homeShowAllPlaces.
  ///
  /// In en, this message translates to:
  /// **'Show all places'**
  String get homeShowAllPlaces;

  /// No description provided for @homePlacesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 place} other{{count} places}}'**
  String homePlacesCount(int count);

  /// No description provided for @favouritesLoginToSave.
  ///
  /// In en, this message translates to:
  /// **'Log in to keep your favourite places.'**
  String get favouritesLoginToSave;

  /// No description provided for @favouritesGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the places you like'**
  String get favouritesGuestTitle;

  /// No description provided for @favouritesGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'With an account, your favourite places are on every phone you use.'**
  String get favouritesGuestMessage;

  /// No description provided for @favouritesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a place to find it here again.'**
  String get favouritesEmptyHint;

  /// No description provided for @favouritesExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore places'**
  String get favouritesExplore;

  /// No description provided for @placeAddFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to favourites'**
  String placeAddFavourite(String name);

  /// No description provided for @placeRemoveFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from favourites'**
  String placeRemoveFavourite(String name);

  /// No description provided for @placeActivities.
  ///
  /// In en, this message translates to:
  /// **'Things to do'**
  String get placeActivities;

  /// No description provided for @placeHotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get placeHotels;

  /// No description provided for @placeRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get placeRestaurants;

  /// No description provided for @placeReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get placeReviews;

  /// No description provided for @placeNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Be the first to write one.'**
  String get placeNoReviews;

  /// No description provided for @ratingOutOfFive.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5 stars'**
  String ratingOutOfFive(String rating);

  /// No description provided for @ratingGive.
  ///
  /// In en, this message translates to:
  /// **'{stars, plural, one{1 star} other{{stars} stars}}'**
  String ratingGive(int stars);

  /// No description provided for @ratingBasedOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 review} other{{count} reviews}}'**
  String ratingBasedOn(int count);

  /// No description provided for @reviewSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get reviewSending;

  /// No description provided for @nearbyDirectionsTo.
  ///
  /// In en, this message translates to:
  /// **'Directions to {name}'**
  String nearbyDirectionsTo(String name);

  /// No description provided for @nearbyRefresh.
  ///
  /// In en, this message translates to:
  /// **'Search again'**
  String get nearbyRefresh;

  /// No description provided for @nearbyYouAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get nearbyYouAreHere;

  /// No description provided for @profileLogoutNote.
  ///
  /// In en, this message translates to:
  /// **'Your trips in the account stay safe.'**
  String get profileLogoutNote;

  /// No description provided for @profileDeleteAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Your account and everything in it are deleted, also the trips on this phone. This cannot be undone.'**
  String get profileDeleteAccountNote;

  /// No description provided for @profileAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get profileAccountDeleted;

  /// No description provided for @profileLicences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get profileLicences;

  /// No description provided for @profileGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You are here as a guest'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Log in to keep your trips and favourite places in an account.'**
  String get profileGuestMessage;

  /// No description provided for @editProfileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get editProfileChangePhoto;

  /// No description provided for @editProfileDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get editProfileDiscardTitle;

  /// No description provided for @editProfileDiscard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get editProfileDiscard;

  /// No description provided for @chatbotSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatbotSend;

  /// No description provided for @chatbotTyping.
  ///
  /// In en, this message translates to:
  /// **'ANIS is writing'**
  String get chatbotTyping;

  /// No description provided for @chatbotSuggestion4.
  ///
  /// In en, this message translates to:
  /// **'Plan a local food tour in Alexandria'**
  String get chatbotSuggestion4;

  /// No description provided for @chatbotSuggestion5.
  ///
  /// In en, this message translates to:
  /// **'Plan a weekend on a small budget'**
  String get chatbotSuggestion5;

  /// No description provided for @chatbotSuggestion6.
  ///
  /// In en, this message translates to:
  /// **'When is the best time to visit Siwa?'**
  String get chatbotSuggestion6;

  /// No description provided for @chatbotSuggestion7.
  ///
  /// In en, this message translates to:
  /// **'Suggest a trip that suits children'**
  String get chatbotSuggestion7;

  /// No description provided for @chatbotSuggestion8.
  ///
  /// In en, this message translates to:
  /// **'What should I pack for the desert?'**
  String get chatbotSuggestion8;

  /// No description provided for @chatbotSuggestion9.
  ///
  /// In en, this message translates to:
  /// **'Suggest quiet places away from the crowds'**
  String get chatbotSuggestion9;

  /// No description provided for @tripsTitle.
  ///
  /// In en, this message translates to:
  /// **'My trips'**
  String get tripsTitle;

  /// No description provided for @tripsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan the next one'**
  String get tripsSubtitle;

  /// No description provided for @tripsGuestNote.
  ///
  /// In en, this message translates to:
  /// **'These trips are only on this phone.'**
  String get tripsGuestNote;

  /// No description provided for @tripDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the trip to {name}'**
  String tripDelete(String name);

  /// No description provided for @tripStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String tripStepOf(int step, int total);

  /// No description provided for @tripPlanIt.
  ///
  /// In en, this message translates to:
  /// **'Plan my trip'**
  String get tripPlanIt;

  /// No description provided for @tripFewerDays.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get tripFewerDays;

  /// No description provided for @tripMoreDays.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get tripMoreDays;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonWinterMonths.
  ///
  /// In en, this message translates to:
  /// **'December to February'**
  String get seasonWinterMonths;

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSpringMonths.
  ///
  /// In en, this message translates to:
  /// **'March to May'**
  String get seasonSpringMonths;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonSummerMonths.
  ///
  /// In en, this message translates to:
  /// **'June to August'**
  String get seasonSummerMonths;

  /// No description provided for @seasonAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get seasonAutumn;

  /// No description provided for @seasonAutumnMonths.
  ///
  /// In en, this message translates to:
  /// **'September to November'**
  String get seasonAutumnMonths;

  /// No description provided for @tripInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more.'**
  String get tripInterestsHint;

  /// No description provided for @tripLoadingLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'This can take a minute. You can leave this page; we tell you when the plan is ready.'**
  String get tripLoadingLeaveHint;

  /// No description provided for @tripShare.
  ///
  /// In en, this message translates to:
  /// **'Share the plan'**
  String get tripShare;

  /// No description provided for @tripShareTitle.
  ///
  /// In en, this message translates to:
  /// **'{destination}: {days, plural, one{1 day} other{{days} days}}'**
  String tripShareTitle(String destination, int days);

  /// No description provided for @tripMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tripMore;

  /// No description provided for @tripMakingNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Making another version'**
  String get tripMakingNewVersion;

  /// No description provided for @tripLoginToSave.
  ///
  /// In en, this message translates to:
  /// **'Log in to save it to an account'**
  String get tripLoginToSave;

  /// No description provided for @tripStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get tripStartDate;

  /// No description provided for @tripChooseStart.
  ///
  /// In en, this message translates to:
  /// **'When do you leave?'**
  String get tripChooseStart;

  /// No description provided for @tripChooseStartHint.
  ///
  /// In en, this message translates to:
  /// **'Add a date to see the plan day by day.'**
  String get tripChooseStartHint;

  /// No description provided for @tripChangeDate.
  ///
  /// In en, this message translates to:
  /// **'Change the date'**
  String get tripChangeDate;

  /// No description provided for @tripRemoveDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the date'**
  String get tripRemoveDate;

  /// No description provided for @tripDateRange.
  ///
  /// In en, this message translates to:
  /// **'{first} – {last}'**
  String tripDateRange(String first, String last);

  /// No description provided for @tripStartsIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Starts tomorrow} other{Starts in {days} days}}'**
  String tripStartsIn(int days);

  /// No description provided for @tripTodayIsDay.
  ///
  /// In en, this message translates to:
  /// **'Today is day {day}'**
  String tripTodayIsDay(int day);

  /// No description provided for @tripIsOver.
  ///
  /// In en, this message translates to:
  /// **'This trip is over'**
  String get tripIsOver;

  /// No description provided for @tripStopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 stop} other{{count} stops}}'**
  String tripStopsCount(int count);

  /// No description provided for @tripStopsVisited.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} visited'**
  String tripStopsVisited(int done, int total);

  /// No description provided for @tripStopVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get tripStopVisited;

  /// No description provided for @tripStopDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get tripStopDirections;

  /// No description provided for @tripTransport.
  ///
  /// In en, this message translates to:
  /// **'{method} from {from} to {to}'**
  String tripTransport(String method, String from, String to);

  /// No description provided for @tripOpenRouteMap.
  ///
  /// In en, this message translates to:
  /// **'Open the map of this day'**
  String get tripOpenRouteMap;

  /// No description provided for @tripCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get tripCall;

  /// No description provided for @packingTitle.
  ///
  /// In en, this message translates to:
  /// **'Packing list'**
  String get packingTitle;

  /// No description provided for @packingEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Write down what to take with you.'**
  String get packingEmptyHint;

  /// No description provided for @packingProgress.
  ///
  /// In en, this message translates to:
  /// **'{packed} of {total} packed'**
  String packingProgress(int packed, int total);

  /// No description provided for @packingDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is packed'**
  String get packingDone;

  /// No description provided for @packingAddLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you want to take?'**
  String get packingAddLabel;

  /// No description provided for @packingAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get packingAdd;

  /// No description provided for @packingAddAll.
  ///
  /// In en, this message translates to:
  /// **'Add all'**
  String get packingAddAll;

  /// No description provided for @packingIdeas.
  ///
  /// In en, this message translates to:
  /// **'Ideas for this trip'**
  String get packingIdeas;

  /// No description provided for @packingAlreadyThere.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in the list.'**
  String packingAlreadyThere(String name);

  /// No description provided for @packingRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String packingRemove(String name);

  /// No description provided for @packingRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String packingRemoved(String name);

  /// No description provided for @packingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Passport or ID'**
  String get packingDocuments;

  /// No description provided for @packingMoney.
  ///
  /// In en, this message translates to:
  /// **'Cash and cards'**
  String get packingMoney;

  /// No description provided for @packingCharger.
  ///
  /// In en, this message translates to:
  /// **'Phone charger'**
  String get packingCharger;

  /// No description provided for @packingPowerBank.
  ///
  /// In en, this message translates to:
  /// **'Power bank'**
  String get packingPowerBank;

  /// No description provided for @packingMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get packingMedicines;

  /// No description provided for @packingClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get packingClothes;

  /// No description provided for @packingWalkingShoes.
  ///
  /// In en, this message translates to:
  /// **'Walking shoes'**
  String get packingWalkingShoes;

  /// No description provided for @packingToiletries.
  ///
  /// In en, this message translates to:
  /// **'Toiletries'**
  String get packingToiletries;

  /// No description provided for @packingJacket.
  ///
  /// In en, this message translates to:
  /// **'Warm jacket'**
  String get packingJacket;

  /// No description provided for @packingUmbrella.
  ///
  /// In en, this message translates to:
  /// **'Umbrella'**
  String get packingUmbrella;

  /// No description provided for @packingSunscreen.
  ///
  /// In en, this message translates to:
  /// **'Sunscreen'**
  String get packingSunscreen;

  /// No description provided for @packingHat.
  ///
  /// In en, this message translates to:
  /// **'Hat and sunglasses'**
  String get packingHat;

  /// No description provided for @packingSwimwear.
  ///
  /// In en, this message translates to:
  /// **'Swimwear'**
  String get packingSwimwear;

  /// No description provided for @packingBookingCopies.
  ///
  /// In en, this message translates to:
  /// **'Copies of bookings'**
  String get packingBookingCopies;

  /// No description provided for @packingPlugAdapter.
  ///
  /// In en, this message translates to:
  /// **'Plug adapter'**
  String get packingPlugAdapter;

  /// No description provided for @tripNavNextStop.
  ///
  /// In en, this message translates to:
  /// **'Next stop: {name}'**
  String tripNavNextStop(String name);

  /// No description provided for @timeMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get timeMorning;

  /// No description provided for @timeNoon.
  ///
  /// In en, this message translates to:
  /// **'Noon'**
  String get timeNoon;

  /// No description provided for @timeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get timeAfternoon;

  /// No description provided for @timeEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get timeEvening;

  /// No description provided for @timeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get timeNight;

  /// No description provided for @wayWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get wayWalk;

  /// No description provided for @wayTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get wayTaxi;

  /// No description provided for @wayCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get wayCar;

  /// No description provided for @wayBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get wayBus;

  /// No description provided for @wayMetro.
  ///
  /// In en, this message translates to:
  /// **'Metro'**
  String get wayMetro;

  /// No description provided for @wayTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get wayTrain;

  /// No description provided for @wayBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get wayBoat;

  /// No description provided for @wayFlight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get wayFlight;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
