# صانع تطبيقات بابا لبش

هذا مشروع بداية لتطبيق أندرويد عربي. يحتوي على:
- قفل واجهة بسيط، وزر واتساب للمطور.
- إنشاء حساب وتسجيل الدخول بالبريد وكلمة المرور عبر Firebase Authentication.
- اختيار ملف ZIP ورفعه إلى Firebase Storage.
- إنشاء طلب بناء ومتابعة حالته من Firestore.
- تنزيل APK بعد أن ينشره GitHub Actions في Firebase Storage.

## مهم قبل التشغيل

هذا ليس ملف APK جاهزًا، ولا يعمل بمجرد فك الضغط. يلزم إعداد الخدمات التالية مرة واحدة:

1. إنشاء مشروع Firebase وتفعيل **Authentication > Email/Password**.
2. إنشاء Firestore Database وFirebase Storage.
3. استبدال القيم التجريبية في `lib/firebase_options.dart` بقيم تطبيق Android من إعدادات Firebase. من دون هذه القيم لن تفتح شاشة التطبيق، وستظهر شاشة توضح أن إعداد Firebase ناقص.
4. نشر قواعد Firestore وStorage المناسبة. لا تجعل قواعد قاعدة البيانات أو الملفات مفتوحة للعامة.
5. رفع هذا المشروع إلى مستودع GitHub اسمه مثلًا `BabaLabsh_App_Maker` على فرع `main`.
6. تأكد أن اسم ملف سير العمل هو `.github/workflows/build.yml` وأنه موجود على الفرع الافتراضي للمستودع. من تبويب Actions يجب أن يظهر سير العمل باسم Build customer Flutter ZIP into APK. عدم ظهور تشغيلات قبل إرسال طلب بناء أمر طبيعي.

7. في إعدادات GitHub > Secrets and variables > Actions، أضف الأسرار:
   - `FIREBASE_SERVICE_ACCOUNT_JSON`: محتوى مفتاح حساب خدمة Firebase بصيغة JSON.
   - `FIREBASE_STORAGE_BUCKET`: اسم حاوية التخزين، مثل `your-project.firebasestorage.app` أو الاسم الظاهر في Firebase.
   - `FIREBASE_PROJECT_ID`: معرّف مشروع Firebase.
8. من جهاز عليه Node.js، داخل مجلد `functions` نفّذ `npm install` ثم انشر Cloud Functions باستخدام Firebase CLI. اضبط معاملات الدالة:
   - `GITHUB_REPO_OWNER`: اسم مالك مستودع GitHub.
   - `GITHUB_REPO_NAME`: اسم المستودع.
   - السر `GITHUB_TOKEN`: رمز GitHub بصلاحية Actions: write على هذا المستودع فقط.
9. تأكد أن GitHub Actions مفعّلة، وأن GitHub Token له صلاحية Actions: write على المستودع نفسه، وأن اسم مالك المستودع واسمه مضبوطين في معاملات Firebase. الدالة لا تستطيع تشغيل سير العمل قبل إعداد هذه القيم.

## ملاحظات أمان

- رمز شاشة القفل `2242` موجود في كود التطبيق، لذلك هو قفل واجهة فقط وليس حماية حقيقية. لا تعتمد عليه لحماية بيانات أو مدفوعات.
- لا تضع GitHub Token أو مفتاح حساب الخدمة داخل تطبيق الهاتف. مكانهما الأسرار على الخادم وGitHub فقط.
- يلزم إضافة قواعد Firestore وStorage تقصر قراءة وكتابة كل مستخدم على ملفاته وطلبات بنائه. لا تنشر المشروع قبل إعداد القواعد.
- ملف ZIP المرفوع يجب أن يحتوي مشروع Flutter صالحًا وفيه `pubspec.yaml` ومجلد `lib`.
- تنزيل APK يستخدم رابطًا مؤقتًا صالحًا لمدة 7 أيام.

## الملفات الأساسية

- `lib/main.dart`: واجهات التطبيق وتسجيل الدخول والرفع والمتابعة والتنزيل.
- `lib/firebase_options.dart`: إعدادات Firebase التي يجب استبدالها.
- `functions/index.js`: دالة خادم آمنة لبدء GitHub Actions.
- `.github/workflows/build.yml`: بناء APK من ZIP.
- `scripts/`: تحديث حالة البناء ورفع APK إلى Firebase Storage.

## نشر قواعد Firebase

بعد تثبيت Firebase CLI وتسجيل الدخول، نفّذ من جذر المشروع: `firebase deploy --only firestore:rules,firestore:indexes,storage`. ثم انشر الدوال من مجلد المشروع باستخدام `firebase deploy --only functions` بعد ضبط معاملات الدالة والسر كما هو موضح أعلاه.


## تنبيه مهم عند الرفع إلى GitHub

- ارفع **محتويات** مجلد `BabaLabsh_App_Maker` إلى جذر المستودع، بحيث يظهر مجلد `.github` وملف `pubspec.yaml` مباشرة في الصفحة الرئيسية للمستودع.
- تأكد أن المسار هو `.github/workflows/build.yml` وليس `BabaLabsh_App_Maker/.github/workflows/build.yml` داخل مجلد إضافي.
- سير العمل هذا يعمل بطلب `workflow_dispatch` من التطبيق بعد رفع ZIP إلى Firebase؛ رفع الملفات إلى فرع `main` وحده لا يشغّل بناء مشروع مستخدم، لأنه يحتاج `job_id` و`source_url`.
- تم وضع `timeout-minutes` داخل المهمة `build` حسب صيغة GitHub Actions الصحيحة.
