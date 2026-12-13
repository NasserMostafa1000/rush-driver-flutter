/// Arabic text for screens that still carry English literals.
/// The app rebuilds on language change, so reading [trLanguage] is enough.
String trLanguage = 'en';

String tr(String en) =>
    trLanguage == 'ar' ? (_ar[en] ?? en) : en;

const Map<String, String> _ar = {
  // Help & support
  'Delivery & pickup': 'التوصيل والاستلام',
  'Delivery & pickup help': 'مساعدة في التوصيل والاستلام',
  'Earnings & withdrawals': 'الأرباح والسحب',
  'Account & documents': 'الحساب والمستندات',
  'Terms of Service & Disclaimer': 'شروط الخدمة وإخلاء المسؤولية',
  'Privacy Policy': 'سياسة الخصوصية',
  'Quick answer': 'إجابة سريعة',
  'Customer isn’t answering?': 'العميل لا يرد؟',
  'Call or message through the app. If you still can’t reach them, contact order support before leaving the location.':
      'اتصل أو راسل العميل من خلال التطبيق. إذا لم تتمكن من الوصول إليه، تواصل مع دعم الطلبات قبل مغادرة الموقع.',
  'Contact support': 'تواصل مع الدعم',
  'Report an issue': 'الإبلاغ عن مشكلة',
  'Report issue': 'الإبلاغ عن مشكلة',
  'Active delivery': 'توصيل جارٍ',
  'Pickup': 'الاستلام',
  'Customer': 'العميل',
  'Support ticket sent': 'تم إرسال طلب الدعم',
  'Help & support': 'المساعدة والدعم',
  'Find an answer or reach the RUSH team.':
      'ابحث عن إجابة أو تواصل مع فريق RUSH.',
  'Need help with this delivery?': 'تحتاج مساعدة في هذا التوصيل؟',
  // Ratings
  'Ratings & feedback': 'التقييمات والآراء',
  'What customers appreciate': 'ما يقدّره العملاء',
  'Recent feedback': 'أحدث الآراء',
  'No customer ratings yet. Completed deliveries will show here.':
      'لا توجد تقييمات بعد. ستظهر هنا بعد إتمام التوصيلات.',
  'Ratings reflect customer feedback, not cancelled orders.':
      'التقييمات تعكس آراء العملاء، ولا تشمل الطلبات الملغاة.',
  'Today': 'اليوم',
  'Yesterday': 'أمس',
  'Friendly': 'ودود',
  'On time': 'في الموعد',
  'Careful': 'حريص',
  // Vehicle
  'Approved for delivery': 'معتمدة للتوصيل',
  'Pending review': 'قيد المراجعة',
  'Vehicle type': 'نوع المركبة',
  'Make & model': 'الشركة والطراز',
  'Color': 'اللون',
  'Plate': 'رقم اللوحة',
  'Registration': 'الاستمارة',
  'Plate or document changes may need a new review before you can go online.':
      'تغيير اللوحة أو المستندات قد يتطلب مراجعة جديدة قبل أن تتمكن من العمل.',
  'Save vehicle changes': 'حفظ تعديلات المركبة',
  'Document link copied': 'تم نسخ رابط المستند',
  'Vehicle changes saved': 'تم حفظ تعديلات المركبة',
  'Your vehicle': 'مركبتي',
  'New file ready to upload': 'ملف جديد جاهز للرفع',
  'Add registration document': 'أضف مستند الاستمارة',
  'On file': 'مرفوع',
  'View': 'عرض',
  'Verified': 'موثّق',
  // Edit profile
  'Full name': 'الاسم الكامل',
  'Phone number': 'رقم الهاتف',
  'Changing your number requires verification': 'تغيير رقمك يتطلب التحقق',
  'Email': 'البريد الإلكتروني',
  'Your latest changes were saved successfully.': 'تم حفظ تعديلاتك بنجاح.',
  'Save changes': 'حفظ التعديلات',
  'Edit profile': 'تعديل الملف الشخصي',
  'Change photo': 'تغيير الصورة',
  // Documents
  'Documents': 'المستندات',
  'Personal photo': 'الصورة الشخصية',
  'National ID (front)': 'الهوية (الوجه الأمامي)',
  'National ID (back)': 'الهوية (الوجه الخلفي)',
  'Driving license': 'رخصة القيادة',
  'Vehicle registration': 'استمارة المركبة',
  'Vehicle photo': 'صورة المركبة',
  'Uploaded': 'مرفوع',
  'Not uploaded': 'غير مرفوع',
  // Image picker
  'Gallery': 'المعرض',
  'Camera': 'الكاميرا',
};
