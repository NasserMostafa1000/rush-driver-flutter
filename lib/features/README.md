# Features — Rush Driver

كل مجلد هنا يمثل Feature مستقلاً باتباع Clean Architecture:

```text
<feature>/
  data/datasources|models|repositories
  domain/entities|repositories|usecases
  presentation/pages|widgets|providers
```

المجلدات محفوظة بـ `.gitkeep` حتى يبدأ تنفيذ الـ Feature.

## Driver feature map

| Feature | الغرض |
|---------|--------|
| `authentication` | تسجيل دخول / OTP / جلسة السائق |
| `onboarding` | تعريف التطبيق + موافقات |
| `home` | لوحة السائق / العروض القريبة |
| `availability` | أونلاين / أوفلاين + جاهزية الاستقبال |
| `orders` | عروض الطلبات، القبول/الرفض، الطلبات النشطة |
| `tracking` | تتبع التوصيل النشط + تحديث الموقع |
| `earnings` | الأرباح، الملخصات، التحويلات |
| `vehicle` | بيانات المركبة والمستندات |
| `addresses` | مواقع مساعدة (إن لزم) |
| `payments` | محفظة / طرق استلام |
| `notifications` | إشعارات العروض والحالة |
| `profile` | الملف الشخصي والإعدادات |
| `support` | التذاكر والدعم |

> ملاحظة: تم استبدال features السوق (restaurants/cart/…) بميزات مناسبة لتطبيق السائق.
