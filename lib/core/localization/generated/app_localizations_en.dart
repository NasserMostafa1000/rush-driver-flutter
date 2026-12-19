// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rush Driver';

  @override
  String get appTagline => 'Driver app for Rush delivery';

  @override
  String get skeletonHint =>
      'Architecture skeleton only — features coming next.';

  @override
  String get welcomeTo => 'Welcome to ';

  @override
  String get welcomeBrand => 'RUSH';

  @override
  String get welcomeCaptain => 'captain';

  @override
  String get welcomeBody =>
      'Deliver orders, earn more, and work on your own schedule.';

  @override
  String get featureFlexible => 'Flexible Work';

  @override
  String get featureEarnings => 'Higher Earnings';

  @override
  String get featureNearby => 'Nearby Orders';

  @override
  String get getStarted => 'Get Started';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get skip => 'Skip';

  @override
  String get continueLabel => 'Continue';

  @override
  String get onbReceiveEyebrow => 'GO ONLINE. GET ORDERS.';

  @override
  String get onbReceiveWord => 'Receive';

  @override
  String get onbDeliverWord => 'Deliver.';

  @override
  String get onbReceiveTitle => 'Receive. Deliver.';

  @override
  String get onbReceiveBody =>
      'Get delivery requests near you and complete them easily.';

  @override
  String get onbEarnEyebrow => 'DELIVER. EARN. GROW.';

  @override
  String get onbEarnTitle => 'Track. Earn. Repeat.';

  @override
  String get onbEarnBody =>
      'Track your deliveries, check your earnings, and grow with every trip.';

  @override
  String get startDelivering => 'Start Delivering';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get welcomeBack => 'Good to see you again';

  @override
  String get signInEyebrow => 'YOUR EVERYDAY DELIVERY PARTNER';

  @override
  String get signInSubtitle =>
      'Sign in with your phone, Google, or Apple to start delivering.';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create an account';

  @override
  String get createAccountSubtitle =>
      'Create your RUSH captain account in a few simple steps.';

  @override
  String get newToRush => 'New to RUSH?';

  @override
  String get fullName => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get phoneHint => '+971 5X XXX XXXX';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get orDivider => 'or';

  @override
  String get verifyNumber => 'Verify your number';

  @override
  String get otpEnterCode => 'Enter the 6-digit code we sent by SMS.';

  @override
  String get otpChangeNumber => 'Change';

  @override
  String get otpValidFor => 'The code is valid for 5 minutes.';

  @override
  String get otpDidntReceive =>
      'Didn\'t receive it? Check your signal and number.';

  @override
  String get otpNeverShare => 'Never share your verification code with anyone.';

  @override
  String get otpDemoHint => 'Demo code: 123456';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(String seconds) {
    return 'Resend code in $seconds';
  }

  @override
  String get verify => 'Verify';

  @override
  String get invalidPhone => 'Enter a valid UAE mobile number';

  @override
  String get phoneUsedByCustomer =>
      'This number is already registered as a customer account in the Rush app. Use a different number for the driver account.';

  @override
  String get accountNotFound =>
      'No account found for this number. Create an account first.';

  @override
  String get invalidOtp => 'The code is incorrect';

  @override
  String get emailAddress => 'Email address';

  @override
  String get city => 'City';

  @override
  String get uploadPhoto => 'Upload Photo';

  @override
  String get motorcycle => 'Motorcycle';

  @override
  String get car => 'Car';

  @override
  String get setupTitle => 'Set up your profile';

  @override
  String get setupYourProfile => 'Your profile';

  @override
  String setupStepOf(int step, int total) {
    return 'STEP $step OF $total';
  }

  @override
  String setupNiceToMeet(String name) {
    return 'Nice to meet you, $name';
  }

  @override
  String get setupFewDetails => 'A few details before your first delivery.';

  @override
  String get setupAddPhoto => 'Add a profile photo';

  @override
  String get setupPhotoHint => 'Clear face photo · JPG or PNG';

  @override
  String get setupNameMatchHint =>
      'Your name should match your ID. You can update your service area later.';

  @override
  String get setupContinueDocuments => 'Continue to documents';

  @override
  String get setupCompleteTitle => 'Complete Your Profile';

  @override
  String get setupCompleteBody =>
      'These details help us verify your account and provide the right services.';

  @override
  String get setupPersonalPhoto => 'Your Personal Photo';

  @override
  String get setupLicence => 'Your licence';

  @override
  String get setupFrontLicence => 'Front of License';

  @override
  String get setupYourVehicle => 'Your vehicle';

  @override
  String get setupVehicleNumber => 'Vehicle number';

  @override
  String get setupVehicleNumberHint => 'Enter your vehicle number';

  @override
  String get setupVehiclePhoto => 'Your vehicle';

  @override
  String get setupVehicleImage => 'Image of vehicle';

  @override
  String get setupPickVehicle => 'Select motorcycle or car';

  @override
  String get setupEnterPlate => 'Enter your vehicle number';

  @override
  String get setupVerifyPrefix => 'Verify Your ';

  @override
  String get setupVerifyHighlight => 'Identity';

  @override
  String get setupVerifyBody =>
      'We need to confirm your identity to keep your account safe and secure.';

  @override
  String get setupNationalId => 'National ID Number';

  @override
  String get setupNationalIdHint => 'Enter your national ID number';

  @override
  String get setupIdCardPhoto => 'ID Card Photo';

  @override
  String get setupFrontId => 'Front of ID Card';

  @override
  String get setupBackId => 'Back of ID card';

  @override
  String get setupFaceAndPhoto => 'Face & personal photo';

  @override
  String get setupScanFace => 'Scan your face';

  @override
  String get setupLookCamera => 'Look at the camera';

  @override
  String get setupUploadPersonal => 'Upload personal Photo';

  @override
  String get setupPendingApprovalTitle => 'Waiting for approval';

  @override
  String get setupPendingApprovalBody =>
      'Your registration is complete and under review. We will send you a notification once you are approved.';

  @override
  String get setupPendingApprovalGotIt => 'Got it';

  @override
  String get setupEnterNationalId => 'Enter your national ID number';

  @override
  String get setupUploadingDocsWait => 'Uploading ID photos… please wait';

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeLetsGetMoving => 'LET\'S GET MOVING';

  @override
  String homeGreeting(String period, String name) {
    return '$period, $name.';
  }

  @override
  String get homeGreetingHint => 'Your next opportunity is around the corner.';

  @override
  String get homeMorning => 'Morning';

  @override
  String get homeAfternoon => 'Afternoon';

  @override
  String get homeEvening => 'Evening';

  @override
  String get homeYoureOnline => 'You\'re online';

  @override
  String get homeYoureOffline => 'You\'re offline';

  @override
  String get homeOnlineHint => 'Ready to receive offers.';

  @override
  String get homeOfflineHint => 'Go online to receive delivery offers.';

  @override
  String get homeMapPlaceholder => 'Nasr City, Cairo';

  @override
  String get homeNewOffer => 'New delivery offer';

  @override
  String homeExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get homePickup => 'PICKUP';

  @override
  String homeDropOff(int n) {
    return 'DROP-OFF $n';
  }

  @override
  String get homeTotalDistance => 'Total distance';

  @override
  String get homePickupTime => 'Pickup time';

  @override
  String get homeYoullEarn => 'You\'ll earn';

  @override
  String get homeDecline => 'Decline';

  @override
  String get homeAccept => 'Accept';

  @override
  String get homeNoOffers => 'No offers right now';

  @override
  String get homeNoOffersHint =>
      'Stay online — new deliveries will appear here.';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String get homeLanguage => 'Language';

  @override
  String get homeSupport => 'Support';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeOnlineBlocked =>
      'Complete verification and add a vehicle before going online.';

  @override
  String get preferredLanguage => 'Preferred language';

  @override
  String get preferredLanguageHint => 'App language and notifications.';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get englishDirectionHint => 'English · Left to right';

  @override
  String get arabicDirectionHint => 'Arabic · Right to left';

  @override
  String get logout => 'Log out';

  @override
  String get homeActiveOrder => 'Active delivery';

  @override
  String get homeFrom => 'From';

  @override
  String get homeTo => 'To';

  @override
  String get homeSender => 'Sender';

  @override
  String get homeReceiver => 'Receiver';

  @override
  String get earningsTitle => 'Your earnings';

  @override
  String get earningsRetry => 'Retry';

  @override
  String earningsTrips(int count) {
    return '$count trips';
  }

  @override
  String earningsPerDay(String currency, String period) {
    return '$currency per day · $period';
  }

  @override
  String earningsAvailable(String amount) {
    return '$amount available';
  }

  @override
  String earningsWithdrawSummary(String net, String withdrawn, String pending) {
    return '$net net – $withdrawn already withdrawn. $pending';
  }

  @override
  String get earningsNoPending => 'No opening balance or pending withdrawals.';

  @override
  String earningsPendingAmount(String amount) {
    return '$amount pending.';
  }

  @override
  String get earningsRequestWithdrawal => 'Request withdrawal';

  @override
  String get earningsNoBalance => 'No available balance to withdraw.';

  @override
  String get earningsWithdrawRequested => 'Withdrawal requested.';

  @override
  String get earningsNoData => 'No earnings in this period';

  @override
  String get earningsPeriodToday => 'Today';

  @override
  String get earningsPeriodWeek => 'Last 7 days';

  @override
  String get earningsPeriodMonth => 'This month';

  @override
  String get languageChanged => 'Language updated';

  @override
  String get loyaltyPointTitle => 'Loyalty Point';

  @override
  String get loyaltyProfileSubtitle => 'Points, rewards and invites';

  @override
  String get loyaltyYourPoints => 'Your Point';

  @override
  String get loyaltyPointsUnit => 'points';

  @override
  String get loyaltyTierBronze => 'Bronze Driver';

  @override
  String get loyaltyTierSilver => 'Silver Driver';

  @override
  String get loyaltyTierGold => 'Gold Driver';

  @override
  String get loyaltyTierPlatinum => 'Platinum Driver';

  @override
  String get loyaltyTierBronzeShort => 'Bronze';

  @override
  String get loyaltyTierSilverShort => 'Silver';

  @override
  String get loyaltyTierGoldShort => 'Gold';

  @override
  String get loyaltyTierPlatinumShort => 'Platinum';

  @override
  String loyaltyYourLevel(String level) {
    return 'Your Level: $level';
  }

  @override
  String loyaltyPointsToNext(String points, String tier) {
    return '$points points to $tier';
  }

  @override
  String get loyaltyMaxLevel => 'You\'re at the top tier';

  @override
  String get loyaltyRewardAed10 => 'AED 10 Reward';

  @override
  String get loyaltyRewardAed20 => 'AED 20 Reward';

  @override
  String get loyaltyInviteTitle => 'Invite a driver';

  @override
  String get loyaltyInviteBody =>
      'Invite another driver to join RUSH & get a cash reward';

  @override
  String loyaltyInviteCondition(String trips) {
    return 'get your reward after $trips completed trips by the invited driver';
  }

  @override
  String get loyaltyInviteCopied => 'Invite code copied';

  @override
  String get loyaltyRedeemTitle => 'Redeem Your Points';

  @override
  String get loyaltySeeAllRewards => 'See All Rewards >';

  @override
  String loyaltyPtsCost(String points) {
    return '$points pts';
  }

  @override
  String get loyaltyRedeem => 'Redeem';

  @override
  String get loyaltyHistoryTitle => 'Points History';

  @override
  String get loyaltyViewAll => 'View All >';

  @override
  String get loyaltyHistoryEmpty => 'Points activity will show up here';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileVehicle => 'Vehicle';

  @override
  String get profileAddVehicleDetails => 'Add your vehicle details';

  @override
  String get profileEditProfile => 'Edit profile';

  @override
  String get profileEditProfileSubtitle => 'Personal and emergency details';

  @override
  String get profileEditVehicle => 'Edit vehicle';

  @override
  String get profileEditVehicleSubtitle => 'Model, plate and documents';

  @override
  String get profileDocuments => 'Documents';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileVerifiedDriver => 'Verified driver';

  @override
  String get profileRatingsFeedback => 'Ratings & feedback';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileHelpSupport => 'Help & support';

  @override
  String profileUnreadNew(int count) {
    return '$count new';
  }

  @override
  String get profileDriverRating => 'Driver rating';

  @override
  String profileRatingsCount(int count) {
    return '$count ratings';
  }

  @override
  String profileAppVersion(String version) {
    return 'RUSH Driver · Version $version';
  }

  @override
  String get vehicleKindMotorcycle => 'Motorcycle';

  @override
  String get vehicleKindCar => 'Car';

  @override
  String profilePlateLabel(String plate) {
    return 'Plate $plate';
  }

  @override
  String get ordersTitle => 'Your orders';

  @override
  String get ordersScopeActive => 'Active';

  @override
  String get ordersScopeCompleted => 'Completed';

  @override
  String get ordersScopeCancelled => 'Cancelled';

  @override
  String get ordersRetry => 'Retry';

  @override
  String get ordersFilter => 'Filter';

  @override
  String get ordersNoCompleted => 'No completed orders yet.';

  @override
  String get ordersTimesUaeNote =>
      'All times in UAE · Net amounts after commission';

  @override
  String get ordersRecentCancellations => 'RECENT CANCELLATIONS';

  @override
  String get ordersLast30Days => 'Last 30 days';

  @override
  String get ordersNoCancelled => 'No cancelled orders in this period.';

  @override
  String get ordersCancellationHelp =>
      'Need help with a cancellation? Contact support';

  @override
  String get ordersNoActive => 'No active delivery';

  @override
  String ordersActiveCount(int count, String label) {
    return '$count active $label';
  }

  @override
  String get ordersDeliverySingular => 'delivery';

  @override
  String get ordersDeliveryPlural => 'deliveries';

  @override
  String get ordersNoActiveNow => 'No active delivery right now.';

  @override
  String ordersTodayLabel(int day, String month) {
    return 'TODAY · $day $month';
  }

  @override
  String get ordersToCustomer => 'To customer';

  @override
  String get ordersToPickup => 'To pickup';

  @override
  String ordersReceiverN(int n) {
    return 'Receiver $n';
  }

  @override
  String get ordersAccepted => 'Accepted';

  @override
  String get ordersRushDelivery => 'Rush delivery';

  @override
  String get ordersPickedUp => 'Picked up';

  @override
  String get ordersPickupPending => 'Pickup pending';

  @override
  String ordersPackagesCount(int count) {
    return '$count packages';
  }

  @override
  String get ordersOneSealedBag => '1 sealed food bag';

  @override
  String get ordersOnTheWay => 'On the way';

  @override
  String ordersOnTheWayTo(String name) {
    return 'On the way to $name';
  }

  @override
  String get ordersLiveTracking => 'Live tracking';

  @override
  String ordersEtaMin(String min) {
    return 'Estimated arrival · $min min';
  }

  @override
  String get ordersNetEarnings => 'Net earnings';

  @override
  String get ordersTracking => 'Tracking';

  @override
  String get ordersOneAtATime =>
      'One delivery at a time. Finish this order before accepting another.';

  @override
  String get ordersDelivered => 'Delivered';

  @override
  String ordersReceiversCount(int count) {
    return '$count receivers';
  }

  @override
  String get ordersCancelled => 'Cancelled';

  @override
  String get ordersCancelledBeforePickup => 'Cancelled before pickup';

  @override
  String get ordersCancelledNoPayout =>
      'Order cancelled. No items collected and no payout was applied.';

  @override
  String ordersCancelledReasonNoPayout(String reason) {
    return '$reason No payout was applied.';
  }

  @override
  String get ordersCompletedToday => 'Completed today';

  @override
  String get ordersTodayNetEarnings => 'Today\'s net earnings';

  @override
  String get monthJan => 'JAN';

  @override
  String get monthFeb => 'FEB';

  @override
  String get monthMar => 'MAR';

  @override
  String get monthApr => 'APR';

  @override
  String get monthMay => 'MAY';

  @override
  String get monthJun => 'JUN';

  @override
  String get monthJul => 'JUL';

  @override
  String get monthAug => 'AUG';

  @override
  String get monthSep => 'SEP';

  @override
  String get monthOct => 'OCT';

  @override
  String get monthNov => 'NOV';

  @override
  String get monthDec => 'DEC';

  @override
  String get monthJanShort => 'Jan';

  @override
  String get monthFebShort => 'Feb';

  @override
  String get monthMarShort => 'Mar';

  @override
  String get monthAprShort => 'Apr';

  @override
  String get monthMayShort => 'May';

  @override
  String get monthJunShort => 'Jun';

  @override
  String get monthJulShort => 'Jul';

  @override
  String get monthAugShort => 'Aug';

  @override
  String get monthSepShort => 'Sep';

  @override
  String get monthOctShort => 'Oct';

  @override
  String get monthNovShort => 'Nov';

  @override
  String get monthDecShort => 'Dec';

  @override
  String get ordersLiveMap => 'Live map';

  @override
  String ordersDropOffsCount(int count) {
    return '$count drop-offs';
  }

  @override
  String ordersDistanceKm(String km) {
    return '$km km';
  }

  @override
  String homeNearbyOffers(int count) {
    return '$count nearby offers';
  }

  @override
  String get errDriverNotVerified =>
      'Your account must be approved before you can go online.';

  @override
  String get errVehicleRequired => 'Add a vehicle before going online.';

  @override
  String get errLocationRequired => 'Location is required to go online.';

  @override
  String get errDriverOffline => 'Go online to receive and accept orders.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    return '$count unread';
  }

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsToday => 'TODAY';

  @override
  String get notificationsEarlier => 'EARLIER';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationsUpToDate =>
      'You\'re up to date. New alerts will appear here.';

  @override
  String get notifCategoryOrders => 'Orders';

  @override
  String get notifCategoryEarnings => 'Earnings';

  @override
  String get notifCategoryDocuments => 'Documents';

  @override
  String get notifCategoryService => 'Service update';

  @override
  String get homeBusyHint =>
      'You\'re on an order. New orders resume when you finish it.';

  @override
  String get errDriverBusy => 'Finish your current order first.';

  @override
  String get errOrderUnavailable => 'This order is no longer available.';

  @override
  String get errTooFarFromStop =>
      'Move closer to the stop (within 500 m) before marking arrived.';

  @override
  String get errNotArrived => 'Mark arrived at the stop before continuing.';

  @override
  String get errWaitNotElapsed => 'Wait the full 15 minutes before cancelling.';

  @override
  String get gpsNotificationTitle => 'Rush Driver is online';

  @override
  String get gpsNotificationText =>
      'Sharing your location for orders and live tracking.';

  @override
  String get errDeliveryCodeInvalid =>
      'Wrong delivery code. Ask the receiver again.';

  @override
  String get errDeliveryCodeUnavailable =>
      'This drop-off has no receiver phone for the code.';

  @override
  String get errAppUpdateRequired =>
      'Update Rush Driver to confirm deliveries.';

  @override
  String get registerTitle => 'Your next chapter starts with RUSH.';

  @override
  String get registerSubtitle =>
      'Deliver around your city. Earn on your terms.';

  @override
  String get registerInfo =>
      'Create your account, add your documents, then get verified to start delivering.';

  @override
  String get agreePrefix => 'I agree to the ';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get agreeAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get agreeSuffix => ', including driver eligibility checks.';

  @override
  String get agreeRequired =>
      'Please agree to the Terms of Service and Privacy Policy.';
}
