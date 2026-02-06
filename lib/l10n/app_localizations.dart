import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('mr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AgroTrade'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Connecting Farmers, Buyers & Helpers'**
  String get appTagline;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @recentOrders.
  ///
  /// In en, this message translates to:
  /// **'Recent Listings'**
  String get recentOrders;

  /// No description provided for @noRecentOrders.
  ///
  /// In en, this message translates to:
  /// **'No recent listings found'**
  String get noRecentOrders;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile Information'**
  String get editProfile;

  /// No description provided for @bankDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank Account Details'**
  String get bankDetails;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @myFarms.
  ///
  /// In en, this message translates to:
  /// **'My Farms / Manage Addresses'**
  String get myFarms;

  /// No description provided for @myFavouriteWaste.
  ///
  /// In en, this message translates to:
  /// **'My Favourite Waste'**
  String get myFavouriteWaste;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @helperDashboard.
  ///
  /// In en, this message translates to:
  /// **'Helper Dashboard'**
  String get helperDashboard;

  /// No description provided for @registerFarmer.
  ///
  /// In en, this message translates to:
  /// **'Register Farmer'**
  String get registerFarmer;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please login again.'**
  String get sessionExpired;

  /// No description provided for @failedToLoadHelper.
  ///
  /// In en, this message translates to:
  /// **'Failed to load helper data'**
  String get failedToLoadHelper;

  /// No description provided for @noFarmersFound.
  ///
  /// In en, this message translates to:
  /// **'No farmers found'**
  String get noFarmersFound;

  /// No description provided for @searchByNameOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchByNameOrPhone;

  /// No description provided for @selectTaluka.
  ///
  /// In en, this message translates to:
  /// **'Select Taluka'**
  String get selectTaluka;

  /// No description provided for @allTalukas.
  ///
  /// In en, this message translates to:
  /// **'All Talukas'**
  String get allTalukas;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @taluka.
  ///
  /// In en, this message translates to:
  /// **'Taluka'**
  String get taluka;

  /// No description provided for @addListing.
  ///
  /// In en, this message translates to:
  /// **'Add Listing'**
  String get addListing;

  /// No description provided for @viewListings.
  ///
  /// In en, this message translates to:
  /// **'View Listings'**
  String get viewListings;

  /// No description provided for @listingAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Listing added successfully'**
  String get listingAddedSuccess;

  /// No description provided for @addCrop.
  ///
  /// In en, this message translates to:
  /// **'Add Crop'**
  String get addCrop;

  /// No description provided for @farm.
  ///
  /// In en, this message translates to:
  /// **'Farm'**
  String get farm;

  /// No description provided for @wasteType.
  ///
  /// In en, this message translates to:
  /// **'Waste Type'**
  String get wasteType;

  /// No description provided for @wasteSource.
  ///
  /// In en, this message translates to:
  /// **'Waste Source'**
  String get wasteSource;

  /// No description provided for @wasteItem.
  ///
  /// In en, this message translates to:
  /// **'Waste Item'**
  String get wasteItem;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price (₹)'**
  String get priceLabel;

  /// No description provided for @pickImage.
  ///
  /// In en, this message translates to:
  /// **'Pick Image'**
  String get pickImage;

  /// No description provided for @createListing.
  ///
  /// In en, this message translates to:
  /// **'Create Listing'**
  String get createListing;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @selectAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please select all fields'**
  String get selectAllFields;

  /// No description provided for @createListingFailed.
  ///
  /// In en, this message translates to:
  /// **'Create listing failed'**
  String get createListingFailed;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get invalidNumber;

  /// No description provided for @myListings.
  ///
  /// In en, this message translates to:
  /// **'My Listings'**
  String get myListings;

  /// No description provided for @noListingsFound.
  ///
  /// In en, this message translates to:
  /// **'No listings found'**
  String get noListingsFound;

  /// No description provided for @deleteListing.
  ///
  /// In en, this message translates to:
  /// **'Delete Listing'**
  String get deleteListing;

  /// No description provided for @deleteListingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this listing?'**
  String get deleteListingConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @minWeightError.
  ///
  /// In en, this message translates to:
  /// **'Minimum quantity is {minKg} kg'**
  String minWeightError(Object minKg);

  /// No description provided for @pricePerKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Price (₹ / kg)'**
  String get pricePerKgLabel;

  /// No description provided for @priceAutoCalculated.
  ///
  /// In en, this message translates to:
  /// **'Price is calculated automatically'**
  String get priceAutoCalculated;

  /// No description provided for @invalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Price must be greater than 0'**
  String get invalidPrice;

  /// No description provided for @buyerRequirements.
  ///
  /// In en, this message translates to:
  /// **'Buyer Requirements'**
  String get buyerRequirements;

  /// No description provided for @noBuyerRequirements.
  ///
  /// In en, this message translates to:
  /// **'No buyer requirements found'**
  String get noBuyerRequirements;

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer'**
  String get buyer;

  /// No description provided for @individual.
  ///
  /// In en, this message translates to:
  /// **'Individual'**
  String get individual;

  /// No description provided for @requirement.
  ///
  /// In en, this message translates to:
  /// **'Requirement'**
  String get requirement;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantityShort;

  /// No description provided for @postedOn.
  ///
  /// In en, this message translates to:
  /// **'Posted on'**
  String get postedOn;

  /// No description provided for @editDob.
  ///
  /// In en, this message translates to:
  /// **'Edit Date of Birth'**
  String get editDob;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @saveDob.
  ///
  /// In en, this message translates to:
  /// **'Save DOB'**
  String get saveDob;

  /// No description provided for @selectCompleteDob.
  ///
  /// In en, this message translates to:
  /// **'Select complete DOB'**
  String get selectCompleteDob;

  /// No description provided for @ageRangeError.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 18 and 75 years'**
  String get ageRangeError;

  /// No description provided for @farmerRegistration.
  ///
  /// In en, this message translates to:
  /// **'Farmer Registration'**
  String get farmerRegistration;

  /// No description provided for @basicDetails.
  ///
  /// In en, this message translates to:
  /// **'Basic Details'**
  String get basicDetails;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @firstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'First name is required'**
  String get firstNameRequired;

  /// No description provided for @lastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Last name is required'**
  String get lastNameRequired;

  /// No description provided for @minTwoChars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 2 characters required'**
  String get minTwoChars;

  /// No description provided for @onlyAlphabets.
  ///
  /// In en, this message translates to:
  /// **'Only alphabets allowed'**
  String get onlyAlphabets;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @completeAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all fields'**
  String get completeAllFields;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Already a user? Login'**
  String get login;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get selectLanguage;

  /// No description provided for @selectRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Your Role'**
  String get selectRoleTitle;

  /// No description provided for @whoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get whoAreYou;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the role that best describes you'**
  String get chooseRoleSubtitle;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @farmerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sell crops & agricultural waste'**
  String get farmerSubtitle;

  /// No description provided for @buyerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy directly from farmers'**
  String get buyerSubtitle;

  /// No description provided for @helper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get helper;

  /// No description provided for @helperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assist farmers and buyers'**
  String get helperSubtitle;

  /// No description provided for @alreadyUserLogin.
  ///
  /// In en, this message translates to:
  /// **'Already a user? Login'**
  String get alreadyUserLogin;

  /// No description provided for @roleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{role} role coming soon'**
  String roleComingSoon(String role);

  /// No description provided for @farmAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm Address'**
  String get farmAddressTitle;

  /// No description provided for @farmFullAddress.
  ///
  /// In en, this message translates to:
  /// **'Farm Full Address'**
  String get farmFullAddress;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address required'**
  String get addressRequired;

  /// No description provided for @pincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincode;

  /// No description provided for @pincodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Pincode required'**
  String get pincodeRequired;

  /// No description provided for @invalidPincode.
  ///
  /// In en, this message translates to:
  /// **'Enter valid 6-digit pincode'**
  String get invalidPincode;

  /// No description provided for @selectState.
  ///
  /// In en, this message translates to:
  /// **'Select State'**
  String get selectState;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select District'**
  String get selectDistrict;

  /// No description provided for @loadingStates.
  ///
  /// In en, this message translates to:
  /// **'Loading states...'**
  String get loadingStates;

  /// No description provided for @loadingDistricts.
  ///
  /// In en, this message translates to:
  /// **'Loading districts...'**
  String get loadingDistricts;

  /// No description provided for @loadingTalukas.
  ///
  /// In en, this message translates to:
  /// **'Loading talukas...'**
  String get loadingTalukas;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @buyerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buyer Details'**
  String get buyerDetailsTitle;

  /// No description provided for @buyerType.
  ///
  /// In en, this message translates to:
  /// **'Buyer Type'**
  String get buyerType;

  /// No description provided for @companyDetails.
  ///
  /// In en, this message translates to:
  /// **'Company Details'**
  String get companyDetails;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @gstinNumber.
  ///
  /// In en, this message translates to:
  /// **'GSTIN Number'**
  String get gstinNumber;

  /// No description provided for @companyAddress.
  ///
  /// In en, this message translates to:
  /// **'Company Address'**
  String get companyAddress;

  /// No description provided for @companyPincode.
  ///
  /// In en, this message translates to:
  /// **'Company Pincode'**
  String get companyPincode;

  /// No description provided for @invalidPincodeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Invalid pincode'**
  String get invalidPincodeGeneric;

  /// No description provided for @selectBuyerType.
  ///
  /// In en, this message translates to:
  /// **'Select buyer type'**
  String get selectBuyerType;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @startup.
  ///
  /// In en, this message translates to:
  /// **'Startup'**
  String get startup;

  /// No description provided for @gstin.
  ///
  /// In en, this message translates to:
  /// **'GSTIN Number'**
  String get gstin;

  /// No description provided for @gstinRequired.
  ///
  /// In en, this message translates to:
  /// **'GSTIN is required'**
  String get gstinRequired;

  /// No description provided for @invalidGstin.
  ///
  /// In en, this message translates to:
  /// **'Invalid GSTIN'**
  String get invalidGstin;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @failedToLoadStates.
  ///
  /// In en, this message translates to:
  /// **'Failed to load states'**
  String get failedToLoadStates;

  /// No description provided for @helperDetails.
  ///
  /// In en, this message translates to:
  /// **'Helper Details'**
  String get helperDetails;

  /// No description provided for @helperAddress.
  ///
  /// In en, this message translates to:
  /// **'Helper Address'**
  String get helperAddress;

  /// No description provided for @fullAddress.
  ///
  /// In en, this message translates to:
  /// **'Full Address'**
  String get fullAddress;

  /// No description provided for @otpFailed.
  ///
  /// In en, this message translates to:
  /// **'OTP verification failed'**
  String get otpFailed;

  /// No description provided for @phoneAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Phone verification failed'**
  String get phoneAuthFailed;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registrationFailed;

  /// No description provided for @otpVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpVerificationTitle;

  /// No description provided for @verificationCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Code'**
  String get verificationCodeTitle;

  /// No description provided for @otpSubtitleSend.
  ///
  /// In en, this message translates to:
  /// **'We will send a one time password'**
  String get otpSubtitleSend;

  /// No description provided for @otpSubtitleVerify.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your phone'**
  String get otpSubtitleVerify;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get phoneHint;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpHint;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'mr': return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
