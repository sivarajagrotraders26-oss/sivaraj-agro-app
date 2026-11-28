import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const SivarajApp());
}

class SivarajApp extends StatelessWidget {
  const SivarajApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}

// ----------------- லாகின் & OTP திரை -----------------
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final pinCtrl = TextEditingController();

  bool isOwner = false;
  bool otpSent = false;
  String currentOtp = '';

  void _sendOtp() {
    final name = nameCtrl.text.trim();
    final phone = phoneCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('உங்கள் பெயரை உள்ளிடவும்')));
      return;
    }
    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('10 இலக்க செல்போன் எண்ணை உள்ளிடவும்')));
      return;
    }
    final r = Random();
    currentOtp = (1000 + r.nextInt(9000)).toString();
    setState(() => otpSent = true);

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('பாதுகாப்பு OTP'),
        content: Text('வணக்கம் $name,\nஉங்கள் OTP எண்: $currentOtp'),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(c), child: const Text('சரி')),
        ],
      ),
    );
  }

  void _verifyOtp() {
    if (otpCtrl.text.trim() == currentOtp && currentOtp.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StorePage(userName: nameCtrl.text.trim(), userPhone: phoneCtrl.text.trim(), isOwner: false),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தவறான OTP!')));
    }
  }

  void _loginOwner() {
    if (pinCtrl.text.trim() == '222910') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const StorePage(userName: 'உரிமையாளர்', userPhone: '7010061548', isOwner: true),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தவறான PIN எண்!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.agriculture, size: 36, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 8),
                    const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                    const Text('விவசாய பாசன உபகரணங்கள்', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !isOwner ? const Color(0xFF1B5E20) : Colors.grey[200],
                              foregroundColor: !isOwner ? Colors.white : Colors.black87,
                            ),
                            onPressed: () => setState(() {
                              isOwner = false;
                              otpSent = false;
                            }),
                            child: const Text('வாடிக்கையாளர்'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isOwner ? const Color(0xFF1B5E20) : Colors.grey[200],
                              foregroundColor: isOwner ? Colors.white : Colors.black87,
                            ),
                            onPressed: () => setState(() => isOwner = true),
                            child: const Text('கடை நிர்வாகி'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!isOwner) ...[
                      if (!otpSent) ...[
                        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'உங்கள் பெயர்', border: OutlineInputBorder())),
                        const SizedBox(height: 10),
                        TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: '10 இலக்க போன் எண்', border: OutlineInputBorder(), counterText: '')),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                            onPressed: _sendOtp,
                            child: const Text('OTP பெறுக', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ] else ...[
                        Text('எண்: ${phoneCtrl.text}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        TextField(controller: otpCtrl, keyboardType: TextInputType.number, maxLength: 4, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, letterSpacing: 6, fontWeight: FontWeight.bold), decoration: const InputDecoration(labelText: '4 இலக்க OTP உள்ளிடவும்', border: OutlineInputBorder(), counterText: '')),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                            onPressed: _verifyOtp,
                            child: const Text('உள்நுழைக', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        TextButton(onPressed: () => setState(() => otpSent = false), child: const Text('எண்ணை மாற்றுக')),
                      ],
                    ] else ...[
                      TextField(controller: pinCtrl, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ரகசிய PIN எண்', border: OutlineInputBorder())),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
                          onPressed: _loginOwner,
                          child: const Text('நிர்வாகியாக நுழைக', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------- முதன்மை ஆப் பக்கம் -----------------
class StorePage extends StatefulWidget {
  final String userName, userPhone;
  final bool isOwner;
  const StorePage({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int tabIdx = 0;
  final db = FirebaseFirestore.instance;
  final phone = "917010061548";

  void _sendWA(String text) async {
    final u = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOwner ? 'நிர்வாக பலகை (Owner)' : 'சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: const TextStyle(color: Colors.white, fontSize: 16)),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.white),
            onPressed: () async {
              final u = Uri.parse("tel:+$phone");
              if (await canLaunchUrl(u)) launchUrl(u);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen())),
          ),
        ],
      ),
      body: widget.isOwner
          ? (tabIdx == 0 ? _buildProductsTab() : (tabIdx == 1 ? _buildStockTab() : _buildLedgerTab()))
          : _buildProductsTab(),
      bottomNavigationBar: widget.isOwner
          ? BottomNavigationBar(
              currentIndex: tabIdx,
              onTap: (i) => setState(() => tabIdx = i),
              selectedItemColor: const Color(0xFF1B5E20),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.store), label: 'பொருட்கள்'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'இருப்பு'),
                BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'கணக்கு'),
              ],
            )
          : Container(
              padding: const EdgeInsets.all(10),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.all(12)),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('வாட்ஸ்அப்பில் விசாரிக்க', style: TextStyle(color: Colors.white, fontSize: 15)),
                onPressed: () => _sendWA("வணக்கம் சிவராஜ் அக்ரோ, பெயர்: ${widget.userName} (${widget.userPhone}). உபகரணங்கள் விவரங்கள் தேவை."),
              ),
            ),
    );
  }

  // 1. தயாரிப்புகள்
  Widget _buildProductsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('products').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;

        return ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF1B5E20), borderRadius: BorderRadius.circular(10)),
              child: const Text('விவசாய பாசன அமைப்புகள்\nகொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம்.', style: TextStyle(color: Colors.white)),
            ),
            if (widget.isOwner)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton.icon(
                  onPressed: () => _productDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('புதிய பொருள் சேர்க்க'),
                ),
              ),
            if (docs.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('பொருட்கள் எதுவும் சேர்க்கப்படவில்லை.')))
            else
              ...docs.map((d) {
                final m = d.data() as Map<String, dynamic>;
                return Card(
                  child: ListTile(
                    leading: Image.network(
                      m['imageUrl'] ?? '',
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 36),
                    ),
                    title: Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${m['spec'] ?? ''}\nவிலை: ${m['price'] ?? ''}'),
                    trailing: widget.isOwner
                        ? IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _productDialog(d.id, m))
                        : IconButton(icon: const Icon(Icons.chat, color: Color(0xFF25D366)), onPressed: () => _sendWA("ஆர்டர்: ${m['name']} விலை: ${m['price']}")),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  // 2. இருப்பு (Stock)
  Widget _buildStockTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('products').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;

        if (docs.isEmpty) return const Center(child: Text('பொருட்கள் எதுவும் இல்லை'));

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: docs.length,
          itemBuilder: (context, idx) {
            final doc = docs[idx];
            final m = doc.data() as Map<String, dynamic>;
            final int st = (m['stock'] ?? 0) is int ? m['stock'] : int.tryParse(m['stock'].toString()) ?? 0;

            return Card(
              child: ListTile(
                title: Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('இருப்பு: $st', style: TextStyle(fontWeight: FontWeight.bold, color: st <= 5 ? Colors.red : const Color(0xFF1B5E20))),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                      onPressed: () => st > 0 ? db.collection('products').doc(doc.id).update({'stock': st - 1}) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFF1B5E20)),
                      onPressed: () => db.collection('products').doc(doc.id).update({'stock': st + 1}),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 3. கணக்கு (Ledger)
  Widget _buildLedgerTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('transactions').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;

        double inc = 0, exp = 0;
        for (var d in docs) {
          final m = d.data() as Map<String, dynamic>;
          final double a = (m['amount'] ?? 0.0).toDouble();
          if (m['isIncome'] == true) inc += a; else exp += a;
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xFF1B5E20),
            onPressed: () => _txDialog(),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                color: Colors.green[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('வரவு: ₹$inc', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    Text('செலவு: ₹$exp', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    Text('மீதம்: ₹${inc - exp}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, idx) {
                    final d = docs[idx];
                    final m = d.data() as Map<String, dynamic>;
                    final bool isInc = m['isIncome'] ?? true;
                    return ListTile(
                      title: Text(m['title'] ?? ''),
                      trailing: Text('${isInc ? "+₹" : "-₹"}${m['amount']}', style: TextStyle(color: isInc ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                      onLongPress: () => db.collection('transactions').doc(d.id).delete(),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _productDialog([String? docId, Map<String, dynamic>? data]) {
    final n = TextEditingController(text: data?['name'] ?? '');
    final s = TextEditingController(text: data?['spec'] ?? '');
    final p = TextEditingController(text: data?['price'] ?? '');
    final st = TextEditingController(text: data?['stock']?.toString() ?? '10');
    final img = TextEditingController(text: data?['imageUrl'] ?? 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60');

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(docId == null ? 'புதிய பொருள்' : 'பொருள் எடிட்'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: n, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
              TextField(controller: s, decoration: const InputDecoration(labelText: 'அளவு / விவரம்')),
              TextField(controller: p, decoration: const InputDecoration(labelText: 'விலை (₹)')),
              TextField(controller: st, keyboardType: TextInputType.number,
