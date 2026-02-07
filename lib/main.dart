import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Snack Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Controller สำหรับรับค่า
  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  final CollectionReference _snacks = FirebaseFirestore.instance.collection('snack');

  // ฟังก์ชันเพิ่มข้อมูล
  Future<void> _addSnack() async {
    if (_nameCtrl.text.isEmpty) return; // ป้องกันค่าว่างง่ายๆ
    await _snacks.add({
      "snackName": _nameCtrl.text,
      "snackType": _typeCtrl.text,
      "snackPrice": _priceCtrl.text,
      "createdAt": FieldValue.serverTimestamp(),
    });
    _nameCtrl.clear();
    _typeCtrl.clear();
    _priceCtrl.clear();
    if (mounted) Navigator.pop(context); // ปิด Dialog
  }

  // ฟังก์ชันลบข้อมูล
  void _deleteSnack(String id) {
    _snacks.doc(id).delete();
  }

  // แสดง Popup กรอกข้อมูล
  void _showFormDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("เพิ่มขนมใหม่"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: "ชื่อขนม")),
            TextField(controller: _typeCtrl, decoration: InputDecoration(labelText: "ประเภท")),
            TextField(
              controller: _priceCtrl,
              decoration: InputDecoration(labelText: "ราคา"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("ยกเลิก")),
          ElevatedButton(onPressed: _addSnack, child: Text("บันทึก")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ร้านขนม (ฉบับย่อ)"),
        centerTitle: true,
        backgroundColor: Colors.orange.shade100,
      ),
      body: StreamBuilder(
        stream: _snacks.orderBy("createdAt", descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) return Center(child: Text("ยังไม่มีข้อมูล"));

          return ListView.builder(
            itemCount: docs.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;

              return Card(
                margin: EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.shade100,
                    child: Icon(Icons.cake, color: Colors.orange),
                  ),
                  title: Text(data['snackName'] ?? 'No Name',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${data['snackType']} | ราคา ${data['snackPrice']} บาท"),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red.shade300),
                    onPressed: () => _deleteSnack(id),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showFormDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}