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
  /// **'Rahhala App'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get commonBack;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// No description provided for @commonSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get commonSuccess;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon...'**
  String get commonComingSoon;

  /// No description provided for @commonGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// No description provided for @commonUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get commonUnknownError;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get commonOr;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get commonLogin;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonTryAgain;

  /// No description provided for @routerPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get routerPageNotFound;

  /// No description provided for @routerGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get routerGoHome;

  /// No description provided for @routerFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'{featureName}'**
  String routerFeatureTitle(Object featureName);

  /// No description provided for @routerFeatureUnderDevelopment.
  ///
  /// In en, this message translates to:
  /// **'{featureName} - Coming soon!'**
  String routerFeatureUnderDevelopment(Object featureName);

  /// No description provided for @routerTripPlanner.
  ///
  /// In en, this message translates to:
  /// **'Trip Planner'**
  String get routerTripPlanner;

  /// No description provided for @routerDestinations.
  ///
  /// In en, this message translates to:
  /// **'Destinations'**
  String get routerDestinations;

  /// No description provided for @routerDestinationDetails.
  ///
  /// In en, this message translates to:
  /// **'Destination Details ({id})'**
  String routerDestinationDetails(Object id);

  /// No description provided for @splashAppName.
  ///
  /// In en, this message translates to:
  /// **'Rahhala'**
  String get splashAppName;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Travel Companion'**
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

  /// No description provided for @onboardingTagline.
  ///
  /// In en, this message translates to:
  /// **'Thoughtfully crafted journeys, just for you'**
  String get onboardingTagline;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Amazing\nDestinations'**
  String get onboardingSubtitle1;

  /// No description provided for @onboardingDesc1.
  ///
  /// In en, this message translates to:
  /// **'From the Nile to the desert — your\nEgyptian journey begins.'**
  String get onboardingDesc1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Designing'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'Your Trip'**
  String get onboardingSubtitle2;

  /// No description provided for @onboardingDesc2.
  ///
  /// In en, this message translates to:
  /// **'Finding destinations and experiences\nthat match your vibe.'**
  String get onboardingDesc2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Ready to'**
  String get onboardingTitle3;

  /// No description provided for @onboardingSubtitle3.
  ///
  /// In en, this message translates to:
  /// **'Explore ?'**
  String get onboardingSubtitle3;

  /// No description provided for @onboardingDesc3.
  ///
  /// In en, this message translates to:
  /// **'Your personalized adventure awaits —\nlet\'s start the journey!'**
  String get onboardingDesc3;

  /// No description provided for @authWelcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeBackTitle;

  /// No description provided for @authWelcomeBackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue exploring curated trips.'**
  String get authWelcomeBackSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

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
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authLoggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging In...'**
  String get authLoggingIn;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLogIn;

  /// No description provided for @authWelcomeBackNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeBackNotifTitle;

  /// No description provided for @authWelcomeBackNotifMessage.
  ///
  /// In en, this message translates to:
  /// **'Let\'s explore something new today.'**
  String get authWelcomeBackNotifMessage;

  /// No description provided for @authWelcomeBackUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back, {name}!'**
  String authWelcomeBackUser(Object name);

  /// No description provided for @authSecureSignIn.
  ///
  /// In en, this message translates to:
  /// **'Secure sign-in to continue your journey.'**
  String get authSecureSignIn;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in your information below to sign up'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get authFullNameHint;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get authPhoneHint;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get authConfirmPasswordHint;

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
  /// **'Creating...'**
  String get authCreatingAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// No description provided for @authGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get authGuest;

  /// No description provided for @authGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get authGetStarted;

  /// No description provided for @authWelcomeSlogan.
  ///
  /// In en, this message translates to:
  /// **'Every place has a story..Start yours today!'**
  String get authWelcomeSlogan;

  /// No description provided for @authDontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authDontHaveAccount;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address below and we\'ll send you a verification code to reset your password.'**
  String get authForgotPasswordDesc;

  /// No description provided for @authEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailAddress;

  /// No description provided for @authSendingCode.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get authSendingCode;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get authSendCode;

  /// No description provided for @authRememberedPassword.
  ///
  /// In en, this message translates to:
  /// **'Remembered your password?'**
  String get authRememberedPassword;

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get authBackToLogin;

  /// No description provided for @authVerifyCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get authVerifyCodeTitle;

  /// No description provided for @authVerifyCodeSignUpDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to your email to activate your account.'**
  String get authVerifyCodeSignUpDesc;

  /// No description provided for @authVerifyCodeResetDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to your email to reset your password.'**
  String get authVerifyCodeResetDesc;

  /// No description provided for @authVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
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
  /// **'Reset Password'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use 8+ chars with upper/lowercase, number & symbol'**
  String get authResetPasswordHint;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPassword;

  /// No description provided for @authNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get authNewPasswordHint;

  /// No description provided for @authConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get authConfirmNewPassword;

  /// No description provided for @authConfirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new password'**
  String get authConfirmNewPasswordHint;

  /// No description provided for @authResetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting...'**
  String get authResetting;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPassword;

  /// No description provided for @authUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get authUpdating;

  /// No description provided for @authUpdateAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get authUpdateAccountPassword;

  /// No description provided for @authNewPasswordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'Your new password must be different from previous used password'**
  String get authNewPasswordMustDiffer;

  /// No description provided for @authCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get authCurrentPassword;

  /// No description provided for @authCurrentPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get authCurrentPasswordHint;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get authPasswordRequired;

  /// No description provided for @passwordRule8Chars.
  ///
  /// In en, this message translates to:
  /// **'8 or more characters'**
  String get passwordRule8Chars;

  /// No description provided for @passwordRuleUppercase.
  ///
  /// In en, this message translates to:
  /// **'At least 1 uppercase letter'**
  String get passwordRuleUppercase;

  /// No description provided for @passwordRuleLowercase.
  ///
  /// In en, this message translates to:
  /// **'At least 1 lowercase letter'**
  String get passwordRuleLowercase;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'At least 1 number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSpecial.
  ///
  /// In en, this message translates to:
  /// **'At least 1 special character'**
  String get passwordRuleSpecial;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email'**
  String get profileNoEmail;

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

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profileDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get profileDangerZone;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profilePlanHistory.
  ///
  /// In en, this message translates to:
  /// **'Plan History'**
  String get profilePlanHistory;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get profileNotification;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profilePlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get profilePlans;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help and Support'**
  String get profileHelpSupport;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get profileDeleteAccountConfirm;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out from your account?'**
  String get profileLogoutConfirm;

  /// No description provided for @profileDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileDeleteAction;

  /// No description provided for @profileLogoutAction.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogoutAction;

  /// No description provided for @profileLanguageBottomSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get profileLanguageBottomSheetTitle;

  /// No description provided for @profileLanguageBottomSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changes are applied instantly'**
  String get profileLanguageBottomSheetSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @homeWelcomeGuest.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Guest!'**
  String get homeWelcomeGuest;

  /// No description provided for @homeWelcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String homeWelcomeUser(Object name);

  /// No description provided for @homeExploreDestinations.
  ///
  /// In en, this message translates to:
  /// **'Explore amazing destinations'**
  String get homeExploreDestinations;

  /// No description provided for @homeWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get homeWishlist;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeWishlistSoon.
  ///
  /// In en, this message translates to:
  /// **'Wishlist page - Coming soon!'**
  String get homeWishlistSoon;

  /// No description provided for @homeSearchSoon.
  ///
  /// In en, this message translates to:
  /// **'Search - Coming soon!'**
  String get homeSearchSoon;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wish list'**
  String get navWishlist;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homePageContent.
  ///
  /// In en, this message translates to:
  /// **'Home Page Content'**
  String get homePageContent;

  /// No description provided for @homeComingSoonShort.
  ///
  /// In en, this message translates to:
  /// **'{title} - Coming soon'**
  String homeComingSoonShort(Object title);

  /// No description provided for @tripTypeSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Trip Type'**
  String get tripTypeSelectTitle;

  /// No description provided for @tripTypeSelectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to plan your trip'**
  String get tripTypeSelectSubtitle;

  /// No description provided for @tripTypeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Trip'**
  String get tripTypeCustom;

  /// No description provided for @tripTypeCustomDesc.
  ///
  /// In en, this message translates to:
  /// **'Plan your trip yourself with full control over every detail'**
  String get tripTypeCustomDesc;

  /// No description provided for @tripTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Trip'**
  String get tripTypeGeneral;

  /// No description provided for @tripTypeGeneralDesc.
  ///
  /// In en, this message translates to:
  /// **'Let AI create a personalized trip plan for you'**
  String get tripTypeGeneralDesc;

  /// No description provided for @chatbotName.
  ///
  /// In en, this message translates to:
  /// **'ANIS'**
  String get chatbotName;

  /// No description provided for @chatbotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your AI travel assistant'**
  String get chatbotSubtitle;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ANIS!'**
  String get chatbotWelcome;

  /// No description provided for @chatbotHelp.
  ///
  /// In en, this message translates to:
  /// **'I am here to help you plan your next trip. Try one of the suggestions below:'**
  String get chatbotHelp;

  /// No description provided for @chatbotSuggestion1.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip to Dubai'**
  String get chatbotSuggestion1;

  /// No description provided for @chatbotSuggestion2.
  ///
  /// In en, this message translates to:
  /// **'What are the best hotels in Mecca?'**
  String get chatbotSuggestion2;

  /// No description provided for @chatbotSuggestion3.
  ///
  /// In en, this message translates to:
  /// **'Suggest family-friendly entertainment places'**
  String get chatbotSuggestion3;

  /// No description provided for @chatbotClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Conversation'**
  String get chatbotClearTitle;

  /// No description provided for @chatbotClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all messages? This action cannot be undone.'**
  String get chatbotClearMessage;

  /// No description provided for @chatbotTypeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get chatbotTypeMessage;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Places'**
  String get nearbyTitle;

  /// No description provided for @nearbySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Around your location'**
  String get nearbySubtitle;

  /// No description provided for @nearbyGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting your location...'**
  String get nearbyGettingLocation;

  /// No description provided for @nearbyFindingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Finding nearby places...'**
  String get nearbyFindingPlaces;

  /// No description provided for @nearbyPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'See what\'s Good nearby'**
  String get nearbyPermissionTitle;

  /// No description provided for @nearbyPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow location access\nto discover places around you'**
  String get nearbyPermissionDesc;

  /// No description provided for @nearbyAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get nearbyAllowAccess;

  /// No description provided for @nearbyLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get nearbyLoginRequired;

  /// No description provided for @nearbyLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'You need to login first to discover nearby places.'**
  String get nearbyLoginMessage;

  /// No description provided for @nearbyPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied.'**
  String get nearbyPermDenied;

  /// No description provided for @nearbyPermPermanentDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied.\nPlease enable it from device settings.'**
  String get nearbyPermPermanentDenied;

  /// No description provided for @nearbyPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} places found'**
  String nearbyPlacesFound(Object count);

  /// No description provided for @nearbyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby'**
  String nearbyCount(Object count);

  /// No description provided for @nearbyNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places found in this category'**
  String get nearbyNoPlaces;

  /// No description provided for @nearbyGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get nearbyGo;

  /// No description provided for @nearbyCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get nearbyCategoryAll;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @editProfileSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileSave;

  /// No description provided for @editProfileSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get editProfileSaving;

  /// No description provided for @tripHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan History'**
  String get tripHistoryTitle;

  /// No description provided for @tripHistorySavedPlans.
  ///
  /// In en, this message translates to:
  /// **'{count} saved plans'**
  String tripHistorySavedPlans(Object count);

  /// No description provided for @tripHistoryNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No Plans Yet'**
  String get tripHistoryNoPlans;

  /// No description provided for @tripHistoryNoPlansDesc.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created any travel plans yet. Generate your first trip and start exploring amazing destinations.'**
  String get tripHistoryNoPlansDesc;

  /// No description provided for @tripHistoryGenerateFirst.
  ///
  /// In en, this message translates to:
  /// **'Generate Your First Trip'**
  String get tripHistoryGenerateFirst;

  /// No description provided for @tripHistoryLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Join us! Log in to unlock more features and view your trips!'**
  String get tripHistoryLoginPrompt;

  /// No description provided for @tripHistoryLoginNow.
  ///
  /// In en, this message translates to:
  /// **'Login Now'**
  String get tripHistoryLoginNow;

  /// No description provided for @tripHistoryDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String tripHistoryDaysCount(Object count);

  /// No description provided for @tripHistoryCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {timeAgo}'**
  String tripHistoryCreated(Object timeAgo);

  /// No description provided for @tripHistoryMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} months ago'**
  String tripHistoryMonthsAgo(Object count);

  /// No description provided for @tripHistoryWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} weeks ago'**
  String tripHistoryWeeksAgo(Object count);

  /// No description provided for @tripHistoryDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String tripHistoryDaysAgo(Object count);

  /// No description provided for @tripHistoryToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tripHistoryToday;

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
  /// **'When do you want to go?'**
  String get tripInfoWhenToGo;

  /// No description provided for @tripInfoTotalDays.
  ///
  /// In en, this message translates to:
  /// **'Total days'**
  String get tripInfoTotalDays;

  /// No description provided for @tripInfoSelectSeason.
  ///
  /// In en, this message translates to:
  /// **'Select a season'**
  String get tripInfoSelectSeason;

  /// No description provided for @tripInfoSeasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter (December - February)'**
  String get tripInfoSeasonWinter;

  /// No description provided for @tripInfoSeasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring (March - May)'**
  String get tripInfoSeasonSpring;

  /// No description provided for @tripInfoSeasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer (June - August)'**
  String get tripInfoSeasonSummer;

  /// No description provided for @tripInfoSeasonAutumn.
  ///
  /// In en, this message translates to:
  /// **'Autumn (September - November)'**
  String get tripInfoSeasonAutumn;

  /// No description provided for @tripBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Budget range'**
  String get tripBudgetTitle;

  /// No description provided for @tripBudgetLess5000.
  ///
  /// In en, this message translates to:
  /// **'Less 5000'**
  String get tripBudgetLess5000;

  /// No description provided for @tripBudgetFrom5kTo10k.
  ///
  /// In en, this message translates to:
  /// **'From 5000 to 10000'**
  String get tripBudgetFrom5kTo10k;

  /// No description provided for @tripBudgetFrom10kTo15k.
  ///
  /// In en, this message translates to:
  /// **'From 10000 to 15000'**
  String get tripBudgetFrom10kTo15k;

  /// No description provided for @tripBudgetFrom15kTo20k.
  ///
  /// In en, this message translates to:
  /// **'From 15000 to 20000'**
  String get tripBudgetFrom15kTo20k;

  /// No description provided for @tripBudgetMoreThan20k.
  ///
  /// In en, this message translates to:
  /// **'More than 20000'**
  String get tripBudgetMoreThan20k;

  /// No description provided for @tripInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you most\nexcited to do on your trip?'**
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
  /// **'Morning'**
  String get tripInterestMorning;

  /// No description provided for @tripInterestNight.
  ///
  /// In en, this message translates to:
  /// **'Night activity'**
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

  /// No description provided for @customTripSelectGovernorateTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Governorate'**
  String get customTripSelectGovernorateTitle;

  /// No description provided for @customTripHowManyDays.
  ///
  /// In en, this message translates to:
  /// **'How many days?'**
  String get customTripHowManyDays;

  /// No description provided for @customTripTotalDays.
  ///
  /// In en, this message translates to:
  /// **'Total days'**
  String get customTripTotalDays;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get editProfileSubtitle;

  /// No description provided for @editProfilePersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get editProfilePersonalInfo;

  /// No description provided for @editProfileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get editProfileFullName;

  /// No description provided for @editProfileFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get editProfileFullNameHint;

  /// No description provided for @editProfileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get editProfileEmail;

  /// No description provided for @editProfileEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get editProfileEmailHint;

  /// No description provided for @editProfileBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth Date'**
  String get editProfileBirthDate;

  /// No description provided for @editProfileBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get editProfileBirthDateHint;

  /// No description provided for @editProfileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get editProfileGender;

  /// No description provided for @editProfileGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get editProfileGenderHint;

  /// No description provided for @editProfileSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get editProfileSelectGender;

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

  /// No description provided for @editProfileContactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get editProfileContactInfo;

  /// No description provided for @editProfilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get editProfilePhone;

  /// No description provided for @editProfilePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get editProfilePhoneHint;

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
  /// **'Search country'**
  String get editProfileSearchCountry;

  /// No description provided for @editProfileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get editProfileSaveChanges;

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

  /// No description provided for @editProfileUploadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload photo'**
  String get editProfileUploadError;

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
  /// **'Your Favorites'**
  String get favouritesTitle;

  /// No description provided for @favouritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All your saved journeys in one place'**
  String get favouritesSubtitle;

  /// No description provided for @favouritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favourites yet.'**
  String get favouritesEmpty;

  /// No description provided for @favouritesLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view and manage your favourites.'**
  String get favouritesLoginPrompt;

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

  /// No description provided for @homeEndOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen it all!'**
  String get homeEndOfList;

  /// No description provided for @homeNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places available right now.'**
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

  /// No description provided for @reviewLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please log in to share your review!'**
  String get reviewLoginRequired;

  /// No description provided for @reviewSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your review'**
  String get reviewSubmitTitle;

  /// No description provided for @reviewYourRate.
  ///
  /// In en, this message translates to:
  /// **'Your Rate'**
  String get reviewYourRate;

  /// No description provided for @reviewYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your Rating'**
  String get reviewYourRating;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Your review...'**
  String get reviewHint;

  /// No description provided for @reviewUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'Update your review...'**
  String get reviewUpdateHint;

  /// No description provided for @reviewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Review'**
  String get reviewEditTitle;

  /// No description provided for @reviewUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Review'**
  String get reviewUpdate;

  /// No description provided for @reviewSelectRating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating before submitting your review.'**
  String get reviewSelectRating;

  /// No description provided for @reviewEnterComment.
  ///
  /// In en, this message translates to:
  /// **'Please enter your comment.'**
  String get reviewEnterComment;

  /// No description provided for @reviewSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get reviewSubmit;

  /// No description provided for @reviewDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Review'**
  String get reviewDeleteTitle;

  /// No description provided for @reviewDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this review?'**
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
  /// **'Search by image'**
  String get imageSearchHint;

  /// No description provided for @imageSearchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get imageSearchSearching;

  /// No description provided for @imageSearchMatchingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Matching Places'**
  String get imageSearchMatchingPlaces;

  /// No description provided for @imageSearchNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching places found'**
  String get imageSearchNoMatches;

  /// No description provided for @imageSearchTryAnotherImage.
  ///
  /// In en, this message translates to:
  /// **'Try Another Image'**
  String get imageSearchTryAnotherImage;

  /// No description provided for @imageSearchNoCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera is available.'**
  String get imageSearchNoCamera;

  /// No description provided for @imageSearchCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera is unavailable. Check permission and try again.'**
  String get imageSearchCameraUnavailable;

  /// No description provided for @imageSearchPhotoAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Photo access is required.'**
  String get imageSearchPhotoAccessRequired;

  /// No description provided for @imageSearchNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos found.'**
  String get imageSearchNoPhotos;

  /// No description provided for @imageSearchPhotoOpenError.
  ///
  /// In en, this message translates to:
  /// **'Could not open this photo.'**
  String get imageSearchPhotoOpenError;

  /// No description provided for @tripLoadingBrand.
  ///
  /// In en, this message translates to:
  /// **'Rahhala AI'**
  String get tripLoadingBrand;

  /// No description provided for @tripLoadingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Crafting your unique travel experience...'**
  String get tripLoadingSubtitle;

  /// No description provided for @tripLoadingPreference.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your travel preferences...'**
  String get tripLoadingPreference;

  /// No description provided for @tripLoadingHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Discovering hidden gems for your trip...'**
  String get tripLoadingHiddenGems;

  /// No description provided for @tripLoadingItinerary.
  ///
  /// In en, this message translates to:
  /// **'Designing your personalized itinerary...'**
  String get tripLoadingItinerary;

  /// No description provided for @tripLoadingExperiences.
  ///
  /// In en, this message translates to:
  /// **'Finding exclusive experiences...'**
  String get tripLoadingExperiences;

  /// No description provided for @tripLoadingAlmostReady.
  ///
  /// In en, this message translates to:
  /// **'Your AI-powered adventure is almost ready!'**
  String get tripLoadingAlmostReady;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorParsing.
  ///
  /// In en, this message translates to:
  /// **'We received an unexpected response. Please try again.'**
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
  /// **'Please check the information you entered.'**
  String get errorValidation;

  /// No description provided for @errorLoginMissingToken.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get errorLoginMissingToken;

  /// No description provided for @errorSessionSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'You signed in, but the session couldn\'t be saved. Please try again.'**
  String get errorSessionSaveFailed;

  /// No description provided for @errorImageSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not search with this image. Please try another photo.'**
  String get errorImageSearchFailed;

  /// No description provided for @errorCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not access the camera. Please try again.'**
  String get errorCameraUnavailable;

  /// No description provided for @errorGalleryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not access the gallery. Please try again.'**
  String get errorGalleryUnavailable;

  /// No description provided for @errorProfileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile details. Please try again.'**
  String get errorProfileLoadFailed;

  /// No description provided for @errorProfileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile. Please try again.'**
  String get errorProfileSaveFailed;

  /// No description provided for @errorPhotoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload photo. Please try again.'**
  String get errorPhotoUploadFailed;

  /// No description provided for @errorTripsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load trips.'**
  String get errorTripsLoadFailed;

  /// No description provided for @errorTripDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load trip details.'**
  String get errorTripDetailsLoadFailed;

  /// No description provided for @errorTripRegenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to regenerate trip.'**
  String get errorTripRegenerateFailed;

  /// No description provided for @errorTripSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save trip.'**
  String get errorTripSaveFailed;

  /// No description provided for @errorPlaceDetailsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load place details. Please try again.'**
  String get errorPlaceDetailsLoadFailed;

  /// No description provided for @errorLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get errorLocationServiceDisabled;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to get your location. Please try again.'**
  String get errorLocationUnavailable;

  /// No description provided for @errorChatContextFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start a new conversation. Please try again.'**
  String get errorChatContextFailed;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 3 characters'**
  String get validationNameTooShort;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get validationEmailInvalid;

  /// No description provided for @validationPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get validationPhoneRequired;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get validationPhoneInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one uppercase letter'**
  String get validationPasswordUppercase;

  /// No description provided for @validationPasswordLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one lowercase letter'**
  String get validationPasswordLowercase;

  /// No description provided for @validationPasswordNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one number'**
  String get validationPasswordNumber;

  /// No description provided for @validationPasswordSpecial.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one special character'**
  String get validationPasswordSpecial;

  /// No description provided for @validationConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get validationConfirmPasswordRequired;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsMismatch;

  /// No description provided for @validationSelectField.
  ///
  /// In en, this message translates to:
  /// **'Please select a {field}'**
  String validationSelectField(String field);

  /// No description provided for @favouritesLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your favourites.'**
  String get favouritesLoginRequired;

  /// No description provided for @favouritesRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favourites.'**
  String get favouritesRemoved;

  /// No description provided for @favouritesRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to remove this place now. Please try again.'**
  String get favouritesRemoveFailed;

  /// No description provided for @reviewSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your review has been submitted successfully!'**
  String get reviewSubmitted;

  /// No description provided for @reviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your review has been updated successfully!'**
  String get reviewUpdated;

  /// No description provided for @reviewDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your review has been deleted successfully!'**
  String get reviewDeleted;

  /// No description provided for @reviewUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to update review. Please try again.'**
  String get reviewUpdateFailed;

  /// No description provided for @reviewDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete review. Please try again.'**
  String get reviewDeleteFailed;

  /// No description provided for @customTripSelectRegion.
  ///
  /// In en, this message translates to:
  /// **'Please select a region'**
  String get customTripSelectRegion;

  /// No description provided for @aiTripSelectDestination.
  ///
  /// In en, this message translates to:
  /// **'Please select a destination.'**
  String get aiTripSelectDestination;

  /// No description provided for @aiTripSelectSeason.
  ///
  /// In en, this message translates to:
  /// **'Please select a travel season.'**
  String get aiTripSelectSeason;

  /// No description provided for @aiTripSelectBudget.
  ///
  /// In en, this message translates to:
  /// **'Please select a budget range.'**
  String get aiTripSelectBudget;

  /// No description provided for @aiTripSelectInterest.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one interest.'**
  String get aiTripSelectInterest;

  /// No description provided for @aiTripDaysRange.
  ///
  /// In en, this message translates to:
  /// **'Trip length must be between {min} and {max} days.'**
  String aiTripDaysRange(int min, int max);

  /// No description provided for @tripNavGpsDisabled.
  ///
  /// In en, this message translates to:
  /// **'GPS is disabled. Please enable it.'**
  String get tripNavGpsDisabled;

  /// No description provided for @tripNavPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get tripNavPermissionDenied;

  /// No description provided for @tripNavPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied permanently.'**
  String get tripNavPermissionDeniedForever;

  /// No description provided for @tripNavLiveUpdatesFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to read live location updates.'**
  String get tripNavLiveUpdatesFailed;

  /// No description provided for @tripNavNoDestination.
  ///
  /// In en, this message translates to:
  /// **'Cannot start navigation without destination.'**
  String get tripNavNoDestination;

  /// No description provided for @tripNavNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No valid route found. Check internet and try again.'**
  String get tripNavNoRoute;

  /// No description provided for @tripNavLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location is unavailable. Please enable GPS and permissions.'**
  String get tripNavLocationUnavailable;

  /// No description provided for @tripNavStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start navigation.'**
  String get tripNavStartFailed;

  /// No description provided for @tripNavArrived.
  ///
  /// In en, this message translates to:
  /// **'You have reached your destination.'**
  String get tripNavArrived;

  /// No description provided for @tripNavNextLegFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load next leg route. Please try again.'**
  String get tripNavNextLegFailed;

  /// No description provided for @tripNavReachedLeg.
  ///
  /// In en, this message translates to:
  /// **'Reached {from}. Continuing to {to}.'**
  String tripNavReachedLeg(String from, String to);

  /// No description provided for @tripNavRouteRecalculated.
  ///
  /// In en, this message translates to:
  /// **'Route recalculated.'**
  String get tripNavRouteRecalculated;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some features may not work.'**
  String get offlineBanner;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of Rahhala is required to continue.'**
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
  /// **'We\'re making improvements. Please check back soon.'**
  String get maintenanceMessage;

  /// No description provided for @a11yNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get a11yNavHome;

  /// No description provided for @a11yNavFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get a11yNavFavourites;

  /// No description provided for @a11yNavNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby places'**
  String get a11yNavNearby;

  /// No description provided for @a11yNavTrips.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get a11yNavTrips;

  /// No description provided for @a11yNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get a11yNavProfile;

  /// No description provided for @a11yOpenAssistant.
  ///
  /// In en, this message translates to:
  /// **'Open ANIS travel assistant'**
  String get a11yOpenAssistant;

  /// No description provided for @a11yProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get a11yProfilePhoto;

  /// No description provided for @tripDetailsSave.
  ///
  /// In en, this message translates to:
  /// **'Save trip'**
  String get tripDetailsSave;

  /// No description provided for @tripDetailsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get tripDetailsSaving;

  /// No description provided for @tripDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Trip saved successfully.'**
  String get tripDetailsSaved;

  /// No description provided for @tripDetailsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save trip.'**
  String get tripDetailsSaveFailed;

  /// No description provided for @tripDetailsRegenerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Trip Plan'**
  String get tripDetailsRegenerateTitle;

  /// No description provided for @tripDetailsRegenerateBody.
  ///
  /// In en, this message translates to:
  /// **'Would you like to regenerate the entire trip plan with new suggestions for all days and activities?'**
  String get tripDetailsRegenerateBody;

  /// No description provided for @tripDetailsRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get tripDetailsRegenerate;

  /// No description provided for @tripDetailsRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Trip plan regenerated successfully!'**
  String get tripDetailsRegenerated;

  /// No description provided for @tripDetailsRegenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to regenerate trip.'**
  String get tripDetailsRegenerateFailed;

  /// No description provided for @tripDetailsBudgetTips.
  ///
  /// In en, this message translates to:
  /// **'Budget tips'**
  String get tripDetailsBudgetTips;

  /// No description provided for @tripDetailsTravelTips.
  ///
  /// In en, this message translates to:
  /// **'Travel tips'**
  String get tripDetailsTravelTips;

  /// No description provided for @tripDetailsEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact'**
  String get tripDetailsEmergencyContact;

  /// No description provided for @tripDetailsEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get tripDetailsEmergencyContacts;

  /// No description provided for @tripDetailsNoInfo.
  ///
  /// In en, this message translates to:
  /// **'No information available'**
  String get tripDetailsNoInfo;

  /// No description provided for @tripDetailsDayRoute.
  ///
  /// In en, this message translates to:
  /// **'Day\'s route'**
  String get tripDetailsDayRoute;

  /// No description provided for @tripDetailsTransportRoutes.
  ///
  /// In en, this message translates to:
  /// **'Transportation Routes'**
  String get tripDetailsTransportRoutes;

  /// No description provided for @tripDetailsHeadline.
  ///
  /// In en, this message translates to:
  /// **'Every place, every moment\nchosen just for you.'**
  String get tripDetailsHeadline;

  /// No description provided for @tripDetailsDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String tripDetailsDay(int day);

  /// No description provided for @tripDetailsTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost: {cost}'**
  String tripDetailsTotalCost(String cost);

  /// No description provided for @tripNavFollowRoute.
  ///
  /// In en, this message translates to:
  /// **'Follow the route'**
  String get tripNavFollowRoute;

  /// No description provided for @tripNavContinueFor.
  ///
  /// In en, this message translates to:
  /// **'Continue for {duration}'**
  String tripNavContinueFor(String duration);

  /// No description provided for @tripNavRecenter.
  ///
  /// In en, this message translates to:
  /// **'Recenter'**
  String get tripNavRecenter;

  /// No description provided for @tripNavTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get tripNavTotalDistance;

  /// No description provided for @tripNavRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get tripNavRemaining;

  /// No description provided for @tripNavEta.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get tripNavEta;

  /// No description provided for @tripNavRerouting.
  ///
  /// In en, this message translates to:
  /// **'Rerouting...'**
  String get tripNavRerouting;

  /// No description provided for @tripNavStart.
  ///
  /// In en, this message translates to:
  /// **'Start navigation'**
  String get tripNavStart;

  /// No description provided for @tripNavEnd.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get tripNavEnd;

  /// No description provided for @tripNavMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get tripNavMute;

  /// No description provided for @tripNavUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get tripNavUnmute;

  /// No description provided for @tripNavVoiceMuted.
  ///
  /// In en, this message translates to:
  /// **'Voice instructions muted'**
  String get tripNavVoiceMuted;

  /// No description provided for @tripNavVoiceEnabled.
  ///
  /// In en, this message translates to:
  /// **'Voice instructions enabled'**
  String get tripNavVoiceEnabled;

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
  /// **'You will find the plan in Plan History when it is ready.'**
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
