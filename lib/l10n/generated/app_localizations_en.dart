// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rahhala';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonError => 'Error';

  @override
  String get commonUnknownError => 'Unknown error';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonLogin => 'Log in';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get routerPageNotFound => 'Page not found';

  @override
  String get routerGoHome => 'Go to the start page';

  @override
  String get splashSubtitle => 'Your travel companion';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start';

  @override
  String get onboardingTitle1 => 'Discover amazing places';

  @override
  String get onboardingDesc1 =>
      'From the Nile to the desert, your journey starts here.';

  @override
  String get onboardingTitle2 => 'Design your trip';

  @override
  String get onboardingDesc2 =>
      'Find the places and experiences that suit you, day by day.';

  @override
  String get onboardingTitle3 => 'Ready to explore?';

  @override
  String get onboardingDesc3 =>
      'Your plan stays on your phone, also without internet.';

  @override
  String get authWelcomeBackTitle => 'Welcome back';

  @override
  String get authWelcomeBackSubtitle =>
      'Log in to find your trips and favourite places.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authForgotPassword => 'Forgot your password?';

  @override
  String get authLoggingIn => 'Logging in...';

  @override
  String get authLogIn => 'Log in';

  @override
  String authWelcomeBackUser(Object name) {
    return 'Welcome back, $name!';
  }

  @override
  String get authCreateAccountTitle => 'Create an account';

  @override
  String get authCreateAccountSubtitle =>
      'Your trips and favourite places stay with you on every phone.';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authConfirmPasswordLabel => 'Confirm the password';

  @override
  String get authCountryLabel => 'Country';

  @override
  String get authCountryHint => 'Select your country';

  @override
  String get authCreatingAccount => 'Creating the account...';

  @override
  String get authCreateAccount => 'Create an account';

  @override
  String get authAlreadyHaveAccount => 'Already have an account?';

  @override
  String get authWelcomeSlogan => 'Every place has a story. Start yours today.';

  @override
  String get authDontHaveAccount => 'Don\'t have an account?';

  @override
  String get authForgotPasswordTitle => 'Forgot your password?';

  @override
  String get authForgotPasswordDesc =>
      'Enter your email address. We send you a code to choose a new password.';

  @override
  String get authSendingCode => 'Sending...';

  @override
  String get authSendCode => 'Send the code';

  @override
  String get authVerifyCodeTitle => 'Enter the code';

  @override
  String get authVerified => 'Code accepted';

  @override
  String get authEnterOtp => 'Please enter the 6-digit code.';

  @override
  String get authContinue => 'Continue';

  @override
  String get authResetPasswordTitle => 'New password';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authConfirmNewPassword => 'Confirm the new password';

  @override
  String get authResetting => 'Saving...';

  @override
  String get authResetPassword => 'Save the new password';

  @override
  String get authUpdating => 'Saving...';

  @override
  String get authNewPasswordMustDiffer =>
      'Choose a password that you have not used here before.';

  @override
  String get authCurrentPassword => 'Current password';

  @override
  String get authPasswordRequired => 'Please enter the password.';

  @override
  String get passwordRule8Chars => '8 or more characters';

  @override
  String get passwordRuleUppercase => 'An uppercase letter (A to Z)';

  @override
  String get passwordRuleLowercase => 'A lowercase letter (a to z)';

  @override
  String get passwordRuleNumber => 'A number';

  @override
  String get passwordRuleSpecial => 'A symbol such as ! or @';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileAccount => 'Account';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileLogout => 'Log out';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountConfirm => 'Delete your account for good?';

  @override
  String get profileLogoutConfirm => 'Log out of your account?';

  @override
  String get profileDeleteAction => 'Delete';

  @override
  String get profileLogoutAction => 'Log out';

  @override
  String get homeWelcomeGuest => 'Welcome!';

  @override
  String homeWelcomeUser(Object name) {
    return 'Hi, $name!';
  }

  @override
  String get navHome => 'Explore';

  @override
  String get navProfile => 'Profile';

  @override
  String get tripTypeCustom => 'A trip inside Egypt';

  @override
  String get tripTypeCustomDesc => 'Choose the place and the number of days.';

  @override
  String get tripTypeGeneral => 'A trip to any country';

  @override
  String get tripTypeGeneralDesc =>
      'Choose the country, the budget and what you like. AI writes the plan.';

  @override
  String get chatbotName => 'ANIS';

  @override
  String get chatbotWelcome => 'I am ANIS, your travel assistant';

  @override
  String get chatbotHelp => 'Ask me anything about your next trip.';

  @override
  String get chatbotSuggestion1 => 'Plan 5 days in Cairo';

  @override
  String get chatbotSuggestion2 => 'Plan a cultural tour in Luxor';

  @override
  String get chatbotSuggestion3 => 'Which beaches near Hurghada are the best?';

  @override
  String get chatbotClearTitle => 'Delete this conversation?';

  @override
  String get chatbotClearMessage =>
      'All messages are deleted. This cannot be undone.';

  @override
  String get chatbotTypeMessage => 'Write a message';

  @override
  String get nearbyTitle => 'Nearby places';

  @override
  String get nearbyGettingLocation => 'Finding out where you are...';

  @override
  String get nearbyFindingPlaces => 'Looking for places around you...';

  @override
  String get nearbyPermissionTitle => 'What is around you?';

  @override
  String get nearbyPermissionDesc =>
      'Rahhala needs your location to show cafes, restaurants and sights nearby.';

  @override
  String get nearbyAllowAccess => 'Allow location';

  @override
  String get nearbyLoginRequired => 'Log in to see what is around you';

  @override
  String get nearbyLoginMessage => 'Nearby places need an account.';

  @override
  String get nearbyPermDenied => 'Rahhala may not use your location';

  @override
  String get nearbyPermPermanentDenied =>
      'Allow location for Rahhala in the settings of the phone, then come back.';

  @override
  String nearbyPlacesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places nearby',
      one: '1 place nearby',
    );
    return '$_temp0';
  }

  @override
  String get nearbyNoPlaces => 'No places of this kind around you';

  @override
  String get nearbyCategoryAll => 'All';

  @override
  String get tripHistoryTitle => 'Planned trips';

  @override
  String get tripHistoryNoPlans => 'No trips yet';

  @override
  String get tripHistoryNoPlansDesc =>
      'Choose one of the two ways above. The plan stays on this phone, also without internet.';

  @override
  String tripHistoryDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String tripHistoryCreated(String timeAgo) {
    return 'Planned $timeAgo';
  }

  @override
  String get tripInfoWhereToGo => 'Where do you want to go?';

  @override
  String get tripInfoSelectCountry => 'Select a country';

  @override
  String get tripInfoWhenToGo => 'In which season?';

  @override
  String get tripBudgetTitle => 'What is your budget?';

  @override
  String get tripBudgetLess5000 => 'Less than 5,000 EGP';

  @override
  String get tripBudgetFrom5kTo10k => '5,000 to 10,000 EGP';

  @override
  String get tripBudgetFrom10kTo15k => '10,000 to 15,000 EGP';

  @override
  String get tripBudgetFrom15kTo20k => '15,000 to 20,000 EGP';

  @override
  String get tripBudgetMoreThan20k => 'More than 20,000 EGP';

  @override
  String get tripInterestsTitle => 'What do you like?';

  @override
  String get tripInterestNature => 'Nature';

  @override
  String get tripInterestAdventure => 'Adventure';

  @override
  String get tripInterestRelaxation => 'Relaxation';

  @override
  String get tripInterestHistorical => 'Historical sites';

  @override
  String get tripInterestMorning => 'Morning activities';

  @override
  String get tripInterestNight => 'Night life';

  @override
  String get tripInterestShopping => 'Shopping';

  @override
  String get tripInterestHiddenGems => 'Hidden gems';

  @override
  String get commonNext => 'Next';

  @override
  String get customTripWhereToGo => 'Where do you want to go?';

  @override
  String get customTripSelectGovernorate => 'Select a governorate';

  @override
  String get customTripHowManyDays => 'How many days?';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileFullName => 'Full name';

  @override
  String get editProfileEmail => 'Email';

  @override
  String get editProfileBirthDate => 'Date of birth';

  @override
  String get editProfileBirthDateHint => 'Choose a date';

  @override
  String get editProfileGender => 'Gender';

  @override
  String get editProfileGenderHint => 'Choose';

  @override
  String get editProfileGenderMale => 'Male';

  @override
  String get editProfileGenderFemale => 'Female';

  @override
  String get editProfileGenderOther => 'Other';

  @override
  String get editProfilePhone => 'Phone number';

  @override
  String get editProfileCountry => 'Country';

  @override
  String get editProfileCountryHint => 'Select your country';

  @override
  String get editProfileSearchCountry => 'Search for a country';

  @override
  String get editProfileSaveChanges => 'Save the changes';

  @override
  String get editProfileSaving => 'Saving...';

  @override
  String get editProfileChooseGallery => 'Choose from gallery';

  @override
  String get editProfileTakePhoto => 'Take a photo';

  @override
  String get editProfileSaved => 'Saved';

  @override
  String get editProfileUpdated => 'Updated';

  @override
  String get favouritesTitle => 'Your favourites';

  @override
  String get favouritesSubtitle => 'The places you want to remember';

  @override
  String get favouritesEmpty => 'No favourites yet';

  @override
  String favouritesSavedOn(Object date) {
    return 'Saved on $date';
  }

  @override
  String get homeLoadingMorePlaces => 'Loading more places...';

  @override
  String get homeNoPlaces => 'No places at the moment';

  @override
  String get homeLoadMoreError =>
      'Could not load more places. Please try again.';

  @override
  String get homeFavouriteError =>
      'Could not update your favourites. Please try again.';

  @override
  String get reviewSubmitTitle => 'How was it?';

  @override
  String get reviewHint => 'What should others know?';

  @override
  String get reviewUpdateHint => 'What should others know?';

  @override
  String get reviewEditTitle => 'Edit your review';

  @override
  String get reviewUpdate => 'Save';

  @override
  String get reviewSelectRating => 'Choose the number of stars first.';

  @override
  String get reviewEnterComment => 'Please write a few words.';

  @override
  String get reviewSubmit => 'Send';

  @override
  String get reviewDeleteTitle => 'Delete your review?';

  @override
  String get reviewDeleteMessage => 'This cannot be undone.';

  @override
  String get reviewEditTooltip => 'Edit review';

  @override
  String get reviewDeleteTooltip => 'Delete review';

  @override
  String get imageSearchHint => 'Search with a photo';

  @override
  String get imageSearchSearching => 'Searching...';

  @override
  String get imageSearchMatchingPlaces => 'Similar places';

  @override
  String get imageSearchNoMatches => 'No similar places found';

  @override
  String get imageSearchTryAnotherImage => 'Try another photo';

  @override
  String get tripLoadingSubtitle => 'Planning your trip';

  @override
  String get tripLoadingPreference => 'Reading your answers...';

  @override
  String get tripLoadingHiddenGems => 'Looking for special places...';

  @override
  String get tripLoadingItinerary => 'Putting the days together...';

  @override
  String get tripLoadingExperiences => 'Adding times and costs...';

  @override
  String get tripLoadingAlmostReady => 'Almost ready...';

  @override
  String get errorNetwork =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout => 'This took too long. Please try again.';

  @override
  String get errorSessionExpired => 'Please log in again to continue.';

  @override
  String get errorForbidden => 'Your account may not do this.';

  @override
  String get errorNotFound => 'This is no longer available.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get errorParsing => 'The answer could not be read. Please try again.';

  @override
  String get errorCancelled => 'The request was cancelled.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorValidation => 'Please check what you entered.';

  @override
  String get errorLoginMissingToken => 'Login failed. Please try again.';

  @override
  String get errorSessionSaveFailed =>
      'The login could not be saved on this phone. Please try again.';

  @override
  String get errorImageSearchFailed =>
      'Could not search with this image. Please try another photo.';

  @override
  String get errorCameraUnavailable =>
      'The camera could not be opened. Please try again.';

  @override
  String get errorGalleryUnavailable =>
      'The photos could not be opened. Please try again.';

  @override
  String get errorProfileLoadFailed =>
      'Your profile could not be loaded. Please try again.';

  @override
  String get errorProfileSaveFailed =>
      'Your changes could not be saved. Please try again.';

  @override
  String get errorPhotoUploadFailed =>
      'The photo could not be uploaded. Please try again.';

  @override
  String get errorTripsLoadFailed => 'Your trips could not be loaded.';

  @override
  String get errorTripDetailsLoadFailed => 'This trip could not be loaded.';

  @override
  String get errorTripRegenerateFailed => 'Another version could not be made.';

  @override
  String get errorTripSaveFailed => 'The trip could not be saved.';

  @override
  String get errorPlaceDetailsLoadFailed =>
      'This place could not be loaded. Please try again.';

  @override
  String get errorLocationServiceDisabled =>
      'Turn on location on your phone first.';

  @override
  String get errorLocationUnavailable =>
      'We could not find out where you are. Please try again.';

  @override
  String get validationNameRequired => 'Please enter your name.';

  @override
  String get validationNameTooShort => 'The name needs at least 3 letters.';

  @override
  String get validationEmailRequired => 'Please enter your email address.';

  @override
  String get validationEmailInvalid => 'This email address is not complete.';

  @override
  String get validationPhoneRequired => 'Please enter your phone number.';

  @override
  String get validationPhoneInvalid => 'This phone number is not complete.';

  @override
  String get validationPasswordTooShort =>
      'The password needs at least 8 characters.';

  @override
  String get validationPasswordUppercase => 'Add an uppercase letter.';

  @override
  String get validationPasswordLowercase => 'Add a lowercase letter.';

  @override
  String get validationPasswordNumber => 'Add a number.';

  @override
  String get validationPasswordSpecial => 'Add a symbol such as ! or @.';

  @override
  String get validationConfirmPasswordRequired =>
      'Please enter the password again.';

  @override
  String get validationPasswordsMismatch => 'The passwords are not the same.';

  @override
  String get favouritesLoginRequired => 'Log in to see your favourites.';

  @override
  String get favouritesRemoved => 'Removed from favourites.';

  @override
  String get favouritesRemoveFailed =>
      'This place could not be removed. Please try again.';

  @override
  String get reviewSubmitted => 'Thank you for your review.';

  @override
  String get reviewUpdated => 'Your review was changed.';

  @override
  String get reviewDeleted => 'Your review was deleted.';

  @override
  String get reviewLoginRequired => 'Log in to write a review.';

  @override
  String get reviewUpdateFailed =>
      'Your review could not be changed. Please try again.';

  @override
  String get reviewDeleteFailed =>
      'Your review could not be deleted. Please try again.';

  @override
  String get tripNavGpsDisabled => 'Turn on location on your phone first.';

  @override
  String get tripNavPermissionDenied => 'Guidance needs to know where you are.';

  @override
  String get tripNavPermissionDeniedForever =>
      'Allow location for Rahhala in the settings.';

  @override
  String get tripNavLiveUpdatesFailed =>
      'Your position is not updated at the moment.';

  @override
  String get tripNavNoRoute =>
      'No way was found. Check the connection and try again.';

  @override
  String get tripNavLocationUnavailable =>
      'We could not find out where you are.';

  @override
  String get tripNavArrived => 'You have reached the last stop of the day.';

  @override
  String get tripNavNextLegFailed =>
      'The way to the next stop could not be loaded.';

  @override
  String get tripNavRouteRecalculated => 'Here is a new way.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'Install the new version of Rahhala to go on.';

  @override
  String get updateNow => 'Update now';

  @override
  String get maintenanceTitle => 'Under maintenance';

  @override
  String get maintenanceMessage =>
      'We are making improvements. Please come back soon.';

  @override
  String get a11yNavProfile => 'Profile';

  @override
  String get a11yOpenAssistant => 'Ask ANIS, the travel assistant';

  @override
  String get a11yProfilePhoto => 'Profile photo';

  @override
  String get tripDetailsSave => 'Save to my account';

  @override
  String get tripDetailsSaving => 'Saving...';

  @override
  String get tripDetailsSaved => 'The trip is in your account.';

  @override
  String get tripDetailsRegenerateTitle => 'Make another version';

  @override
  String get tripDetailsRegenerateBody =>
      'All days are planned again. You can bring the current version back afterwards.';

  @override
  String get tripDetailsRegenerate => 'Plan again';

  @override
  String get tripDetailsRegenerated => 'Here is another version.';

  @override
  String get tripDetailsBudgetTips => 'Saving money';

  @override
  String get tripDetailsTravelTips => 'Good to know';

  @override
  String get tripDetailsEmergencyContacts => 'Emergency numbers';

  @override
  String tripDetailsDay(int day) {
    return 'Day $day';
  }

  @override
  String tripDetailsTotalCost(String cost) {
    return 'About $cost';
  }

  @override
  String get tripNavFollowRoute => 'Follow the route';

  @override
  String tripNavContinueFor(String distance) {
    return '$distance to the next turn';
  }

  @override
  String get tripNavRecenter => 'Show where I am';

  @override
  String get tripNavRerouting => 'Looking for a new way...';

  @override
  String get tripNavStart => 'Start guidance';

  @override
  String get tripNavEnd => 'Stop guidance';

  @override
  String get tripNavMute => 'Turn the voice off';

  @override
  String get tripNavUnmute => 'Turn the voice on';

  @override
  String get nearbyOpenNow => 'Open now';

  @override
  String get nearbyClosed => 'Closed';

  @override
  String get nearbyCategoryRestaurant => 'Restaurant';

  @override
  String get nearbyCategoryCafe => 'Cafe';

  @override
  String get nearbyCategoryShopping => 'Shopping';

  @override
  String get nearbyCategoryEmergency => 'Emergency';

  @override
  String get nearbyCategorySupermarket => 'Supermarket';

  @override
  String get commonUndo => 'Undo';

  @override
  String get errorTripNotCreated =>
      'We could not make a plan this time. Please try again.';

  @override
  String get tripStillPreparingTitle => 'We are still working on your trip';

  @override
  String get tripStillPreparingBody =>
      'You will find the plan under Trips when it is ready.';

  @override
  String get tripReady => 'Your trip is ready';

  @override
  String get tripOpen => 'Open';

  @override
  String get tripDetailsInAccount => 'Saved to your account';

  @override
  String get tripHistoryOffline =>
      'Showing the trips on this phone. We could not reach your account.';

  @override
  String get tripHistoryOnThisPhone => 'Only on this phone';

  @override
  String get tripHistoryDeleted => 'Trip deleted';

  @override
  String get tripAnotherPreparing =>
      'Your answers stay here. Start this trip when the other one is ready.';

  @override
  String get tripDetailsRestorePrevious => 'Bring back the previous version';

  @override
  String get appearanceSystem => 'Same as the phone';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get linkOpenFailed => 'No app on this phone can open this.';

  @override
  String get openSettings => 'Settings';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String dayAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String distanceMeters(String meters) {
    return '$meters m';
  }

  @override
  String distanceKilometers(String kilometers) {
    return '$kilometers km';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get navFavourites => 'Favourites';

  @override
  String get navNearby => 'Nearby';

  @override
  String get navTrips => 'Trips';

  @override
  String get authAccountCreated => 'Your account is ready.';

  @override
  String get authCheckingCode => 'Checking the code...';

  @override
  String get authCodeHint =>
      'The code can take a minute. Look in the spam folder too.';

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String authCodeSentTo(String email) {
    return 'We sent a code to $email.';
  }

  @override
  String get authContinueAsGuest => 'Continue as guest';

  @override
  String get authLogInOrSignUp => 'Log in or sign up';

  @override
  String get authPasswordChanged => 'Your password was changed.';

  @override
  String get validationCountryRequired => 'Please choose a country.';

  @override
  String get homeTitle => 'Where to next?';

  @override
  String get homeSearchHint => 'Search for a place or country';

  @override
  String get homeClearSearch => 'Clear the search';

  @override
  String get homeLoadFailed => 'The places could not be loaded.';

  @override
  String get homeNoMatches => 'No matching places';

  @override
  String get homeNoMatchesHint => 'Try another word or choose all countries.';

  @override
  String get homeShowAllPlaces => 'Show all places';

  @override
  String homePlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get favouritesLoginToSave => 'Log in to keep your favourite places.';

  @override
  String get favouritesGuestTitle => 'Keep the places you like';

  @override
  String get favouritesGuestMessage =>
      'With an account, your favourite places are on every phone you use.';

  @override
  String get favouritesEmptyHint =>
      'Tap the heart on a place to find it here again.';

  @override
  String get favouritesExplore => 'Explore places';

  @override
  String placeAddFavourite(String name) {
    return 'Add $name to favourites';
  }

  @override
  String placeRemoveFavourite(String name) {
    return 'Remove $name from favourites';
  }

  @override
  String get placeActivities => 'Things to do';

  @override
  String get placeHotels => 'Hotels';

  @override
  String get placeRestaurants => 'Restaurants';

  @override
  String get placeReviews => 'Reviews';

  @override
  String get placeNoReviews => 'No reviews yet. Be the first to write one.';

  @override
  String ratingOutOfFive(String rating) {
    return '$rating out of 5 stars';
  }

  @override
  String ratingGive(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String ratingBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get reviewSending => 'Sending...';

  @override
  String nearbyDirectionsTo(String name) {
    return 'Directions to $name';
  }

  @override
  String get nearbyRefresh => 'Search again';

  @override
  String get nearbyYouAreHere => 'You are here';

  @override
  String get profileLogoutNote => 'Your trips in the account stay safe.';

  @override
  String get profileDeleteAccountNote =>
      'Your account and everything in it are deleted, also the trips on this phone. This cannot be undone.';

  @override
  String get profileAccountDeleted => 'Your account was deleted.';

  @override
  String get profileLicences => 'Open source licences';

  @override
  String get profileGuestTitle => 'You are here as a guest';

  @override
  String get profileGuestMessage =>
      'Log in to keep your trips and favourite places in an account.';

  @override
  String get editProfileChangePhoto => 'Change photo';

  @override
  String get editProfileDiscardTitle => 'Leave without saving?';

  @override
  String get editProfileDiscard => 'Leave';

  @override
  String get chatbotSend => 'Send';

  @override
  String get chatbotTyping => 'ANIS is writing';

  @override
  String get chatbotSuggestion4 => 'Plan a local food tour in Alexandria';

  @override
  String get chatbotSuggestion5 => 'Plan a weekend on a small budget';

  @override
  String get chatbotSuggestion6 => 'When is the best time to visit Siwa?';

  @override
  String get chatbotSuggestion7 => 'Suggest a trip that suits children';

  @override
  String get chatbotSuggestion8 => 'What should I pack for the desert?';

  @override
  String get chatbotSuggestion9 => 'Suggest quiet places away from the crowds';

  @override
  String get tripsTitle => 'My trips';

  @override
  String get tripsSubtitle => 'Plan the next one';

  @override
  String get tripsGuestNote => 'These trips are only on this phone.';

  @override
  String tripDelete(String name) {
    return 'Delete the trip to $name';
  }

  @override
  String tripStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get tripPlanIt => 'Plan my trip';

  @override
  String get tripFewerDays => 'One day less';

  @override
  String get tripMoreDays => 'One day more';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get seasonWinterMonths => 'December to February';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSpringMonths => 'March to May';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonSummerMonths => 'June to August';

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonAutumnMonths => 'September to November';

  @override
  String get tripInterestsHint => 'Choose one or more.';

  @override
  String get tripLoadingLeaveHint =>
      'This can take a minute. You can leave this page; we tell you when the plan is ready.';

  @override
  String get tripShare => 'Share the plan';

  @override
  String tripShareTitle(String destination, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$destination: $_temp0';
  }

  @override
  String get tripMore => 'More';

  @override
  String get tripMakingNewVersion => 'Making another version';

  @override
  String get tripLoginToSave => 'Log in to save it to an account';

  @override
  String get tripStartDate => 'Start date';

  @override
  String get tripChooseStart => 'When do you leave?';

  @override
  String get tripChooseStartHint => 'Add a date to see the plan day by day.';

  @override
  String get tripChangeDate => 'Change the date';

  @override
  String get tripRemoveDate => 'Remove the date';

  @override
  String tripDateRange(String first, String last) {
    return '$first – $last';
  }

  @override
  String tripStartsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starts in $days days',
      one: 'Starts tomorrow',
    );
    return '$_temp0';
  }

  @override
  String tripTodayIsDay(int day) {
    return 'Today is day $day';
  }

  @override
  String get tripIsOver => 'This trip is over';

  @override
  String tripStopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
    );
    return '$_temp0';
  }

  @override
  String tripStopsVisited(int done, int total) {
    return '$done of $total visited';
  }

  @override
  String get tripStopVisited => 'Visited';

  @override
  String get tripStopDirections => 'Directions';

  @override
  String tripTransport(String method, String from, String to) {
    return '$method from $from to $to';
  }

  @override
  String get tripOpenRouteMap => 'Open the map of this day';

  @override
  String get tripCall => 'Call';

  @override
  String get packingTitle => 'Packing list';

  @override
  String get packingEmptyHint => 'Write down what to take with you.';

  @override
  String packingProgress(int packed, int total) {
    return '$packed of $total packed';
  }

  @override
  String get packingDone => 'Everything is packed';

  @override
  String get packingAddLabel => 'What do you want to take?';

  @override
  String get packingAdd => 'Add';

  @override
  String get packingAddAll => 'Add all';

  @override
  String get packingIdeas => 'Ideas for this trip';

  @override
  String packingAlreadyThere(String name) {
    return '$name is already in the list.';
  }

  @override
  String packingRemove(String name) {
    return 'Remove $name';
  }

  @override
  String packingRemoved(String name) {
    return '$name removed';
  }

  @override
  String get packingDocuments => 'Passport or ID';

  @override
  String get packingMoney => 'Cash and cards';

  @override
  String get packingCharger => 'Phone charger';

  @override
  String get packingPowerBank => 'Power bank';

  @override
  String get packingMedicines => 'Medicines';

  @override
  String get packingClothes => 'Clothes';

  @override
  String get packingWalkingShoes => 'Walking shoes';

  @override
  String get packingToiletries => 'Toiletries';

  @override
  String get packingJacket => 'Warm jacket';

  @override
  String get packingUmbrella => 'Umbrella';

  @override
  String get packingSunscreen => 'Sunscreen';

  @override
  String get packingHat => 'Hat and sunglasses';

  @override
  String get packingSwimwear => 'Swimwear';

  @override
  String get packingBookingCopies => 'Copies of bookings';

  @override
  String get packingPlugAdapter => 'Plug adapter';

  @override
  String tripNavNextStop(String name) {
    return 'Next stop: $name';
  }

  @override
  String get timeMorning => 'Morning';

  @override
  String get timeNoon => 'Noon';

  @override
  String get timeAfternoon => 'Afternoon';

  @override
  String get timeEvening => 'Evening';

  @override
  String get timeNight => 'Night';

  @override
  String get wayWalk => 'Walk';

  @override
  String get wayTaxi => 'Taxi';

  @override
  String get wayCar => 'Car';

  @override
  String get wayBus => 'Bus';

  @override
  String get wayMetro => 'Metro';

  @override
  String get wayTrain => 'Train';

  @override
  String get wayBoat => 'Boat';

  @override
  String get wayFlight => 'Flight';
}
