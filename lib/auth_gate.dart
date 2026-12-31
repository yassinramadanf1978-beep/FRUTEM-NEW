import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'admin_dashboard.dart';
import 'main.dart';

const frutemAdminUids = <String>{
  'etjxT3xX0wa3Y3hLXVTrSxv6kHi2',
  '9OFqXwvUm8MInxstCKqgCKYzOu22',
};
const _forest = Color(0xFF073D29);

Future<bool> _isApproved(User user) async {
  if (frutemAdminUids.contains(user.uid)) return true;
  final emailAddress = user.email?.trim().toLowerCase();
  if (emailAddress == null || emailAddress.isEmpty) return false;
  final approval = await FirebaseFirestore.instance
      .collection('approved_users').doc(emailAddress).get();
  return approval.exists && approval.data()?['active'] == true;
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return const LoginPage();
      if (frutemAdminUids.contains(user.uid)) return const HomePage(isAdmin: true);
      return FutureBuilder<bool>(
        future: _isApproved(user),
        builder: (context, approval) {
          if (approval.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (approval.hasError || approval.data != true) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (FirebaseAuth.instance.currentUser?.uid == user.uid) {
                FirebaseAuth.instance.signOut();
              }
            });
            return const LoginPage();
          }
          return const HomePage(isAdmin: false);
        },
      );
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool hidden = true;

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _finishLogin(UserCredential credential) async {
    final user = credential.user;
    if (user == null || !await _isApproved(user)) {
      await FirebaseAuth.instance.signOut();
      throw FirebaseAuthException(
        code: 'not-approved',
        message: 'هذا الحساب غير معتمد من إدارة FRUTEM.',
      );
    }
  }

  Future<void> _runLogin(Future<UserCredential> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final credential = await action();
      await _finishLogin(credential);
    } on FirebaseAuthException catch (authError) {
      final message = switch (authError.code) {
        'user-not-found' || 'invalid-credential' || 'wrong-password' => 'بيانات الدخول غير صحيحة.',
        'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة.',
        'network-request-failed' => 'تحقق من اتصال الإنترنت.',
        'account-exists-with-different-credential' => 'هذا البريد مرتبط بطريقة دخول أخرى.',
        'not-approved' => 'هذا الحساب غير معتمد. تواصل مع إدارة التطبيق.',
        'web-context-cancelled' || 'canceled' => 'تم إلغاء تسجيل الدخول.',
        _ => 'تعذر تسجيل الدخول. (${authError.code})',
      };
      _message(message);
    } catch (_) {
      _message('تعذر إكمال تسجيل الدخول. تحقق من إعدادات الحساب والاتصال.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _emailLogin() async {
    final address = email.text.trim().toLowerCase();
    if (address.isEmpty || password.text.isEmpty) {
      _message('أدخل البريد الإلكتروني وكلمة المرور.');
      return;
    }
    await _runLogin(() => FirebaseAuth.instance.signInWithEmailAndPassword(
      email: address, password: password.text,
    ));
  }

  Future<void> _googleLogin() async {
    await _runLogin(() async {
      _googleInitialization ??= GoogleSignIn.instance.initialize();
      await _googleInitialization;
      final account = await GoogleSignIn.instance.authenticate();
      final auth = account.authentication;
      final credential = GoogleAuthProvider.credential(idToken: auth.idToken);
      return FirebaseAuth.instance.signInWithCredential(credential);
    });
  }

  static Future<void>? _googleInitialization;

  Future<void> _appleLogin() async {
    await _runLogin(() => FirebaseAuth.instance.signInWithProvider(AppleAuthProvider()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7F3E9),
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.eco_outlined, color: _forest, size: 66),
          const SizedBox(height: 12),
          const Text('FRUTEM', textAlign: TextAlign.center,
            style: TextStyle(color: _forest, fontWeight: FontWeight.w900, fontSize: 30, letterSpacing: 2)),
          const SizedBox(height: 8),
          const Text('تسجيل الدخول', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ادخل إلى حسابك المعتمد للوصول إلى التطبيق', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(controller: email, keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined))),
          const SizedBox(height: 12),
          TextField(controller: password, obscureText: hidden, textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: 'كلمة المرور', prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
          const SizedBox(height: 18),
          FilledButton(onPressed: busy ? null : _emailLogin,
            style: FilledButton.styleFrom(backgroundColor: _forest, padding: const EdgeInsets.symmetric(vertical: 15)),
            child: busy ? const SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('دخول')),
          const SizedBox(height: 16),
          const Row(children: [
            Expanded(child: Divider()),
            Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('أو المتابعة باستخدام')),
            Expanded(child: Divider()),
          ]),
          const SizedBox(height: 14),
          OutlinedButton.icon(onPressed: busy ? null : _googleLogin,
            icon: const Icon(Icons.g_mobiledata, color: Color(0xFF4285F4), size: 30),
            label: const Text('المتابعة باستخدام Google'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.black87, backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14))),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: busy ? null : _appleLogin,
            icon: const Icon(Icons.apple, size: 25), label: const Text('المتابعة باستخدام Apple'),
            style: FilledButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14))),
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE6EEDC),
              border: Border.all(color: Colors.green.shade700), borderRadius: BorderRadius.circular(12)),
            child: const Row(children: [
              Icon(Icons.verified_user, color: Colors.green, size: 22), SizedBox(width: 8),
              Expanded(child: Text('يسمح بالدخول للحسابات المعتمدة فقط. لا يوجد إنشاء حساب جديد من التطبيق.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12))),
            ])),
        ]),
      ),
    ))),
  );
}
