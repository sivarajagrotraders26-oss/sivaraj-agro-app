import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase Error: $e");
  }
  runApp(const SivarajAgroApp());
}

class SivarajAgroApp extends StatelessWidget {
  const SivarajAgroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ----------------- OTP & PIN AUTHENTICATION -----------------
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final pinCtrl = TextEditingController();

  bool isOwner = false;
  bool isOtpSent = false;
  String generatedOtp = '';

  void _sendOtp() {
    final phone = phoneCtrl.text.trim();
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('உங்கள் பெயரை உள்ளிடவும்')));
      return;
    }
    if (phone.length != 10 || int.tryParse(phone) == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('சரியான 10 இலக்க செல்போன் எண்ணை உள்ளிடவும்')));
      return;
    }

    // 4 இலக்க OTP உருவாக்கம்
    final random = Random();
    generatedOtp = (1000 + random.nextInt(9000)).toString();

    setState(() {
      isOtpSent = true;
    });

    // திரையில் பாதுகாப்பு நோட்டிபிகேஷனாக OTP காட்டுதல்
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.mark_email_read, color: Color(0xFF1B5E20)),
            SizedBox(width: 8),
            Text('பாதுகாப்பு OTP'),
          ],
        ),
        content: Text(
          'வணக்கம் $name,\nஉங்கள் மொபைல் எண்ணிற்கான OTP குறியீடு: $generatedOtp\n\nஇந்த எண்ணை உள்ளிட்டு உள்நுழையவும்.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('சரி', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _verifyOtp() {
    if (otpCtrl.text.trim() == generatedOtp && generatedOtp.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainStorePage(
            userName: nameCtrl.text.trim(),
            userPhone: phoneCtrl.text.trim(),
            isOwner: false,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('தவறான OTP எண்! தயவுசெய்து மீண்டும் சரிபார்க்கவும்')),
      );
    }
  }

  void _loginOwner() {
    if (pinCtrl.text.trim() == '222910') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const MainStorePage(
            userName: 'உரிமையாளர்',
            userPhone: '7010061548',
            isOwner: true,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('தவறான PIN எண்! சரியான ரகசிய எண்ணை உள்ளிடவும்')),
      );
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
                      radius: 30,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.agriculture, size: 38, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 8),
                    const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                    const Text('விவசாய பாசன உபகரணங்கள்', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                              isOtpSent = false;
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
                      if (!isOtpSent) ...[
                        TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'உங்கள் பெயர்', prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
                        const SizedBox(height: 12),
                        TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: '10 இலக்க செல்போன் எண்', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder(), counterText: '')),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                            onPressed: _sendOtp,
                            child: const Text('OTP பெறுக', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ),
                        ),
                      ] else ...[
                        Text('எண்: ${phoneCtrl.text}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: otpCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(labelText: '4 இலக்க OTP உள்ளிடவும்', border: OutlineInputBorder(), counterText: ''),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                            onPressed: _verifyOtp,
                            child: const Text('சரிபார்த்து நுழைக', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => isOtpSent = false),
                          child: const Text('எண்ணை மாற்ற வேண்டுமா?'),
                        ),
                      ],
                    ] else ...[
                      TextField(
                        controller: pinCtrl,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'ரகசிய PIN எண்', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
                          onPressed: _loginOwner,
                          child: const Text('நிர்வாகியாக நுழைக', style: TextStyle(color: Colors.white, fontSize: 16)),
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

// ----------------- முதன்மை ஸ்டோர் பக்கம் -----------------
class MainStorePage extends StatefulWidget {
  final String userName, userPhone;
  final bool isOwner;
  const MainStorePage({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<MainStorePage> createState() => _MainStorePageState();
}

class _MainStorePageState extends State<MainStorePage> {
  int tabIdx = 0;
  final db = FirebaseFirestore.instance;
  final storePhone = "917010061548";

  void _sendWhatsApp(String text) async {
    final u = Uri.parse("https://wa.me/$storePhone?text=${Uri.encodeComponent(text)}");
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
              final u = Uri.parse("tel:+$storePhone");
              if (await canLaunchUrl(u)) launchUrl(u);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGate())),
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
              color: Colors.white,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.all(12)),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('வாட்ஸ்அப்பில் விசாரிக்க', style: TextStyle(color: Colors.white, fontSize: 15)),
                onPressed: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, எனது பெயர் ${widget.userName} (${widget.userPhone}). பாசன உபகரணங்கள் விவரங்கள் தேவை."),
              ),
            ),
    );
  }

  // தயாரிப்புப் பட்டியல்
  Widget _buildProductsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('products').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.hasData ? snap.data!.docs : [];

        return ListView(
          padding: const EdgeInsets.all(10),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF1B5E20), borderRadius: BorderRadius.circular(10)),
              child: const Text('விவசாய பாசன அமைப்புகள்\nகொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம்.', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
            if (widget.isOwner)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton.icon(
                  onPressed: () => _editProductDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('புதிய பொருள் சேர்க்க'),
                ),
              ),
            const SizedBox(height: 10),
            if (docs.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('பொருட்கள் எதுவும் இல்லை.\nகடை நிர்வாகி புதிய பொருட்களைச் சேர்க்கலாம்.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ...docs.map((d) {
                final m = d.data() as Map<String, dynamic>;
                return Card(
                  child: ListTile(
                    leading: Image.network(
                      m['imageUrl'] ?? '',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 36),
                    ),
                    title: Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${m['spec'] ?? ''}\nவிலை: ${m['price'] ?? ''}'),
                    trailing: widget.isOwner
                        ? IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editProductDialog(d.id, m))
                        : IconButton(
                            icon: const Icon(Icons.chat, color: Color(0xFF25D366)),
                            onPressed: () => _sendWhatsApp("வணக்கம், வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}). பொருள்: ${m['name']} விலை: ${m['price']}"),
                          ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  // இருப்பு (Stock) திரை
  Widget _buildStockTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('products').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.hasData ? snap.data!.docs : [];

        if (docs.isEmpty) {
          return const Center(child: Text('பொருட்கள் எதுவும் சேர்க்கப்படவில்லை.'));
        }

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

  // கணக்கு (Ledger) திரை
  Widget _buildLedgerTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('transactions').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.hasData ? snap.data!.docs : [];

        double inc = 0, exp = 0;
        for (var d in docs) {
          final m = d.data() as Map<String, dynamic>;
          final double a = (m['amount'] ?? 0.0).toDouble();
          if (m['isIncome'] == true) inc += a; else exp += a;
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: const Color(0xFF1B5E20),
            onPressed: () => _editTxDialog(),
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

  void _editProductDialog([String? docId, Map<String, dynamic>? data]) {
    final n = TextEditingController(text: data?['name'] ?? '');
    final s = TextEditingController(text: data?['spec'] ?? '');
    final p = TextEditingController(text: data?['price'] ?? '');
    final st = TextEditingController(text: data?['stock']?.toString() ?? '10');
    final img = TextEditingController(text: data?['imageUrl'] ?? 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(docId == null ? 'புதிய பொருள்' : 'பொருள் எடிட்'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: n, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
              TextField(controller: s, decoration: const InputDecoration(labelText: 'அளவு / விவரம்')),
              TextField(controller: p, decoration: const InputDecoration(labelText: 'விலை (₹)')),
              TextField(controller: st, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'இருப்பு (Stock)')),
              TextField(controller: img, decoration: const InputDecoration(labelText: 'படத்தின் URL')),
            ],
          ),
        ),
        actions: [
          if (docId != null)
            TextButton(
              onPressed: () {
                db.collection('products').doc(docId).delete();
                Navigator.pop(ctx);
              },
              child: const Text('நீக்கு', style: TextStyle(color: Colors.red)),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (n.text.isNotEmpty) {
                final payload = {'name': n.text, 'spec': s.text, 'price': p.text, 'stock': int.tryParse(st.text) ?? 0, 'imageUrl': img.text};
                if (docId == null) {
                  db.collection('products').add(payload);
                } else {
                  db.collection('products').doc(docId).update(payload);
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }

  void _editTxDialog() {
    final t = TextEditingController();
    final a = TextEditingController();
    bool isInc = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setD) => AlertDialog(
          title: const Text('புதிய வரவு/செலவு'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ChoiceChip(label: const Text('வரவு'), selected: isInc, onSelected: (_) => setD(() => isInc = true)),
                  const SizedBox(width: 8),
                  ChoiceChip(label: const Text('செலவு'), selected: !isInc, onSelected: (_) => setD(() => isInc = false)),
                ],
              ),
              TextField(controller: t, decoration: const InputDecoration(labelText: 'விவரம்')),
              TextField(controller: a, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'தொகை')),
            ],
          ),
