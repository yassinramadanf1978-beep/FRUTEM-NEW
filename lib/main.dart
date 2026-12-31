import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const forest = Color(0xFF073D29);
const deepForest = Color(0xFF062D20);
const gold = Color(0xFFD8BE69);
const cream = Color(0xFFF7F3E9);
const ink = Color(0xFF18352A);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FrutemApp());
}

class FrutemApp extends StatelessWidget {
  const FrutemApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FRUTEM',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar', 'SA'),
    supportedLocales: const [Locale('ar', 'SA')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Arial',
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(seedColor: forest),
      appBarTheme: const AppBarTheme(backgroundColor: forest, foregroundColor: Colors.white, centerTitle: true),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    ),
    home: const HomePage(),
  );
}

class LocalRequests {
  static const key = 'frutem_local_requests';
  static Future<List<Map<String, dynamic>>> all() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(key);
    if (raw == null) return [];
    try { return (jsonDecode(raw) as List).cast<Map<String, dynamic>>(); } catch (_) { return []; }
  }
  static Future<void> add(Map<String, dynamic> request) async {
    final p = await SharedPreferences.getInstance();
    final rows = await all();
    rows.insert(0, request);
    await p.setString(key, jsonEncode(rows));
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const HomeContent(), const RequestFormPage(), const TrackPage(), const AboutPage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('FRUTEM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        actions: [IconButton(onPressed: () => showAboutDialog(context: context, applicationName: 'FRUTEM', applicationVersion: '1.0.0', children: const [Text('تطبيق مبادرة جمع نواة التمر.')]), icon: const Icon(Icons.info_outline))],
      ),
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Colors.white, indicatorColor: const Color(0xFFE6EEDC),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), label: 'طلب استلام'),
          NavigationDestination(icon: Icon(Icons.track_changes_outlined), label: 'طلباتي'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'عن المبادرة'),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [forest, deepForest], begin: Alignment.topRight, end: Alignment.bottomLeft)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [SvgPicture.asset('assets/images/frutem_logo.svg', width: 58, height: 58), const SizedBox(width: 12), const Text('FRUTEM', style: TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 2))]),
        const SizedBox(height: 18),
        const Text('نحوّل نواة التمر إلى فرصة جديدة', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold, height: 1.5)),
        const SizedBox(height: 8),
        const Text('ساهم معنا في جمع نوى التمر وإعادة الاستفادة منها.', style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.7)),
      ]),
    ),
    const SizedBox(height: 20),
    _ActionCard(title: 'اطلب شاحنة لجمع نواة التمر', subtitle: 'سجّل الكمية وموقع الاستلام', icon: Icons.local_shipping_outlined, primary: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RequestFormPage()))),
    const SizedBox(height: 12),
    Card(
      elevation: 0,
      color: const Color(0xFFE6EEDC),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.chat, color: Color(0xFF168A52), size: 32),
        title: const Text('تواصل معنا عبر واتساب', style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
        subtitle: const Text('+966 59 307 6749', textDirection: TextDirection.ltr, textAlign: TextAlign.right),
        trailing: const Icon(Icons.open_in_new, color: forest),
        onTap: () async {
          final uri = Uri.parse('https://wa.me/966593076749');
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        },
      ),
    ),
    const SizedBox(height: 12),
    _ActionCard(title: 'تابع طلباتك', subtitle: 'اعرض الطلبات المحفوظة على هذا الجهاز', icon: Icons.manage_search_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrackPage()))),
    const SizedBox(height: 22),
    const Text('كيف تعمل المبادرة؟', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const Row(children: [
      Expanded(child: _StepCard(number: '١', title: 'سجّل الكمية', icon: Icons.edit_note_rounded)),
      SizedBox(width: 8), Expanded(child: _StepCard(number: '٢', title: 'جهّز النوى', icon: Icons.inventory_2_outlined)),
      SizedBox(width: 8), Expanded(child: _StepCard(number: '٣', title: 'نسّق الاستلام', icon: Icons.local_shipping_outlined)),
    ]),
    const SizedBox(height: 16),
    const Text('ملاحظة: هذه النسخة تحفظ الطلبات على الجهاز فقط، ولا ترسلها إلى فريق الاستلام.', style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.6)),
  ]);
}

class _ActionCard extends StatelessWidget {
  final String title, subtitle; final IconData icon; final bool primary; final VoidCallback onTap;
  const _ActionCard({required this.title, required this.subtitle, required this.icon, required this.onTap, this.primary = false});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0, color: primary ? forest : const Color(0xFFECE0C2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: const EdgeInsets.all(17), child: Row(children: [
      Icon(icon, size: 30, color: primary ? gold : forest), const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primary ? Colors.white : ink)),
        const SizedBox(height: 5), Text(subtitle, style: TextStyle(fontSize: 12, color: primary ? Colors.white70 : ink.withOpacity(.75))),
      ])),
      Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: primary ? Colors.white : forest),
    ]))),
  );
}

class _StepCard extends StatelessWidget {
  final String number, title; final IconData icon;
  const _StepCard({required this.number, required this.title, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [Icon(icon, color: forest, size: 25), const SizedBox(height: 7), Text(number, style: const TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)), Text(title, textAlign: TextAlign.center, style: const TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600))]),
  );
}

class RequestFormPage extends StatefulWidget {
  const RequestFormPage({super.key});
  @override State<RequestFormPage> createState() => _RequestFormPageState();
}
class _RequestFormPageState extends State<RequestFormPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), phone = TextEditingController(), quantity = TextEditingController(), city = TextEditingController(), address = TextEditingController(), notes = TextEditingController();
  String type = 'فرد';
  bool saving = false;
  @override void dispose() { name.dispose(); phone.dispose(); quantity.dispose(); city.dispose(); address.dispose(); notes.dispose(); super.dispose(); }
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    final row = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name.text.trim(), 'phone': phone.text.trim(), 'type': type,
      'quantity': quantity.text.trim(), 'city': city.text.trim(), 'address': address.text.trim(),
      'notes': notes.text.trim(), 'created': DateTime.now().toIso8601String(),
      'status': 'محفوظ على الجهاز',
    };
    await LocalRequests.add(row);
    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الطلب على هذا الجهاز. لم يتم إرساله للاستلام.')));
    form.currentState!.reset();
    name.clear(); phone.clear(); quantity.clear(); city.clear(); address.clear(); notes.clear();
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('طلب استلام نواة التمر', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
    const SizedBox(height: 7), const Text('أدخل بياناتك والكمية وموقع الاستلام.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 18),
    Form(key: form, child: Column(children: [
      DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'نوع مقدم الطلب'), items: const [DropdownMenuItem(value: 'فرد', child: Text('فرد')), DropdownMenuItem(value: 'مصنع تمور', child: Text('مصنع تمور'))], onChanged: (v) => setState(() => type = v ?? 'فرد')),
      const SizedBox(height: 12),
      _field(name, 'الاسم', Icons.person_outline, validator: required),
      const SizedBox(height: 12), _field(phone, 'رقم الجوال', Icons.phone_outlined, keyboard: TextInputType.phone, validator: (v) { final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), ''); return d.length < 9 || d.length > 15 ? 'أدخل رقم جوال صحيحًا' : null; }),
      const SizedBox(height: 12), _field(quantity, 'الكمية بالكيلوجرام', Icons.scale_outlined, keyboard: const TextInputType.numberWithOptions(decimal: true), validator: (v) { final n = double.tryParse((v ?? '').replaceAll(',', '.')); return n == null || n <= 0 ? 'أدخل كمية أكبر من صفر' : null; }),
      const SizedBox(height: 12), _field(city, 'المدينة', Icons.location_city_outlined, validator: required),
      const SizedBox(height: 12), _field(address, 'العنوان بالتفصيل', Icons.location_on_outlined, maxLines: 2, validator: required),
      const SizedBox(height: 12), _field(notes, 'ملاحظات إضافية (اختياري)', Icons.notes_outlined, maxLines: 3),
      const SizedBox(height: 18), SizedBox(width: double.infinity, child: FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: forest, padding: const EdgeInsets.symmetric(vertical: 15)),
        onPressed: saving ? null : save, icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save_outlined),
        label: const Text('حفظ الطلب على الجهاز'),
      )),
      const SizedBox(height: 10), const Text('تنبيه: حفظ الطلب هنا لا يعني إرسال شاحنة أو تسجيل طلب لدى المبادرة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.brown, fontSize: 12, height: 1.6)),
    ])),
  ]);
  String? required(String? v) => v == null || v.trim().isEmpty ? 'هذا الحقل مطلوب' : null;
  Widget _field(TextEditingController c, String label, IconData icon, {TextInputType? keyboard, int maxLines = 1, String? Function(String?)? validator}) => TextFormField(controller: c, keyboardType: keyboard, maxLines: maxLines, validator: validator, decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)));
}

class TrackPage extends StatefulWidget {
  const TrackPage({super.key});
  @override State<TrackPage> createState() => _TrackPageState();
}
class _TrackPageState extends State<TrackPage> {
  List<Map<String, dynamic>> rows = []; bool loading = true;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async { final result = await LocalRequests.all(); if (mounted) setState(() { rows = result; loading = false; }); }
  @override
  Widget build(BuildContext context) => loading ? const Center(child: CircularProgressIndicator()) : rows.isEmpty
    ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('لا توجد طلبات محفوظة على هذا الجهاز حتى الآن.', textAlign: TextAlign.center)))
    : RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('الطلبات المحفوظة', style: TextStyle(fontSize: 22, color: ink, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      ...rows.map((r) => Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.inventory_2_outlined, color: forest), const SizedBox(width: 8), Expanded(child: Text('طلب رقم ${r['id']}', style: const TextStyle(fontWeight: FontWeight.bold, color: forest)))]),
        const SizedBox(height: 8), Text('الاسم: ${r['name']}'), Text('الكمية: ${r['quantity']} كجم'), Text('المدينة: ${r['city']}'), Text('العنوان: ${r['address']}'),
        const SizedBox(height: 8), const Text('الحالة: محفوظ على الجهاز فقط', style: TextStyle(color: Colors.brown, fontWeight: FontWeight.w600)),
      ])))),
    ]));
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(22)), child: Column(children: [
      SvgPicture.asset('assets/images/frutem_logo.svg', width: 116, height: 116), const SizedBox(height: 10),
      const Text('FRUTEM', style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
    ])),
    const SizedBox(height: 20), const Text('عن المبادرة', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), const Text('مبادرة تهدف إلى جمع نواة التمر من الأفراد ومصانع التمور، وتنظيم استلامها لإعادة الاستفادة منها.', style: TextStyle(height: 1.8, fontSize: 15)),
    const SizedBox(height: 16), const Text('كل نواة لها قيمة.', style: TextStyle(color: forest, fontWeight: FontWeight.bold, fontSize: 18)),
  ]);
}
