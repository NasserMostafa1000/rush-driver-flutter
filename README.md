# Rush Driver

تطبيق سائق التوصيل لمنصة **Rush** — مبني بـ **Flutter** باستخدام **Clean Architecture** وتنظيم **Feature-First**.

> هذه المرحلة: **Architecture & Skeleton فقط** — لا Features منفَّذة ولا UI حقيقي بعد.

المشروع الشقيق لتطبيق العميل: `../delivery_app`  
الـ Backend المشترك: `../Rush-Backend` (`/api/v1` + Driver endpoints)

---

## الفكرة

**Rush Driver** يمكّن السائق من:

- استقبال عروض الطلبات القريبة
- القبول / الرفض / تحديث حالة التوصيل
- العمل أونلاين مع بث الموقع
- متابعة الأرباح والتحويلات

مصمم من اليوم الأول ليكون Modular وقابلًا للتوسع بدون إعادة هيكلة.

---

## Architecture

```text
Presentation  →  Domain  ←  Data
     ↑              ↑
   Riverpod      UseCases / Entities
     ↑
   GoRouter / Theme / L10n
```

| Layer | المسؤولية |
|--------|-----------|
| **Presentation** | UI, Widgets, Riverpod Providers |
| **Domain** | Entities, Repository contracts, UseCases |
| **Data** | Datasources, DTOs/Models, Repository implementations |
| **Core** | Config, Network, Routing, Theme, DI, Errors, Utils |
| **Shared** | Widgets/Models/Enums مشتركة بين أكثر من Feature |

اتجاه الاعتماديات: `Presentation → Domain ← Data`. الـ Domain لا يعرف Flutter UI ولا Dio.

---

## تنظيم المجلدات

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   ├── constants/
│   ├── di/
│   ├── errors/
│   ├── extensions/
│   ├── helpers/
│   ├── localization/
│   ├── network/
│   ├── routing/
│   ├── services/
│   ├── theme/
│   └── utils/
├── shared/
│   ├── enums/
│   ├── mixins/
│   ├── models/
│   └── widgets/
└── features/
    ├── authentication/
    ├── onboarding/
    ├── home/
    ├── availability/
    ├── orders/
    ├── tracking/
    ├── earnings/
    ├── vehicle/
    ├── addresses/
    ├── payments/
    ├── notifications/
    ├── profile/
    └── support/
```

كل Feature:

```text
data/datasources|models|repositories
domain/entities|repositories|usecases
presentation/pages|widgets|providers
```

---

## Stack

- **State / DI:** Riverpod
- **Navigation:** GoRouter
- **HTTP:** Dio + Auth / Error / Logging interceptors
- **Errors:** `Either<Failure, T>` (dartz)
- **i18n:** AR / EN + RTL
- **Config:** `--dart-define=ENV|API_BASE_URL|API_HOST|USE_MOCK`

---

## تشغيل المشروع

```powershell
cd E:\Rush\driver_app
flutter pub get
flutter gen-l10n
flutter analyze
flutter run
```

Live API مثال:

```powershell
flutter run --dart-define=API_BASE_URL=http://187.124.210.152:8010/api/v1
```

---

## إضافة Feature جديدة

1. استخدم المجلد الجاهز تحت `lib/features/<name>/`.
2. أضف Entity + Repository contract في `domain/`.
3. نفّذ Model + Datasource + RepositoryImpl في `data/`.
4. اربط UseCase + Riverpod providers في `presentation/`.
5. سجّل المسار في `route_paths.dart` / `route_names.dart` / `app_router.dart`.
6. أضف النصوص في `app_en.arb` و `app_ar.arb` ثم `flutter gen-l10n`.
7. شغّل `flutter analyze`.

راجع [CONTRIBUTING.md](CONTRIBUTING.md).

---

## ما لم يُنفَّذ بعد (متعمد)

- لا شاشات Features حقيقية
- لا ربط API فعلي داخل Features
- لا بيانات وهمية / Business Logic
- Placeholder واحد فقط: `SkeletonHomePage`
