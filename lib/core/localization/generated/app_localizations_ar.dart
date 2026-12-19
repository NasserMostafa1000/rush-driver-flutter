// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'راش درايفر';

  @override
  String get appTagline => 'تطبيق السائق لمنصة راش للتوصيل';

  @override
  String get skeletonHint => 'هيكل المشروع فقط — الميزات لاحقًا.';

  @override
  String get welcomeTo => 'مرحبًا بك في ';

  @override
  String get welcomeBrand => 'راش';

  @override
  String get welcomeCaptain => 'كابتن';

  @override
  String get welcomeBody => 'وصّل الطلبات، اربح أكثر، واعمل وفق جدولك الخاص.';

  @override
  String get featureFlexible => 'عمل مرن';

  @override
  String get featureEarnings => 'أرباح أعلى';

  @override
  String get featureNearby => 'طلبات قريبة';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get alreadyHaveAccount => 'لدي حساب بالفعل';

  @override
  String get skip => 'تخطّي';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get onbReceiveEyebrow => 'اتصل بالإنترنت. استقبل الطلبات.';

  @override
  String get onbReceiveWord => 'استقبل';

  @override
  String get onbDeliverWord => 'وصّل.';

  @override
  String get onbReceiveTitle => 'استقبل. وصّل.';

  @override
  String get onbReceiveBody => 'احصل على طلبات توصيل قريبة منك وأكملها بسهولة.';

  @override
  String get onbEarnEyebrow => 'وصّل. اربح. انمُ.';

  @override
  String get onbEarnTitle => 'تتبّع. اربح. كرّر.';

  @override
  String get onbEarnBody => 'تتبّع توصيلاتك، راقب أرباحك، وانمُ مع كل رحلة.';

  @override
  String get startDelivering => 'ابدأ التوصيل';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get welcomeBack => 'سعداء بعودتك';

  @override
  String get signInEyebrow => 'شريكك اليومي للتوصيل';

  @override
  String get signInSubtitle =>
      'سجّل الدخول برقم الهاتف أو Google أو Apple لبدء التوصيل.';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get createAccountSubtitle => 'أنشئ حساب كابتن راش في خطوات بسيطة.';

  @override
  String get newToRush => 'جديد على راش؟';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get mobileNumber => 'رقم الجوال';

  @override
  String get phoneHint => '+971 5X XXX XXXX';

  @override
  String get continueWithGoogle => 'المتابعة عبر Google';

  @override
  String get continueWithApple => 'المتابعة عبر Apple';

  @override
  String get orDivider => 'أو';

  @override
  String get verifyNumber => 'تحقق من رقمك';

  @override
  String get otpEnterCode =>
      'أدخل الرمز المكوّن من 6 أرقام الذي أرسلناه عبر الرسائل.';

  @override
  String get otpChangeNumber => 'تغيير';

  @override
  String get otpValidFor => 'الرمز صالح لمدة 5 دقائق.';

  @override
  String get otpDidntReceive => 'لم يصلك الرمز؟ تحقق من الشبكة والرقم.';

  @override
  String get otpNeverShare => 'لا تشارك رمز التحقق مع أي شخص.';

  @override
  String get otpDemoHint => 'رمز تجريبي: 123456';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(String seconds) {
    return 'إعادة الإرسال خلال $seconds';
  }

  @override
  String get verify => 'تحقق';

  @override
  String get invalidPhone => 'أدخل رقم جوال إماراتي صالح';

  @override
  String get phoneUsedByCustomer =>
      'هذا الرقم مسجّل بالفعل كحساب عميل في تطبيق Rush. استخدم رقماً آخر لحساب السائق.';

  @override
  String get accountNotFound => 'لا يوجد حساب بهذا الرقم. أنشئ حساباً أولاً.';

  @override
  String get invalidOtp => 'الرمز غير صحيح';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get city => 'المدينة';

  @override
  String get uploadPhoto => 'رفع صورة';

  @override
  String get motorcycle => 'دراجة نارية';

  @override
  String get car => 'سيارة';

  @override
  String get setupTitle => 'إعداد ملفك';

  @override
  String get setupYourProfile => 'ملفك الشخصي';

  @override
  String setupStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String setupNiceToMeet(String name) {
    return 'سعيد بلقائك، $name';
  }

  @override
  String get setupFewDetails => 'بعض التفاصيل قبل أول توصيلة.';

  @override
  String get setupAddPhoto => 'أضف صورة شخصية';

  @override
  String get setupPhotoHint => 'صورة واضحة للوجه · JPG أو PNG';

  @override
  String get setupNameMatchHint =>
      'يجب أن يطابق اسمك هويتك. يمكنك تحديث منطقة الخدمة لاحقًا.';

  @override
  String get setupContinueDocuments => 'المتابعة إلى المستندات';

  @override
  String get setupCompleteTitle => 'أكمل ملفك';

  @override
  String get setupCompleteBody =>
      'هذه التفاصيل تساعدنا على التحقق من حسابك وتقديم الخدمة المناسبة.';

  @override
  String get setupPersonalPhoto => 'صورتك الشخصية';

  @override
  String get setupLicence => 'رخصة القيادة';

  @override
  String get setupFrontLicence => 'وجه الرخصة';

  @override
  String get setupYourVehicle => 'مركبتك';

  @override
  String get setupVehicleNumber => 'رقم المركبة';

  @override
  String get setupVehicleNumberHint => 'أدخل رقم المركبة';

  @override
  String get setupVehiclePhoto => 'مركبتك';

  @override
  String get setupVehicleImage => 'صورة المركبة';

  @override
  String get setupPickVehicle => 'اختر دراجة نارية أو سيارة';

  @override
  String get setupEnterPlate => 'أدخل رقم المركبة';

  @override
  String get setupVerifyPrefix => 'تحقق من ';

  @override
  String get setupVerifyHighlight => 'هويتك';

  @override
  String get setupVerifyBody => 'نحتاج تأكيد هويتك للحفاظ على أمان حسابك.';

  @override
  String get setupNationalId => 'رقم الهوية الوطنية';

  @override
  String get setupNationalIdHint => 'أدخل رقم الهوية الوطنية';

  @override
  String get setupIdCardPhoto => 'صورة بطاقة الهوية';

  @override
  String get setupFrontId => 'وجه الهوية';

  @override
  String get setupBackId => 'ظهر الهوية';

  @override
  String get setupFaceAndPhoto => 'الوجه والصورة الشخصية';

  @override
  String get setupScanFace => 'امسح وجهك';

  @override
  String get setupLookCamera => 'انظر إلى الكاميرا';

  @override
  String get setupUploadPersonal => 'رفع صورة شخصية';

  @override
  String get setupPendingApprovalTitle => 'في انتظار القبول';

  @override
  String get setupPendingApprovalBody =>
      'تم إكمال تسجيلك وهو قيد المراجعة الآن. سيتم إرسال إشعار لك عند قبول حسابك.';

  @override
  String get setupPendingApprovalGotIt => 'حسناً';

  @override
  String get setupEnterNationalId => 'أدخل رقم الهوية الوطنية';

  @override
  String get setupUploadingDocsWait => 'جاري رفع صور الهوية… انتظر لحظات';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navEarnings => 'الأرباح';

  @override
  String get navProfile => 'الملف';

  @override
  String get homeLetsGetMoving => 'لننطلق';

  @override
  String homeGreeting(String period, String name) {
    return '$period، $name.';
  }

  @override
  String get homeGreetingHint => 'فرصتك التالية قريبة منك.';

  @override
  String get homeMorning => 'صباح الخير';

  @override
  String get homeAfternoon => 'مساء الخير';

  @override
  String get homeEvening => 'مساء الخير';

  @override
  String get homeYoureOnline => 'أنت متصل';

  @override
  String get homeYoureOffline => 'أنت غير متصل';

  @override
  String get homeOnlineHint => 'جاهز لاستقبال العروض.';

  @override
  String get homeOfflineHint => 'فعّل الاتصال لتصلك عروض التوصيل.';

  @override
  String get homeMapPlaceholder => 'دبي، الإمارات العربية المتحدة';

  @override
  String get homeNewOffer => 'عرض توصيل جديد';

  @override
  String homeExpiresIn(String time) {
    return 'ينتهي خلال $time';
  }

  @override
  String get homePickup => 'الاستلام';

  @override
  String homeDropOff(int n) {
    return 'التسليم $n';
  }

  @override
  String get homeTotalDistance => 'المسافة الكلية';

  @override
  String get homePickupTime => 'وقت الاستلام';

  @override
  String get homeYoullEarn => 'ستربح';

  @override
  String get homeDecline => 'رفض';

  @override
  String get homeAccept => 'قبول';

  @override
  String get homeNoOffers => 'لا توجد عروض حالياً';

  @override
  String get homeNoOffersHint => 'ابقَ متصلاً — ستظهر العروض الجديدة هنا.';

  @override
  String get homeComingSoon => 'قريبًا';

  @override
  String get homeLanguage => 'اللغة';

  @override
  String get homeSupport => 'الدعم';

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get homeOnlineBlocked => 'أكمل التحقق وأضف مركبة قبل الاتصال.';

  @override
  String get preferredLanguage => 'اللغة المفضلة';

  @override
  String get preferredLanguageHint => 'لغة التطبيق والإشعارات.';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get englishDirectionHint => 'الإنجليزية · من اليسار لليمين';

  @override
  String get arabicDirectionHint => 'العربية · من اليمين لليسار';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get homeActiveOrder => 'توصيل نشط';

  @override
  String get homeFrom => 'من';

  @override
  String get homeTo => 'إلى';

  @override
  String get homeSender => 'المرسل';

  @override
  String get homeReceiver => 'المستلم';

  @override
  String get earningsTitle => 'أرباحك';

  @override
  String get earningsRetry => 'إعادة المحاولة';

  @override
  String earningsTrips(int count) {
    return '$count رحلات';
  }

  @override
  String earningsPerDay(String currency, String period) {
    return '$currency لليوم · $period';
  }

  @override
  String earningsAvailable(String amount) {
    return '$amount متاح';
  }

  @override
  String earningsWithdrawSummary(String net, String withdrawn, String pending) {
    return '$net صافي – $withdrawn تم سحبه. $pending';
  }

  @override
  String get earningsNoPending => 'لا يوجد رصيد افتتاحي أو سحوبات معلّقة.';

  @override
  String earningsPendingAmount(String amount) {
    return '$amount معلّق.';
  }

  @override
  String get earningsRequestWithdrawal => 'طلب سحب';

  @override
  String get earningsNoBalance => 'لا يوجد رصيد متاح للسحب.';

  @override
  String get earningsWithdrawRequested => 'تم إرسال طلب السحب.';

  @override
  String get earningsNoData => 'لا توجد أرباح في هذه الفترة';

  @override
  String get earningsPeriodToday => 'اليوم';

  @override
  String get earningsPeriodWeek => 'آخر 7 أيام';

  @override
  String get earningsPeriodMonth => 'هذا الشهر';

  @override
  String get languageChanged => 'تم تحديث اللغة';

  @override
  String get loyaltyPointTitle => 'نقاط الولاء';

  @override
  String get loyaltyProfileSubtitle => 'النقاط والمكافآت والدعوات';

  @override
  String get loyaltyYourPoints => 'نقاطك';

  @override
  String get loyaltyPointsUnit => 'نقطة';

  @override
  String get loyaltyTierBronze => 'سائق برونزي';

  @override
  String get loyaltyTierSilver => 'سائق فضي';

  @override
  String get loyaltyTierGold => 'سائق ذهبي';

  @override
  String get loyaltyTierPlatinum => 'سائق بلاتيني';

  @override
  String get loyaltyTierBronzeShort => 'برونزي';

  @override
  String get loyaltyTierSilverShort => 'فضي';

  @override
  String get loyaltyTierGoldShort => 'ذهبي';

  @override
  String get loyaltyTierPlatinumShort => 'بلاتيني';

  @override
  String loyaltyYourLevel(String level) {
    return 'مستواك: $level';
  }

  @override
  String loyaltyPointsToNext(String points, String tier) {
    return '$points نقطة للوصول إلى $tier';
  }

  @override
  String get loyaltyMaxLevel => 'أنت في أعلى مستوى';

  @override
  String get loyaltyRewardAed10 => 'مكافأة 10 درهم';

  @override
  String get loyaltyRewardAed20 => 'مكافأة 20 درهم';

  @override
  String get loyaltyInviteTitle => 'ادعُ سائقاً';

  @override
  String get loyaltyInviteBody =>
      'ادعُ سائقاً آخر للانضمام إلى RUSH واحصل على مكافأة نقدية';

  @override
  String loyaltyInviteCondition(String trips) {
    return 'تحصل على المكافأة بعد $trips رحلات مكتملة من السائق المدعو';
  }

  @override
  String get loyaltyInviteCopied => 'تم نسخ رمز الدعوة';

  @override
  String get loyaltyRedeemTitle => 'استبدل نقاطك';

  @override
  String get loyaltySeeAllRewards => 'كل المكافآت >';

  @override
  String loyaltyPtsCost(String points) {
    return '$points نقطة';
  }

  @override
  String get loyaltyRedeem => 'استبدال';

  @override
  String get loyaltyHistoryTitle => 'سجل النقاط';

  @override
  String get loyaltyViewAll => 'عرض الكل >';

  @override
  String get loyaltyHistoryEmpty => 'سيظهر نشاط النقاط هنا';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get profileTitle => 'ملفك الشخصي';

  @override
  String get profileVehicle => 'المركبة';

  @override
  String get profileAddVehicleDetails => 'أضف بيانات مركبتك';

  @override
  String get profileEditProfile => 'تعديل الملف';

  @override
  String get profileEditProfileSubtitle => 'البيانات الشخصية وبيانات الطوارئ';

  @override
  String get profileEditVehicle => 'تعديل المركبة';

  @override
  String get profileEditVehicleSubtitle => 'الموديل واللوحة والمستندات';

  @override
  String get profileDocuments => 'المستندات';

  @override
  String get profileVerified => 'موثّق';

  @override
  String get profileVerifiedDriver => 'سائق موثّق';

  @override
  String get profileRatingsFeedback => 'التقييمات والملاحظات';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileHelpSupport => 'المساعدة والدعم';

  @override
  String profileUnreadNew(int count) {
    return '$count جديد';
  }

  @override
  String get profileDriverRating => 'تقييم السائق';

  @override
  String profileRatingsCount(int count) {
    return '$count تقييم';
  }

  @override
  String profileAppVersion(String version) {
    return 'RUSH Driver · الإصدار $version';
  }

  @override
  String get vehicleKindMotorcycle => 'دراجة نارية';

  @override
  String get vehicleKindCar => 'سيارة';

  @override
  String profilePlateLabel(String plate) {
    return 'لوحة $plate';
  }

  @override
  String get ordersTitle => 'طلباتك';

  @override
  String get ordersScopeActive => 'نشطة';

  @override
  String get ordersScopeCompleted => 'مكتملة';

  @override
  String get ordersScopeCancelled => 'ملغاة';

  @override
  String get ordersRetry => 'إعادة المحاولة';

  @override
  String get ordersFilter => 'تصفية';

  @override
  String get ordersNoCompleted => 'لا توجد طلبات مكتملة بعد.';

  @override
  String get ordersTimesUaeNote =>
      'جميع الأوقات بتوقيت الإمارات · الصافي بعد العمولة';

  @override
  String get ordersRecentCancellations => 'إلغاءات حديثة';

  @override
  String get ordersLast30Days => 'آخر 30 يوم';

  @override
  String get ordersNoCancelled => 'لا توجد طلبات ملغاة في هذه الفترة.';

  @override
  String get ordersCancellationHelp =>
      'هل تحتاج مساعدة بشأن إلغاء؟ تواصل مع الدعم';

  @override
  String get ordersNoActive => 'لا توجد توصيلات نشطة';

  @override
  String ordersActiveCount(int count, String label) {
    return '$count $label نشطة';
  }

  @override
  String get ordersDeliverySingular => 'توصيلة';

  @override
  String get ordersDeliveryPlural => 'توصيلات';

  @override
  String get ordersNoActiveNow => 'لا توجد توصيلات نشطة حالياً.';

  @override
  String ordersTodayLabel(int day, String month) {
    return 'اليوم · $day $month';
  }

  @override
  String get ordersToCustomer => 'إلى العميل';

  @override
  String get ordersToPickup => 'إلى الاستلام';

  @override
  String ordersReceiverN(int n) {
    return 'المستلم $n';
  }

  @override
  String get ordersAccepted => 'تم القبول';

  @override
  String get ordersRushDelivery => 'توصيل Rush';

  @override
  String get ordersPickedUp => 'تم الاستلام';

  @override
  String get ordersPickupPending => 'بانتظار الاستلام';

  @override
  String ordersPackagesCount(int count) {
    return '$count طرود';
  }

  @override
  String get ordersOneSealedBag => 'كيس طعام محكم واحد';

  @override
  String get ordersOnTheWay => 'في الطريق';

  @override
  String ordersOnTheWayTo(String name) {
    return 'في الطريق إلى $name';
  }

  @override
  String get ordersLiveTracking => 'تتبع مباشر';

  @override
  String ordersEtaMin(String min) {
    return 'الوصول المتوقع · $min د';
  }

  @override
  String get ordersNetEarnings => 'صافي الأرباح';

  @override
  String get ordersTracking => 'التتبع';

  @override
  String get ordersOneAtATime =>
      'توصيلة واحدة في كل مرة. أكمل الطلب الحالي قبل قبول طلب جديد.';

  @override
  String get ordersDelivered => 'تم التسليم';

  @override
  String ordersReceiversCount(int count) {
    return '$count مستلمين';
  }

  @override
  String get ordersCancelled => 'ملغي';

  @override
  String get ordersCancelledBeforePickup => 'أُلغي قبل الاستلام';

  @override
  String get ordersCancelledNoPayout =>
      'تم إلغاء الطلب. لم يتم تحصيل أي عناصر ولم يُطبَّق أي دفع.';

  @override
  String ordersCancelledReasonNoPayout(String reason) {
    return '$reason لم يُطبَّق أي دفع.';
  }

  @override
  String get ordersCompletedToday => 'مكتمل اليوم';

  @override
  String get ordersTodayNetEarnings => 'صافي أرباح اليوم';

  @override
  String get monthJan => 'يناير';

  @override
  String get monthFeb => 'فبراير';

  @override
  String get monthMar => 'مارس';

  @override
  String get monthApr => 'أبريل';

  @override
  String get monthMay => 'مايو';

  @override
  String get monthJun => 'يونيو';

  @override
  String get monthJul => 'يوليو';

  @override
  String get monthAug => 'أغسطس';

  @override
  String get monthSep => 'سبتمبر';

  @override
  String get monthOct => 'أكتوبر';

  @override
  String get monthNov => 'نوفمبر';

  @override
  String get monthDec => 'ديسمبر';

  @override
  String get monthJanShort => 'ينا';

  @override
  String get monthFebShort => 'فبر';

  @override
  String get monthMarShort => 'مار';

  @override
  String get monthAprShort => 'أبر';

  @override
  String get monthMayShort => 'مايو';

  @override
  String get monthJunShort => 'يون';

  @override
  String get monthJulShort => 'يول';

  @override
  String get monthAugShort => 'أغس';

  @override
  String get monthSepShort => 'سبت';

  @override
  String get monthOctShort => 'أكت';

  @override
  String get monthNovShort => 'نوف';

  @override
  String get monthDecShort => 'ديس';

  @override
  String get ordersLiveMap => 'الخريطة المباشرة';

  @override
  String ordersDropOffsCount(int count) {
    return '$count نقاط تسليم';
  }

  @override
  String ordersDistanceKm(String km) {
    return '$km كم';
  }

  @override
  String homeNearbyOffers(int count) {
    return '$count عروض قريبة';
  }

  @override
  String get errDriverNotVerified =>
      'يجب اعتماد حسابك قبل أن تتمكن من الاتصال.';

  @override
  String get errVehicleRequired => 'أضف مركبة قبل الاتصال.';

  @override
  String get errLocationRequired => 'الموقع مطلوب لتتمكن من الاتصال.';

  @override
  String get errDriverOffline => 'فعّل الاتصال لاستقبال الطلبات وقبولها.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsUnread(int count) {
    return '$count غير مقروء';
  }

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsEarlier => 'سابقًا';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات حتى الآن';

  @override
  String get notificationsUpToDate =>
      'أنت على اطلاع بكل جديد. ستظهر التنبيهات الجديدة هنا.';

  @override
  String get notifCategoryOrders => 'الطلبات';

  @override
  String get notifCategoryEarnings => 'الأرباح';

  @override
  String get notifCategoryDocuments => 'المستندات';

  @override
  String get notifCategoryService => 'تحديث الخدمة';

  @override
  String get homeBusyHint =>
      'لديك طلب قيد التنفيذ. ستعود لاستقبال الطلبات بعد إكماله.';

  @override
  String get errDriverBusy => 'أكمل طلبك الحالي أولاً.';

  @override
  String get errOrderUnavailable => 'الطلب لم يعد متاحاً.';

  @override
  String get errTooFarFromStop =>
      'اقترب من المحطة (خلال 500 م) قبل تأكيد الوصول.';

  @override
  String get errNotArrived => 'سجّل الوصول إلى المحطة قبل المتابعة.';

  @override
  String get errWaitNotElapsed => 'انتظر 15 دقيقة كاملة قبل الإلغاء.';

  @override
  String get gpsNotificationTitle => 'راش درايفر يعمل';

  @override
  String get gpsNotificationText =>
      'نشارك موقعك لاستقبال الطلبات وتتبع التوصيل.';

  @override
  String get errDeliveryCodeInvalid =>
      'رمز التسليم غير صحيح. اطلبه من المستلم مرة أخرى.';

  @override
  String get errDeliveryCodeUnavailable =>
      'لا يوجد رقم هاتف للمستلم لإرسال الرمز.';

  @override
  String get errAppUpdateRequired => 'حدّث تطبيق راش درايفر لتأكيد التسليم.';

  @override
  String get registerTitle => 'فصلك القادم يبدأ مع راش.';

  @override
  String get registerSubtitle => 'وصّل الطلبات في مدينتك، واربح وفق شروطك.';

  @override
  String get registerInfo =>
      'أنشئ حسابك، وارفع مستنداتك، ثم يتم التحقق منك لتبدأ التوصيل.';

  @override
  String get agreePrefix => 'أوافق على ';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get agreeAnd => ' و';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get agreeSuffix => '، بما في ذلك التحقق من أهلية السائق.';

  @override
  String get agreeRequired => 'يرجى الموافقة على شروط الخدمة وسياسة الخصوصية.';
}
