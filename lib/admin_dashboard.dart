import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const _adminGreen = Color(0xFF073D29);

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> changeStatus(BuildContext context, String id, String status) async {
    try {
      await FirebaseFirestore.instance.collection('requests').doc(id).update({'status': status});
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث حالة الطلب.')));
      }
    } on FirebaseException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تحديث الطلب: ${e.message ?? e.code}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('لوحة إدارة FRUTEM'),
      actions: [
        IconButton(
          tooltip: 'إدارة الحسابات المعتمدة',
          icon: const Icon(Icons.verified_user_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApprovedUsersPage())),
        ),
      ],
    ),
    body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('requests').snapshots(),
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('تعذر تحميل الطلبات. تحقق من صلاحيات الإدارة.'));
        if (s.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final docs = s.data?.docs.toList() ?? [];
        docs.sort((x, y) {
          final a = x.data()['createdAt'];
          final b = y.data()['createdAt'];
          if (a is Timestamp && b is Timestamp) return b.compareTo(a);
          return 0;
        });
        if (docs.isEmpty) return const Center(child: Text('لا توجد طلبات واردة حتى الآن.'));
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('إجمالي الطلبات: ${docs.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _adminGreen)),
          const SizedBox(height: 12),
          ...docs.map((doc) {
            final r = doc.data();
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('طلب رقم: ${doc.id}', style: const TextStyle(fontWeight: FontWeight.bold, color: _adminGreen)),
                  const SizedBox(height: 8),
                  Text('الاسم: ${r['name'] ?? '-'}'),
                  Text('الجوال: ${r['phone'] ?? '-'}'),
                  Text('النوع: ${r['type'] ?? '-'}'),
                  Text('الكمية: ${r['quantity'] ?? '-'} كجم'),
                  Text('المدينة: ${r['city'] ?? '-'}'),
                  Text('العنوان: ${r['address'] ?? '-'}'),
                  if ((r['notes'] ?? '').toString().isNotEmpty) Text('ملاحظات: ${r['notes']}'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: (r['status'] as String?) ?? 'قيد المراجعة',
                    decoration: const InputDecoration(labelText: 'حالة الطلب'),
                    items: const [
                      DropdownMenuItem(value: 'قيد المراجعة', child: Text('قيد المراجعة')),
                      DropdownMenuItem(value: 'تمت الموافقة', child: Text('تمت الموافقة')),
                      DropdownMenuItem(value: 'تم تحديد موعد الاستلام', child: Text('تم تحديد موعد الاستلام')),
                      DropdownMenuItem(value: 'تم الاستلام', child: Text('تم الاستلام')),
                      DropdownMenuItem(value: 'مرفوض', child: Text('مرفوض')),
                    ],
                    onChanged: (v) { if (v != null) changeStatus(context, doc.id, v); },
                  ),
                ]),
              ),
            );
          }),
        ]);
      },
    ),
  );
}

class ApprovedUsersPage extends StatefulWidget {
  const ApprovedUsersPage({super.key});
  @override
  State<ApprovedUsersPage> createState() => _ApprovedUsersPageState();
}

class _ApprovedUsersPageState extends State<ApprovedUsersPage> {
  final email = TextEditingController();
  bool saving = false;

  @override
  void dispose() { email.dispose(); super.dispose(); }

  Future<void> approve() async {
    final address = email.text.trim().toLowerCase();
    if (!address.contains('@') || !address.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل بريدًا إلكترونيًا صحيحًا.')));
      return;
    }
    setState(() => saving = true);
    try {
      await FirebaseFirestore.instance.collection('approved_users').doc(address).set({
        'email': address,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      email.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اعتماد الحساب. يمكنه الآن تسجيل الدخول.')));
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر اعتماد الحساب: ${e.message ?? e.code}')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> revoke(String address) async {
    try {
      await FirebaseFirestore.instance.collection('approved_users').doc(address).delete();
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إلغاء الاعتماد: ${e.message ?? e.code}')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الحسابات المعتمدة')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('إضافة حساب مسموح له بالدخول', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _adminGreen)),
      const SizedBox(height: 8),
      const Text('أدخل البريد نفسه المستخدم في Google أو Apple أو الحساب المسجل بالبريد.'),
      const SizedBox(height: 12),
      TextField(
        controller: email,
        keyboardType: TextInputType.emailAddress,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: saving ? null : approve,
        style: FilledButton.styleFrom(backgroundColor: _adminGreen),
        child: saving ? const CircularProgressIndicator(color: Colors.white) : const Text('اعتماد الحساب'),
      ),
      const Divider(height: 32),
      const Text('الحسابات المسموح لها', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _adminGreen)),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('approved_users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Padding(padding: EdgeInsets.all(12), child: Text('تعذر تحميل الحسابات. انشر قواعد Firestore الجديدة أولاً.'));
          if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()));
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Padding(padding: EdgeInsets.all(12), child: Text('لم تتم إضافة حسابات بعد.'));
          return Column(children: docs.map((doc) => Card(
            child: ListTile(
              leading: const Icon(Icons.verified_user, color: _adminGreen),
              title: Text(doc.id, textDirection: TextDirection.ltr),
              subtitle: const Text('حساب معتمد'),
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => revoke(doc.id)),
            ),
          )).toList());
        },
      ),
    ]),
  );
}
