import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'main.dart';

const frutemAdminUids = <String>{
  'etjxT3xX0wa3Y3hLXVTrSxv6kHi2',
  '9OFqXwvUm8MInxstCKqgCKYzOu22',
};

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, s) {
      if (s.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      final user=s.data;
      if(user==null) return const LoginPage();
      return HomePage(isAdmin: frutemAdminUids.contains(user.uid));
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState()=>_LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email=TextEditingController(), password=TextEditingController();
  bool busy=false, creating=false, hidden=true;
  @override void dispose(){email.dispose();password.dispose();super.dispose();}
  Future<void> submit() async {
    if(email.text.trim().isEmpty || password.text.length<6){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('أدخل البريد وكلمة مرور من 6 أحرف على الأقل.'))); return;
    }
    setState(()=>busy=true);
    try {
      if(creating) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.text.trim(),password:password.text);
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email:email.text.trim(),password:password.text);
      }
    } on FirebaseAuthException catch(e) {
      if(!mounted)return;
      final msg=switch(e.code){
        'user-not-found' || 'invalid-credential' => 'بيانات الدخول غير صحيحة.',
        'wrong-password'=>'كلمة المرور غير صحيحة.',
        'email-already-in-use'=>'هذا البريد مسجل بالفعل.',
        'weak-password'=>'كلمة المرور ضعيفة.',
        'invalid-email'=>'صيغة البريد غير صحيحة.',
        'network-request-failed'=>'تحقق من اتصال الإنترنت.',
        _=>'تعذر تسجيل الدخول (${e.code}).',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(msg)));
    } finally {if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFF7F3E9),
    body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Icon(Icons.eco_outlined,color:Color(0xFF073D29),size:66),
      const SizedBox(height:12),
      const Text('FRUTEM',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF073D29),fontWeight:FontWeight.w900,fontSize:30,letterSpacing:2)),
      const SizedBox(height:8),
      Text(creating?'إنشاء حساب جديد':'تسجيل الدخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:24),
      TextField(controller:email,keyboardType:TextInputType.emailAddress,textDirection:TextDirection.ltr,decoration:const InputDecoration(labelText:'البريد الإلكتروني',prefixIcon:Icon(Icons.email_outlined))),
      const SizedBox(height:12),
      TextField(controller:password,obscureText:hidden,textDirection:TextDirection.ltr,decoration:InputDecoration(labelText:'كلمة المرور',prefixIcon:const Icon(Icons.lock_outline),suffixIcon:IconButton(onPressed:()=>setState(()=>hidden=!hidden),icon:Icon(hidden?Icons.visibility_outlined:Icons.visibility_off_outlined)))),
      const SizedBox(height:18),
      FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:const Color(0xFF073D29),padding:const EdgeInsets.symmetric(vertical:15)),child:busy?const SizedBox(width:20,height:20,child:CircularProgressIndicator(color:Colors.white,strokeWidth:2)):Text(creating?'إنشاء الحساب':'دخول')),
      TextButton(onPressed:busy?null:()=>setState(()=>creating=!creating),child:Text(creating?'لديك حساب؟ سجّل الدخول':'إنشاء حساب جديد')),
      const Text('حسابات الإدارة تُنشأ مسبقاً من فريق التطبيق.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54,fontSize:12)),
    ]))))),
  );
}
