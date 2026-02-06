// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AgroTrade';

  @override
  String get appTagline => 'Connecting Farmers, Buyers & Helpers';

  @override
  String get home => 'Home';

  @override
  String get hello => 'Hello';

  @override
  String get recentOrders => 'Recent Listings';

  @override
  String get noRecentOrders => 'No recent listings found';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get editProfile => 'Edit Profile Information';

  @override
  String get bankDetails => 'Bank Account Details';

  @override
  String get orders => 'Orders';

  @override
  String get myFarms => 'My Farms / Manage Addresses';

  @override
  String get myFavouriteWaste => 'My Favourite Waste';

  @override
  String get notifications => 'Notifications';

  @override
  String get help => 'Help';

  @override
  String get logout => 'Logout';

  @override
  String get helperDashboard => 'Helper Dashboard';

  @override
  String get registerFarmer => 'Register Farmer';

  @override
  String get sessionExpired => 'Session expired. Please login again.';

  @override
  String get failedToLoadHelper => 'Failed to load helper data';

  @override
  String get noFarmersFound => 'No farmers found';

  @override
  String get searchByNameOrPhone => 'Search by name or phone';

  @override
  String get selectTaluka => 'Select Taluka';

  @override
  String get allTalukas => 'All Talukas';

  @override
  String get phone => 'Phone';

  @override
  String get notAvailable => 'N/A';

  @override
  String get taluka => 'Taluka';

  @override
  String get addListing => 'Add Listing';

  @override
  String get viewListings => 'View Listings';

  @override
  String get listingAddedSuccess => 'Listing added successfully';

  @override
  String get addCrop => 'Add Crop';

  @override
  String get farm => 'Farm';

  @override
  String get wasteType => 'Waste Type';

  @override
  String get wasteSource => 'Waste Source';

  @override
  String get wasteItem => 'Waste Item';

  @override
  String get weight => 'Weight';

  @override
  String get unit => 'Unit';

  @override
  String get priceLabel => 'Price (₹)';

  @override
  String get pickImage => 'Pick Image';

  @override
  String get createListing => 'Create Listing';

  @override
  String get required => 'Required';

  @override
  String get selectAllFields => 'Please select all fields';

  @override
  String get createListingFailed => 'Create listing failed';

  @override
  String get invalidNumber => 'Please enter a valid number';

  @override
  String get myListings => 'My Listings';

  @override
  String get noListingsFound => 'No listings found';

  @override
  String get deleteListing => 'Delete Listing';

  @override
  String get deleteListingConfirm => 'Are you sure you want to delete this listing?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get type => 'Type';

  @override
  String get source => 'Source';

  @override
  String get quantity => 'Quantity';

  @override
  String get price => 'Price';

  @override
  String minWeightError(Object minKg) {
    return 'Minimum quantity is $minKg kg';
  }

  @override
  String get pricePerKgLabel => 'Price (₹ / kg)';

  @override
  String get priceAutoCalculated => 'Price is calculated automatically';

  @override
  String get invalidPrice => 'Price must be greater than 0';

  @override
  String get buyerRequirements => 'Buyer Requirements';

  @override
  String get noBuyerRequirements => 'No buyer requirements found';

  @override
  String get buyer => 'Buyer';

  @override
  String get individual => 'Individual';

  @override
  String get requirement => 'Requirement';

  @override
  String get quantityShort => 'Qty';

  @override
  String get postedOn => 'Posted on';

  @override
  String get editDob => 'Edit Date of Birth';

  @override
  String get day => 'Day';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get saveDob => 'Save DOB';

  @override
  String get selectCompleteDob => 'Select complete DOB';

  @override
  String get ageRangeError => 'Age must be between 18 and 75 years';

  @override
  String get farmerRegistration => 'Farmer Registration';

  @override
  String get basicDetails => 'Basic Details';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get firstNameRequired => 'First name is required';

  @override
  String get lastNameRequired => 'Last name is required';

  @override
  String get minTwoChars => 'Minimum 2 characters required';

  @override
  String get onlyAlphabets => 'Only alphabets allowed';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get completeAllFields => 'Please complete all fields';

  @override
  String get next => 'Next';

  @override
  String get register => 'Register';

  @override
  String get login => 'Already a user? Login';

  @override
  String get selectLanguage => 'Language';

  @override
  String get selectRoleTitle => 'Select Your Role';

  @override
  String get whoAreYou => 'Who are you?';

  @override
  String get chooseRoleSubtitle => 'Choose the role that best describes you';

  @override
  String get farmer => 'Farmer';

  @override
  String get farmerSubtitle => 'Sell crops & agricultural waste';

  @override
  String get buyerSubtitle => 'Buy directly from farmers';

  @override
  String get helper => 'Helper';

  @override
  String get helperSubtitle => 'Assist farmers and buyers';

  @override
  String get alreadyUserLogin => 'Already a user? Login';

  @override
  String roleComingSoon(String role) {
    return '$role role coming soon';
  }

  @override
  String get farmAddressTitle => 'Farm Address';

  @override
  String get farmFullAddress => 'Farm Full Address';

  @override
  String get addressRequired => 'Address required';

  @override
  String get pincode => 'Pincode';

  @override
  String get pincodeRequired => 'Pincode required';

  @override
  String get invalidPincode => 'Enter valid 6-digit pincode';

  @override
  String get selectState => 'Select State';

  @override
  String get selectDistrict => 'Select District';

  @override
  String get loadingStates => 'Loading states...';

  @override
  String get loadingDistricts => 'Loading districts...';

  @override
  String get loadingTalukas => 'Loading talukas...';

  @override
  String get continueButton => 'Continue';

  @override
  String get buyerDetailsTitle => 'Buyer Details';

  @override
  String get buyerType => 'Buyer Type';

  @override
  String get companyDetails => 'Company Details';

  @override
  String get companyName => 'Company Name';

  @override
  String get gstinNumber => 'GSTIN Number';

  @override
  String get companyAddress => 'Company Address';

  @override
  String get companyPincode => 'Company Pincode';

  @override
  String get invalidPincodeGeneric => 'Invalid pincode';

  @override
  String get selectBuyerType => 'Select buyer type';

  @override
  String get company => 'Company';

  @override
  String get startup => 'Startup';

  @override
  String get gstin => 'GSTIN Number';

  @override
  String get gstinRequired => 'GSTIN is required';

  @override
  String get invalidGstin => 'Invalid GSTIN';

  @override
  String get deliveryAddress => 'Delivery Address';

  @override
  String get city => 'City';

  @override
  String get failedToLoadStates => 'Failed to load states';

  @override
  String get helperDetails => 'Helper Details';

  @override
  String get helperAddress => 'Helper Address';

  @override
  String get fullAddress => 'Full Address';

  @override
  String get otpFailed => 'OTP verification failed';

  @override
  String get phoneAuthFailed => 'Phone verification failed';

  @override
  String get registrationFailed => 'Registration failed';

  @override
  String get otpVerificationTitle => 'OTP Verification';

  @override
  String get verificationCodeTitle => 'Verification Code';

  @override
  String get otpSubtitleSend => 'We will send a one time password';

  @override
  String get otpSubtitleVerify => 'Enter the 6-digit code sent to your phone';

  @override
  String get phoneHint => 'Enter phone number';

  @override
  String get otpHint => 'Enter OTP';
}
