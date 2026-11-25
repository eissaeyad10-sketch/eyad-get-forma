# FitPlan AI — Backend Package

الحزمة دي فيها Backend أولي متكامل لمشروع FitPlan AI باستخدام **Node.js + Express + PostgreSQL**، ومعاها ملف HTML الأصلي كما هو داخل `public/index.html`.

## الملفات
- `sql/schema.sql`: إنشاء الجداول وإضافة كتالوج التمارين والرياضيين.
- `src/server.js`: تشغيل السيرفر.
- `src/routes/auth.js`: التسجيل وتسجيل الدخول وتشفير كلمات المرور.
- `src/routes/data.js`: بيانات الملف الشخصي والتمارين والإلهام والخطط والتقدم.
- `src/middleware/auth.js`: حماية المسارات باستخدام JWT.
- `public/index.html`: واجهة الموقع الأصلية بدون إعادة تصميم.

## التشغيل محليًا
1. ثبّت Node.js إصدار 20 أو أحدث وPostgreSQL.
2. أنشئ قاعدة بيانات باسم `fitplan_ai`.
3. افتح PostgreSQL Query Tool أو pgAdmin وشغّل محتوى `sql/schema.sql` مرة واحدة.
4. انسخ `.env.example` إلى ملف جديد اسمه `.env`.
5. عدّل `DATABASE_URL` بكلمة مرور PostgreSQL عندك، واكتب قيمة عشوائية طويلة في `JWT_SECRET` (32 حرفًا على الأقل).
6. افتح Terminal داخل مجلد المشروع وشغّل:

```bash
npm install
npm run dev
```

7. افتح `http://localhost:3000`.
8. افحص الاتصال من `http://localhost:3000/api/health`.

## API endpoints
| Method | Endpoint | يحتاج تسجيل دخول؟ | الوظيفة |
|---|---|---:|---|
| POST | `/api/auth/register` | لا | إنشاء حساب |
| POST | `/api/auth/login` | لا | تسجيل الدخول وإرجاع JWT |
| GET | `/api/profile` | نعم | جلب الملف الشخصي |
| PUT | `/api/profile` | نعم | حفظ الملف الشخصي |
| GET | `/api/exercises` | لا | قائمة التمارين |
| GET | `/api/inspiration` | لا | قائمة الرياضيين |
| POST | `/api/workouts` | نعم | حفظ خطة مولدة |
| GET | `/api/workouts` | نعم | جلب خطط المستخدم |
| PUT | `/api/progress` | نعم | تسجيل إنجاز جلسة |
| GET | `/api/progress` | نعم | جلب سجل التقدم |

للمسارات المحمية أرسل Header بالشكل التالي: `Authorization: Bearer YOUR_TOKEN`.

## اختبار سريع
التسجيل:
```bash
curl -X POST http://localhost:3000/api/auth/register -H "Content-Type: application/json" -d '{"name":"Test User","email":"test@example.com","password":"StrongPass123"}'
```

تسجيل الدخول:
```bash
curl -X POST http://localhost:3000/api/auth/login -H "Content-Type: application/json" -d '{"email":"test@example.com","password":"StrongPass123"}'
```

## ملاحظة مهمة عن الواجهة
ملف HTML الأصلي موجود كما هو، وكان في الأصل يستخدم `localStorage` وحسابات تجريبية ومحرك توصية محلي. إنشاء الـ Backend لا يربطه تلقائيًا بالواجهة. الـ API جاهز، لكن يلزم تعديل وظائف الواجهة (`F.login`, `F.reg`, حفظ الـ profile، توليد الخطة، وتحديث progress) لاستدعاء هذه المسارات بدل التخزين المحلي. لم أزعم أن الربط أو استدعاء نموذج AI حقيقي تم بالفعل.

## حدود النسخة الأكاديمية
- مولّد الخطة الحالي في الواجهة ما زال Rule-Based Demo وليس نموذج AI حقيقي.
- لا تضع `DATABASE_URL` أو `JWT_SECRET` في HTML أو JavaScript بالمتصفح.
- استخدم صور الرياضيين فقط مع حقوق استخدام مناسبة، وأضف مصدر/ترخيص الصورة.
- بيانات التمارين عامة وليست وصفة طبية أو برنامجًا علاجيًا.
