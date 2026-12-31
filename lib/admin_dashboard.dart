import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const _adminGreen=Color(0xFF073D29);
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});
  Future<void> changeStatus(BuildContext context,String id,String status) async {
    try {
      await FirebaseFirestore.instance.collection('requests').doc(id).update({'status':status});
      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم تحديث حالة الطلب.')));
    } on FirebaseException catch(e) {
      if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('تعذر تحديث الطلب: ${e.message ?? e.code}')));
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('لوحة إدارة FRUTEM')),
    body:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
      stream:FirebaseFirestore.instance.collection('requests').snapshots(),
      builder:(context,s){
        if(s.hasError)return const Center(child:Text('تعذر تحميل الطلبات. تحقق من صلاحيات الإدارة.'));
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        final docs=s.data?.docs.toList()??[];
        docs.sort((x,y){final a=x.data()['createdAt'];final b=y.data()['createdAt'];if(a is Timestamp&&b is Timestamp)return b.compareTo(a);return 0;});
        if(docs.isEmpty)return const Center(child:Text('لا توجد طلبات واردة حتى الآن.'));
        return ListView(padding:const EdgeInsets.all(16),children:[
          Text('إجمالي الطلبات: ${docs.length}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold,color:_adminGreen)),
          const SizedBox(height:12),
          ...docs.map((doc){final r=doc.data();return Card(color:Colors.white,margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('طلب رقم: ${doc.id}',style:const TextStyle(fontWeight:FontWeight.bold,color:_adminGreen)),
            const SizedBox(height:8),Text('الاسم: ${r['name']??'-'}'),Text('الجوال: ${r['phone']??'-'}'),
            Text('النوع: ${r['type']??'-'}'),Text('الكمية: ${r['quantity']??'-'} كجم'),
            Text('المدينة: ${r['city']??'-'}'),Text('العنوان: ${r['address']??'-'}'),
            if((r['notes']??'').toString().isNotEmpty)Text('ملاحظات: ${r['notes']}'),
            const SizedBox(height:8),
            DropdownButtonFormField<String>(
              value:(r['status'] as String?)??'قيد المراجعة',decoration:const InputDecoration(labelText:'حالة الطلب'),
              items:const [
                DropdownMenuItem(value:'قيد المراجعة',child:Text('قيد المراجعة')),
                DropdownMenuItem(value:'تمت الموافقة',child:Text('تمت الموافقة')),
                DropdownMenuItem(value:'تم تحديد موعد الاستلام',child:Text('تم تحديد موعد الاستلام')),
                DropdownMenuItem(value:'تم الاستلام',child:Text('تم الاستلام')),
                DropdownMenuItem(value:'مرفوض',child:Text('مرفوض')),
              ],
              onChanged:(v){if(v!=null)changeStatus(context,doc.id,v);},
            ),
          ])));}),
        ]);
      },
    ),
  );
}
