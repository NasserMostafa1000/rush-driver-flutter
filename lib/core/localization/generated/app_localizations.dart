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
  /// **'Rush Driver'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Driver app for Rush delivery'**
  String get appTagline;

  /// No description provided for @skeletonHint.
  ///
  /// In en, this message translates to:
  /// **'Architecture skeleton only — features coming next.'**
  String get skeletonHint;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to '**
  String get welcomeTo;

  /// No description provided for @welcomeBrand.
  ///
  /// In en, this message translates to:
  /// **'RUSH'**
  String get welcomeBrand;

  /// No description provided for @welcomeCaptain.
  ///
  /// In en, this message translates to:
  /// **'captain'**
  String get welcomeCaptain;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Deliver orders, earn more, and work on your own schedule.'**
  String get welcomeBody;

  /// No description provided for @featureFlexible.
  ///
  /// In en, this message translates to:
  /// **'Flexible Work'**
  String get featureFlexible;

  /// No description provided for @featureEarnings.
  ///
  /// In en, this message translates to:
  /// **'Higher Earnings'**
  String get featureEarnings;

  /// No description provided for @featureNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby Orders'**
  String get featureNearby;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyHaveAccount;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @onbReceiveEyebrow.
  ///
  /// In en, this message translates to:
  /// **'GO ONLINE. GET ORDERS.'**
  String get onbReceiveEyebrow;

  /// No description provided for @onbReceiveWord.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get onbReceiveWord;

  /// No description provided for @onbDeliverWord.
  ///
  /// In en, this message translates to:
  /// **'Deliver.'**
  String get onbDeliverWord;

  /// No description provided for @onbReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive. Deliver.'**
  String get onbReceiveTitle;

  /// No description provided for @onbReceiveBody.
  ///
  /// In en, this message translates to:
  /// **'Get delivery requests near you and complete them easily.'**
  String get onbReceiveBody;

  /// No description provided for @onbEarnEyebrow.
  ///
  /// In en, this message translates to:
  /// **'DELIVER. EARN. GROW.'**
  String get onbEarnEyebrow;

  /// No description provided for @onbEarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Track. Earn. Repeat.'**
  String get onbEarnTitle;

  /// No description provided for @onbEarnBody.
  ///
  /// In en, this message translates to:
  /// **'Track your deliveries, check your earnings, and grow with every trip.'**
  String get onbEarnBody;

  /// No description provided for @startDelivering.
  ///
  /// In en, this message translates to:
  /// **'Start Delivering'**
  String get startDelivering;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Good to see you again'**
  String get welcomeBack;

  /// No description provided for @signInEyebrow.
  ///
  /// In en, this message translates to:
  /// **'YOUR EVERYDAY DELIVERY PARTNER'**
  String get signInEyebrow;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone, Google, or Apple to start delivering.'**
  String get signInSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your RUSH captain account in a few simple steps.'**
  String get createAccountSubtitle;

  /// No description provided for @newToRush.
  ///
  /// In en, this message translates to:
  /// **'New to RUSH?'**
  String get newToRush;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+971 5X XXX XXXX'**
  String get phoneHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @verifyNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyNumber;

  /// No description provided for @otpEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent by SMS.'**
  String get otpEnterCode;

  /// No description provided for @otpChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get otpChangeNumber;

  /// No description provided for @otpValidFor.
  ///
  /// In en, this message translates to:
  /// **'The code is valid for 5 minutes.'**
  String get otpValidFor;

  /// No description provided for @otpDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive it? Check your signal and number.'**
  String get otpDidntReceive;

  /// No description provided for @otpNeverShare.
  ///
  /// In en, this message translates to:
  /// **'Never share your verification code with anyone.'**
  String get otpNeverShare;

  /// No description provided for @otpDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo code: 123456'**
  String get otpDemoHint;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}'**
  String resendIn(String seconds);

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid UAE mobile number'**
  String get invalidPhone;

  /// No description provided for @phoneUsedByCustomer.
  ///
  /// In en, this message translates to:
  /// **'This number is already registered as a customer account in the Rush app. Use a different number for the driver account.'**
  String get phoneUsedByCustomer;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for this number. Create an account first.'**
  String get accountNotFound;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect'**
  String get invalidOtp;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get uploadPhoto;

  /// No description provided for @motorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get motorcycle;

  /// No description provided for @car.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get car;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get setupTitle;

  /// No description provided for @setupYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get setupYourProfile;

  /// No description provided for @setupStepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String setupStepOf(int step, int total);

  /// No description provided for @setupNiceToMeet.
  ///
  /// In en, this message translates to:
  /// **'Nice to meet you, {name}'**
  String setupNiceToMeet(String name);

  /// No description provided for @setupFewDetails.
  ///
  /// In en, this message translates to:
  /// **'A few details before your first delivery.'**
  String get setupFewDetails;

  /// No description provided for @setupAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a profile photo'**
  String get setupAddPhoto;

  /// No description provided for @setupPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Clear face photo · JPG or PNG'**
  String get setupPhotoHint;

  /// No description provided for @setupNameMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Your name should match your ID. You can update your service area later.'**
  String get setupNameMatchHint;

  /// No description provided for @setupContinueDocuments.
  ///
  /// In en, this message translates to:
  /// **'Continue to documents'**
  String get setupContinueDocuments;

  /// No description provided for @setupCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Your Profile'**
  String get setupCompleteTitle;

  /// No description provided for @setupCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'These details help us verify your account and provide the right services.'**
  String get setupCompleteBody;

  /// No description provided for @setupPersonalPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Photo'**
  String get setupPersonalPhoto;

  /// No description provided for @setupLicence.
  ///
  /// In en, this message translates to:
  /// **'Your licence'**
  String get setupLicence;

  /// No description provided for @setupFrontLicence.
  ///
  /// In en, this message translates to:
  /// **'Front of License'**
  String get setupFrontLicence;

  /// No description provided for @setupYourVehicle.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle'**
  String get setupYourVehicle;

  /// No description provided for @setupVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get setupVehicleNumber;

  /// No description provided for @setupVehicleNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your vehicle number'**
  String get setupVehicleNumberHint;

  /// No description provided for @setupVehiclePhoto.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle'**
  String get setupVehiclePhoto;

  /// No description provided for @setupVehicleImage.
  ///
  /// In en, this message translates to:
  /// **'Image of vehicle'**
  String get setupVehicleImage;

  /// No description provided for @setupPickVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select motorcycle or car'**
  String get setupPickVehicle;

  /// No description provided for @setupEnterPlate.
  ///
  /// In en, this message translates to:
  /// **'Enter your vehicle number'**
  String get setupEnterPlate;

  /// No description provided for @setupVerifyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Verify Your '**
  String get setupVerifyPrefix;

  /// No description provided for @setupVerifyHighlight.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get setupVerifyHighlight;

  /// No description provided for @setupVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'We need to confirm your identity to keep your account safe and secure.'**
  String get setupVerifyBody;

  /// No description provided for @setupNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID Number'**
  String get setupNationalId;

  /// No description provided for @setupNationalIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your national ID number'**
  String get setupNationalIdHint;

  /// No description provided for @setupIdCardPhoto.
  ///
  /// In en, this message translates to:
  /// **'ID Card Photo'**
  String get setupIdCardPhoto;

  /// No description provided for @setupFrontId.
  ///
  /// In en, this message translates to:
  /// **'Front of ID Card'**
  String get setupFrontId;

  /// No description provided for @setupBackId.
  ///
  /// In en, this message translates to:
  /// **'Back of ID card'**
  String get setupBackId;

  /// No description provided for @setupFaceAndPhoto.
  ///
  /// In en, this message translates to:
  /// **'Face & personal photo'**
  String get setupFaceAndPhoto;

  /// No description provided for @setupScanFace.
  ///
  /// In en, this message translates to:
  /// **'Scan your face'**
  String get setupScanFace;

  /// No description provided for @setupLookCamera.
  ///
  /// In en, this message translates to:
  /// **'Look at the camera'**
  String get setupLookCamera;

  /// No description provided for @setupUploadPersonal.
  ///
  /// In en, this message translates to:
  /// **'Upload personal Photo'**
  String get setupUploadPersonal;

  /// No description provided for @setupPendingApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get setupPendingApprovalTitle;

  /// No description provided for @setupPendingApprovalBody.
  ///
  /// In en, this message translates to:
  /// **'Your registration is complete and under review. We will send you a notification once you are approved.'**
  String get setupPendingApprovalBody;

  /// No description provided for @setupPendingApprovalGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get setupPendingApprovalGotIt;

  /// No description provided for @setupEnterNationalId.
  ///
  /// In en, this message translates to:
  /// **'Enter your national ID number'**
  String get setupEnterNationalId;

  /// No description provided for @setupUploadingDocsWait.
  ///
  /// In en, this message translates to:
  /// **'Uploading ID photos… please wait'**
  String get setupUploadingDocsWait;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeLetsGetMoving.
  ///
  /// In en, this message translates to:
  /// **'LET\'S GET MOVING'**
  String get homeLetsGetMoving;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'{period}, {name}.'**
  String homeGreeting(String period, String name);

  /// No description provided for @homeGreetingHint.
  ///
  /// In en, this message translates to:
  /// **'Your next opportunity is around the corner.'**
  String get homeGreetingHint;

  /// No description provided for @homeMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get homeMorning;

  /// No description provided for @homeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get homeAfternoon;

  /// No description provided for @homeEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get homeEvening;

  /// No description provided for @homeYoureOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re online'**
  String get homeYoureOnline;

  /// No description provided for @homeYoureOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get homeYoureOffline;

  /// No description provided for @homeOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Ready to receive offers.'**
  String get homeOnlineHint;

  /// No description provided for @homeOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'Go online to receive delivery offers.'**
  String get homeOfflineHint;

  /// No description provided for @homeMapPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Nasr City, Cairo'**
  String get homeMapPlaceholder;

  /// No description provided for @homeNewOffer.
  ///
  /// In en, this message translates to:
  /// **'New delivery offer'**
  String get homeNewOffer;

  /// No description provided for @homeExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String homeExpiresIn(String time);

  /// No description provided for @homePickup.
  ///
  /// In en, this message translates to:
  /// **'PICKUP'**
  String get homePickup;

  /// No description provided for @homeDropOff.
  ///
  /// In en, this message translates to:
  /// **'DROP-OFF {n}'**
  String homeDropOff(int n);

  /// No description provided for @homeTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get homeTotalDistance;

  /// No description provided for @homePickupTime.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get homePickupTime;

  /// No description provided for @homeYoullEarn.
  ///
  /// In en, this message translates to:
  /// **'You\'ll earn'**
  String get homeYoullEarn;

  /// No description provided for @homeDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get homeDecline;

  /// No description provided for @homeAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get homeAccept;

  /// No description provided for @homeNoOffers.
  ///
  /// In en, this message translates to:
  /// **'No offers right now'**
  String get homeNoOffers;

  /// No description provided for @homeNoOffersHint.
  ///
  /// In en, this message translates to:
  /// **'Stay online — new deliveries will appear here.'**
  String get homeNoOffersHint;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// No description provided for @homeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get homeLanguage;

  /// No description provided for @homeSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get homeSupport;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeOnlineBlocked.
  ///
  /// In en, this message translates to:
  /// **'Complete verification and add a vehicle before going online.'**
  String get homeOnlineBlocked;

  /// No description provided for @preferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get preferredLanguage;

  /// No description provided for @preferredLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'App language and notifications.'**
  String get preferredLanguageHint;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @englishDirectionHint.
  ///
  /// In en, this message translates to:
  /// **'English · Left to right'**
  String get englishDirectionHint;

  /// No description provided for @arabicDirectionHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic · Right to left'**
  String get arabicDirectionHint;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @homeActiveOrder.
  ///
  /// In en, this message translates to:
  /// **'Active delivery'**
  String get homeActiveOrder;

  /// No description provided for @homeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get homeFrom;

  /// No description provided for @homeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get homeTo;

  /// No description provided for @homeSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get homeSender;

  /// No description provided for @homeReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get homeReceiver;

  /// No description provided for @earningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your earnings'**
  String get earningsTitle;

  /// No description provided for @earningsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get earningsRetry;

  /// No description provided for @earningsTrips.
  ///
  /// In en, this message translates to:
  /// **'{count} trips'**
  String earningsTrips(int count);

  /// No description provided for @earningsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{currency} per day · {period}'**
  String earningsPerDay(String currency, String period);

  /// No description provided for @earningsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{amount} available'**
  String earningsAvailable(String amount);

  /// No description provided for @earningsWithdrawSummary.
  ///
  /// In en, this message translates to:
  /// **'{net} net – {withdrawn} already withdrawn. {pending}'**
  String earningsWithdrawSummary(String net, String withdrawn, String pending);

  /// No description provided for @earningsNoPending.
  ///
  /// In en, this message translates to:
  /// **'No opening balance or pending withdrawals.'**
  String get earningsNoPending;

  /// No description provided for @earningsPendingAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} pending.'**
  String earningsPendingAmount(String amount);

  /// No description provided for @earningsRequestWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawal'**
  String get earningsRequestWithdrawal;

  /// No description provided for @earningsNoBalance.
  ///
  /// In en, this message translates to:
  /// **'No available balance to withdraw.'**
  String get earningsNoBalance;

  /// No description provided for @earningsWithdrawRequested.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal requested.'**
  String get earningsWithdrawRequested;

  /// No description provided for @earningsNoData.
  ///
  /// In en, this message translates to:
  /// **'No earnings in this period'**
  String get earningsNoData;

  /// No description provided for @earningsPeriodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get earningsPeriodToday;

  /// No description provided for @earningsPeriodWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get earningsPeriodWeek;

  /// No description provided for @earningsPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get earningsPeriodMonth;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageChanged;

  /// No description provided for @loyaltyPointTitle.
  ///
  /// In en, this message translates to:
  /// **'Loyalty Point'**
  String get loyaltyPointTitle;

  /// No description provided for @loyaltyProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Points, rewards and invites'**
  String get loyaltyProfileSubtitle;

  /// No description provided for @loyaltyYourPoints.
  ///
  /// In en, this message translates to:
  /// **'Your Point'**
  String get loyaltyYourPoints;

  /// No description provided for @loyaltyPointsUnit.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get loyaltyPointsUnit;

  /// No description provided for @loyaltyTierBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze Driver'**
  String get loyaltyTierBronze;

  /// No description provided for @loyaltyTierSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver Driver'**
  String get loyaltyTierSilver;

  /// No description provided for @loyaltyTierGold.
  ///
  /// In en, this message translates to:
  /// **'Gold Driver'**
  String get loyaltyTierGold;

  /// No description provided for @loyaltyTierPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum Driver'**
  String get loyaltyTierPlatinum;

  /// No description provided for @loyaltyTierBronzeShort.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get loyaltyTierBronzeShort;

  /// No description provided for @loyaltyTierSilverShort.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get loyaltyTierSilverShort;

  /// No description provided for @loyaltyTierGoldShort.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get loyaltyTierGoldShort;

  /// No description provided for @loyaltyTierPlatinumShort.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get loyaltyTierPlatinumShort;

  /// No description provided for @loyaltyYourLevel.
  ///
  /// In en, this message translates to:
  /// **'Your Level: {level}'**
  String loyaltyYourLevel(String level);

  /// No description provided for @loyaltyPointsToNext.
  ///
  /// In en, this message translates to:
  /// **'{points} points to {tier}'**
  String loyaltyPointsToNext(String points, String tier);

  /// No description provided for @loyaltyMaxLevel.
  ///
  /// In en, this message translates to:
  /// **'You\'re at the top tier'**
  String get loyaltyMaxLevel;

  /// No description provided for @loyaltyRewardAed10.
  ///
  /// In en, this message translates to:
  /// **'AED 10 Reward'**
  String get loyaltyRewardAed10;

  /// No description provided for @loyaltyRewardAed20.
  ///
  /// In en, this message translates to:
  /// **'AED 20 Reward'**
  String get loyaltyRewardAed20;

  /// No description provided for @loyaltyInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a driver'**
  String get loyaltyInviteTitle;

  /// No description provided for @loyaltyInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Invite another driver to join RUSH & get a cash reward'**
  String get loyaltyInviteBody;

  /// No description provided for @loyaltyInviteCondition.
  ///
  /// In en, this message translates to:
  /// **'get your reward after {trips} completed trips by the invited driver'**
  String loyaltyInviteCondition(String trips);

  /// No description provided for @loyaltyInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get loyaltyInviteCopied;

  /// No description provided for @loyaltyRedeemTitle.
  ///
  /// In en, this message translates to:
  /// **'Redeem Your Points'**
  String get loyaltyRedeemTitle;

  /// No description provided for @loyaltySeeAllRewards.
  ///
  /// In en, this message translates to:
  /// **'See All Rewards >'**
  String get loyaltySeeAllRewards;

  /// No description provided for @loyaltyPtsCost.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String loyaltyPtsCost(String points);

  /// No description provided for @loyaltyRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get loyaltyRedeem;

  /// No description provided for @loyaltyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Points History'**
  String get loyaltyHistoryTitle;

  /// No description provided for @loyaltyViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All >'**
  String get loyaltyViewAll;

  /// No description provided for @loyaltyHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Points activity will show up here'**
  String get loyaltyHistoryEmpty;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @profileVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get profileVehicle;

  /// No description provided for @profileAddVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Add your vehicle details'**
  String get profileAddVehicleDetails;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditProfile;

  /// No description provided for @profileEditProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal and emergency details'**
  String get profileEditProfileSubtitle;

  /// No description provided for @profileEditVehicle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get profileEditVehicle;

  /// No description provided for @profileEditVehicleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Model, plate and documents'**
  String get profileEditVehicleSubtitle;

  /// No description provided for @profileDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get profileDocuments;

  /// No description provided for @profileVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// No description provided for @profileVerifiedDriver.
  ///
  /// In en, this message translates to:
  /// **'Verified driver'**
  String get profileVerifiedDriver;

  /// No description provided for @profileRatingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Ratings & feedback'**
  String get profileRatingsFeedback;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get profileHelpSupport;

  /// No description provided for @profileUnreadNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String profileUnreadNew(int count);

  /// No description provided for @profileDriverRating.
  ///
  /// In en, this message translates to:
  /// **'Driver rating'**
  String get profileDriverRating;

  /// No description provided for @profileRatingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String profileRatingsCount(int count);

  /// No description provided for @profileAppVersion.
  ///
  /// In en, this message translates to:
  /// **'RUSH Driver · Version {version}'**
  String profileAppVersion(String version);

  /// No description provided for @vehicleKindMotorcycle.
  ///
  /// In en, this message translates to:
  /// **'Motorcycle'**
  String get vehicleKindMotorcycle;

  /// No description provided for @vehicleKindCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleKindCar;

  /// No description provided for @profilePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate {plate}'**
  String profilePlateLabel(String plate);

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get ordersTitle;

  /// No description provided for @ordersScopeActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ordersScopeActive;

  /// No description provided for @ordersScopeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get ordersScopeCompleted;

  /// No description provided for @ordersScopeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersScopeCancelled;

  /// No description provided for @ordersRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get ordersRetry;

  /// No description provided for @ordersFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get ordersFilter;

  /// No description provided for @ordersNoCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed orders yet.'**
  String get ordersNoCompleted;

  /// No description provided for @ordersTimesUaeNote.
  ///
  /// In en, this message translates to:
  /// **'All times in UAE · Net amounts after commission'**
  String get ordersTimesUaeNote;

  /// No description provided for @ordersRecentCancellations.
  ///
  /// In en, this message translates to:
  /// **'RECENT CANCELLATIONS'**
  String get ordersRecentCancellations;

  /// No description provided for @ordersLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get ordersLast30Days;

  /// No description provided for @ordersNoCancelled.
  ///
  /// In en, this message translates to:
  /// **'No cancelled orders in this period.'**
  String get ordersNoCancelled;

  /// No description provided for @ordersCancellationHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help with a cancellation? Contact support'**
  String get ordersCancellationHelp;

  /// No description provided for @ordersNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active delivery'**
  String get ordersNoActive;

  /// No description provided for @ordersActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active {label}'**
  String ordersActiveCount(int count, String label);

  /// No description provided for @ordersDeliverySingular.
  ///
  /// In en, this message translates to:
  /// **'delivery'**
  String get ordersDeliverySingular;

  /// No description provided for @ordersDeliveryPlural.
  ///
  /// In en, this message translates to:
  /// **'deliveries'**
  String get ordersDeliveryPlural;

  /// No description provided for @ordersNoActiveNow.
  ///
  /// In en, this message translates to:
  /// **'No active delivery right now.'**
  String get ordersNoActiveNow;

  /// No description provided for @ordersTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY · {day} {month}'**
  String ordersTodayLabel(int day, String month);

  /// No description provided for @ordersToCustomer.
  ///
  /// In en, this message translates to:
  /// **'To customer'**
  String get ordersToCustomer;

  /// No description provided for @ordersToPickup.
  ///
  /// In en, this message translates to:
  /// **'To pickup'**
  String get ordersToPickup;

  /// No description provided for @ordersReceiverN.
  ///
  /// In en, this message translates to:
  /// **'Receiver {n}'**
  String ordersReceiverN(int n);

  /// No description provided for @ordersAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get ordersAccepted;

  /// No description provided for @ordersRushDelivery.
  ///
  /// In en, this message translates to:
  /// **'Rush delivery'**
  String get ordersRushDelivery;

  /// No description provided for @ordersPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get ordersPickedUp;

  /// No description provided for @ordersPickupPending.
  ///
  /// In en, this message translates to:
  /// **'Pickup pending'**
  String get ordersPickupPending;

  /// No description provided for @ordersPackagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} packages'**
  String ordersPackagesCount(int count);

  /// No description provided for @ordersOneSealedBag.
  ///
  /// In en, this message translates to:
  /// **'1 sealed food bag'**
  String get ordersOneSealedBag;

  /// No description provided for @ordersOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get ordersOnTheWay;

  /// No description provided for @ordersOnTheWayTo.
  ///
  /// In en, this message translates to:
  /// **'On the way to {name}'**
  String ordersOnTheWayTo(String name);

  /// No description provided for @ordersLiveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get ordersLiveTracking;

  /// No description provided for @ordersEtaMin.
  ///
  /// In en, this message translates to:
  /// **'Estimated arrival · {min} min'**
  String ordersEtaMin(String min);

  /// No description provided for @ordersNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net earnings'**
  String get ordersNetEarnings;

  /// No description provided for @ordersTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get ordersTracking;

  /// No description provided for @ordersOneAtATime.
  ///
  /// In en, this message translates to:
  /// **'One delivery at a time. Finish this order before accepting another.'**
  String get ordersOneAtATime;

  /// No description provided for @ordersDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get ordersDelivered;

  /// No description provided for @ordersReceiversCount.
  ///
  /// In en, this message translates to:
  /// **'{count} receivers'**
  String ordersReceiversCount(int count);

  /// No description provided for @ordersCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersCancelled;

  /// No description provided for @ordersCancelledBeforePickup.
  ///
  /// In en, this message translates to:
  /// **'Cancelled before pickup'**
  String get ordersCancelledBeforePickup;

  /// No description provided for @ordersCancelledNoPayout.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled. No items collected and no payout was applied.'**
  String get ordersCancelledNoPayout;

  /// No description provided for @ordersCancelledReasonNoPayout.
  ///
  /// In en, this message translates to:
  /// **'{reason} No payout was applied.'**
  String ordersCancelledReasonNoPayout(String reason);

  /// No description provided for @ordersCompletedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get ordersCompletedToday;

  /// No description provided for @ordersTodayNetEarnings.
  ///
  /// In en, this message translates to:
  /// **'Today\'s net earnings'**
  String get ordersTodayNetEarnings;

  /// No description provided for @monthJan.
  ///
  /// In en, this message translates to:
  /// **'JAN'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In en, this message translates to:
  /// **'FEB'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In en, this message translates to:
  /// **'MAR'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In en, this message translates to:
  /// **'APR'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'MAY'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In en, this message translates to:
  /// **'JUN'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In en, this message translates to:
  /// **'JUL'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In en, this message translates to:
  /// **'AUG'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In en, this message translates to:
  /// **'SEP'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In en, this message translates to:
  /// **'OCT'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In en, this message translates to:
  /// **'NOV'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In en, this message translates to:
  /// **'DEC'**
  String get monthDec;

  /// No description provided for @monthJanShort.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJanShort;

  /// No description provided for @monthFebShort.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFebShort;

  /// No description provided for @monthMarShort.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMarShort;

  /// No description provided for @monthAprShort.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthAprShort;

  /// No description provided for @monthMayShort.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMayShort;

  /// No description provided for @monthJunShort.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJunShort;

  /// No description provided for @monthJulShort.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJulShort;

  /// No description provided for @monthAugShort.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAugShort;

  /// No description provided for @monthSepShort.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSepShort;

  /// No description provided for @monthOctShort.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOctShort;

  /// No description provided for @monthNovShort.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNovShort;

  /// No description provided for @monthDecShort.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDecShort;

  /// No description provided for @ordersLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Live map'**
  String get ordersLiveMap;

  /// No description provided for @ordersDropOffsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} drop-offs'**
  String ordersDropOffsCount(int count);

  /// No description provided for @ordersDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String ordersDistanceKm(String km);

  /// No description provided for @homeNearbyOffers.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby offers'**
  String homeNearbyOffers(int count);

  /// No description provided for @errDriverNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your account must be approved before you can go online.'**
  String get errDriverNotVerified;

  /// No description provided for @errVehicleRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle before going online.'**
  String get errVehicleRequired;

  /// No description provided for @errLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Location is required to go online.'**
  String get errLocationRequired;

  /// No description provided for @errDriverOffline.
  ///
  /// In en, this message translates to:
  /// **'Go online to receive and accept orders.'**
  String get errDriverOffline;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notificationsUnread(int count);

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @notificationsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date. New alerts will appear here.'**
  String get notificationsUpToDate;

  /// No description provided for @notifCategoryOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get notifCategoryOrders;

  /// No description provided for @notifCategoryEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get notifCategoryEarnings;

  /// No description provided for @notifCategoryDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get notifCategoryDocuments;

  /// No description provided for @notifCategoryService.
  ///
  /// In en, this message translates to:
  /// **'Service update'**
  String get notifCategoryService;

  /// No description provided for @homeBusyHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re on an order. New orders resume when you finish it.'**
  String get homeBusyHint;

  /// No description provided for @errDriverBusy.
  ///
  /// In en, this message translates to:
  /// **'Finish your current order first.'**
  String get errDriverBusy;

  /// No description provided for @errOrderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This order is no longer available.'**
  String get errOrderUnavailable;

  /// No description provided for @errTooFarFromStop.
  ///
  /// In en, this message translates to:
  /// **'Move closer to the stop (within 500 m) before marking arrived.'**
  String get errTooFarFromStop;

  /// No description provided for @errNotArrived.
  ///
  /// In en, this message translates to:
  /// **'Mark arrived at the stop before continuing.'**
  String get errNotArrived;

  /// No description provided for @errWaitNotElapsed.
  ///
  /// In en, this message translates to:
  /// **'Wait the full 15 minutes before cancelling.'**
  String get errWaitNotElapsed;

  /// No description provided for @gpsNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Rush Driver is online'**
  String get gpsNotificationTitle;

  /// No description provided for @gpsNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Sharing your location for orders and live tracking.'**
  String get gpsNotificationText;

  /// No description provided for @errDeliveryCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong delivery code. Ask the receiver again.'**
  String get errDeliveryCodeInvalid;

  /// No description provided for @errDeliveryCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This drop-off has no receiver phone for the code.'**
  String get errDeliveryCodeUnavailable;

  /// No description provided for @errAppUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'Update Rush Driver to confirm deliveries.'**
  String get errAppUpdateRequired;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next chapter starts with RUSH.'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deliver around your city. Earn on your terms.'**
  String get registerSubtitle;

  /// No description provided for @registerInfo.
  ///
  /// In en, this message translates to:
  /// **'Create your account, add your documents, then get verified to start delivering.'**
  String get registerInfo;

  /// No description provided for @agreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get agreePrefix;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @agreeAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get agreeAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @agreeSuffix.
  ///
  /// In en, this message translates to:
  /// **', including driver eligibility checks.'**
  String get agreeSuffix;

  /// No description provided for @agreeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please agree to the Terms of Service and Privacy Policy.'**
  String get agreeRequired;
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
