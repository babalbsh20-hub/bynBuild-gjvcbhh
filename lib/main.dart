import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';

const Color purple = Color(0xFF351078);
const Color gold = Color(0xFFFFD45C);
const String whatsappNumber = '201113375050';
const String lockPassword = '2242'; // Simple in-app screen lock, not secure authentication.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? startupError;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    startupError = e.toString();
  }
  runApp(BabaLabshApp(startupError: startupError));
}

class BabaLabshApp extends StatelessWidget {
  final String? startupError;
  const BabaLabshApp({super.key, this.startupError});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'صانع تطبيقات بابا لبش',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: purple, scaffoldBackgroundColor: const Color(0xFFF7F3FF), fontFamily: 'Roboto'),
        home: startupError == null
            ? const LockPage()
            : FirebaseSetupErrorPage(message: startupError!),
      );
}

class FirebaseSetupErrorPage extends StatelessWidget {
  final String message;
  const FirebaseSetupErrorPage({super.key, required this.message});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'إعداد Firebase غير مكتمل',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'أضف إعدادات مشروع Firebase الحقيقية ثم أعد بناء التطبيق. راجع ملف README_AR.md.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );
}

class LockPage extends StatefulWidget {
  const LockPage({super.key});
  @override
  State<LockPage> createState() => _LockPageState();
}
class _LockPageState extends State<LockPage> {
  final code = TextEditingController();
  String? error;
  @override
  void dispose() { code.dispose(); super.dispose(); }
  Future<void> contact() async {
    final uri = Uri.parse('https://wa.me/$whatsappNumber');
    if (await canLaunchUrl(uri)) { await launchUrl(uri, mode: LaunchMode.externalApplication); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF17043D), Color(0xFF5420A0), Color(0xFF17043D)])),
      child: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.rocket_launch_rounded, size: 88, color: gold), const SizedBox(height: 16),
        const Text('صانع تطبيقات\nبابا لبش', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 34), TextField(controller: code, obscureText: true, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: const InputDecoration(filled: true, fillColor: Colors.white, hintText: 'كلمة المرور', prefixIcon: Icon(Icons.lock))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Colors.orangeAccent))),
        const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton(onPressed: () { if (code.text == lockPassword) { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGate())); } else { setState(() => error = 'كلمة المرور غير صحيحة'); } }, child: const Text('دخول'))),
        const Spacer(), SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: contact, icon: const Icon(Icons.chat, color: Colors.green), label: const Text('التواصل مع المطور عبر واتساب', style: TextStyle(color: Colors.white)), style: OutlinedButton.styleFrom(side: const BorderSide(color: gold)))),
      ]))),
    ),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const LoadingPage();
      return snapshot.data == null ? const AuthPage() : const HomePage();
    },
  );
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false;
  String? error;
  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    try {
      if (register) {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.text.trim(), password: password.text);
        await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({'email': email.text.trim(), 'createdAt': FieldValue.serverTimestamp()});
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: password.text);
      }
    } on FirebaseAuthException catch (e) { setState(() => error = e.message ?? 'تعذر إتمام العملية'); }
      catch (_) { setState(() => error = 'حدث خطأ. راجع إعدادات Firebase والإنترنت.'); }
    if (mounted) setState(() => busy = false);
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حساب المستخدم')),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(children: [
      const Icon(Icons.rocket_launch, size: 64, color: purple), const SizedBox(height: 12), Text(register ? 'إنشاء حساب جديد' : 'تسجيل الدخول', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 22), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
      const SizedBox(height: 12), TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور (8 أحرف على الأقل)', border: OutlineInputBorder())),
      if (error != null) Padding(padding: const EdgeInsets.all(8), child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 16), SizedBox(width: double.infinity, child: FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'انتظر...' : register ? 'إنشاء الحساب' : 'دخول'))),
      TextButton(onPressed: () => setState(() { register = !register; error = null; }), child: Text(register ? 'لديك حساب؟ سجل الدخول' : 'ليس لديك حساب؟ أنشئ حسابًا')),
    ]))),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  bool uploading = false;
  String? message;
  Future<void> chooseAndUpload() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['zip'], withData: true);
    if (picked == null) return;
    final file = picked.files.single;
    if (file.size <= 0 || file.size > 100 * 1024 * 1024) {
      setState(() => message = 'حجم الملف غير مناسب. الحد الأقصى 100 ميجابايت.');
      return;
    }
    if (file.bytes == null) { setState(() => message = 'تعذر قراءة الملف. اختره مرة أخرى.'); return; }
    final jobId = DateTime.now().millisecondsSinceEpoch.toString();
    setState(() { uploading = true; message = null; });
    try {
      final path = 'projects/${user.uid}/$jobId.zip';
      await FirebaseStorage.instance.ref(path).putData(file.bytes!, SettableMetadata(contentType: 'application/zip'));
      await FirebaseFirestore.instance.collection('buildJobs').doc(jobId).set({'uid': user.uid, 'fileName': file.name, 'storagePath': path, 'status': 'uploaded', 'createdAt': FieldValue.serverTimestamp()});
      await FirebaseFunctions.instance.httpsCallable('startBuild').call({'jobId': jobId});
      if (mounted) setState(() => message = 'تم رفع المشروع وإرسال طلب البناء.');
    } on FirebaseFunctionsException catch (e) { if (mounted) setState(() => message = 'تم الرفع، لكن تعذر بدء البناء: ${e.message ?? e.code}'); }
      catch (_) { if (mounted) setState(() => message = 'حدث خطأ أثناء الرفع أو بدء البناء.'); }
    if (mounted) setState(() => uploading = false);
  }
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(appBar: AppBar(title: const Text('صانع تطبيقات بابا لبش'), actions: [IconButton(tooltip: 'تسجيل الخروج', onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF7137C7)]), borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أهلاً بك 👑', style: TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('ارفع مشروع Flutter بصيغة ZIP وابدأ بناء APK', style: TextStyle(color: Colors.white))])),
        const SizedBox(height: 18), Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [const Icon(Icons.folder_zip, size: 48, color: purple), const SizedBox(height: 8), const Text('رفع مشروع جديد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), const Text('اختر ملف ZIP يحتوي على pubspec.yaml ومجلد lib'), const SizedBox(height: 12), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: uploading ? null : chooseAndUpload, icon: const Icon(Icons.upload_file), label: Text(uploading ? 'جارٍ الرفع...' : 'اختيار ملف ZIP')))]))),
        if (message != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(message!, textAlign: TextAlign.center)),
        const Padding(padding: EdgeInsets.only(top: 14, bottom: 8), child: Text('متابعة البناء', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: FirebaseFirestore.instance.collection('buildJobs').where('uid', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots(), builder: (context, snap) {
          if (snap.hasError) return const Text('تعذر تحميل طلبات البناء.');
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Text('لا توجد مشاريع مرفوعة حتى الآن.');
          return Column(children: snap.data!.docs.map((doc) {
            final data = doc.data(); final status = (data['status'] ?? 'uploaded').toString(); final apkUrl = data['apkUrl'] as String?;
            final statusText = {'uploaded':'تم الرفع', 'queued':'في قائمة الانتظار', 'building':'جاري البناء', 'complete':'اكتمل البناء', 'failed':'فشل البناء'}[status] ?? status;
            return Card(child: ListTile(leading: Icon(status == 'complete' ? Icons.check_circle : status == 'failed' ? Icons.error : Icons.build_circle, color: status == 'failed' ? Colors.red : Colors.green), title: Text((data['fileName'] ?? 'مشروع ZIP').toString()), subtitle: Text(statusText), trailing: apkUrl == null ? null : IconButton(tooltip: 'تنزيل APK', icon: const Icon(Icons.download, color: Colors.green), onPressed: () async { final uri = Uri.tryParse(apkUrl); if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication); }))); }).toList());
        }),
      ]),
    );
  }
}
