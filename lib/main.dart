import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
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
      home: const AuthGateScreen(),
    );
  }
}

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});
  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final pinCtrl = TextEditingController();
  bool isOwnerTab = false;

  void _loginCustomer() {
    if (nameCtrl.text.trim().isEmpty || phoneCtrl.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('பெயர் மற்றும் 10 இலக்க போன் எண்ணை உள்ளிடவும்')),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => StoreHomeScreen(
          userName: nameCtrl.text.trim(),
          userPhone: phoneCtrl.text.trim(),
          isOwner: false,
        ),
      ),
    );
  }

  void _loginOwner() {
    if (pinCtrl.text.trim() == '222910') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const StoreHomeScreen(
            userName: 'உரிமையாளர் (Owner)',
            userPhone: '7010061548',
            isOwner: true,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('தவறான PIN! உங்கள் ரகசிய PIN உள்ளிடவும்')),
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
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.agriculture, size: 34, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 8),
                    const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                    const Text('விவசாய பாசன உபகரணங்கள் & கணக்கு', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !isOwnerTab ? const Color(0xFF1B5E20) : Colors.grey[200],
                              foregroundColor: !isOwnerTab ? Colors.white : Colors.black87,
                            ),
                            onPressed: () => setState(() => isOwnerTab = false),
                            child: const Text('வாடிக்கையாளர்'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isOwnerTab ? const Color(0xFF1B5E20) : Colors.grey[200],
                              foregroundColor: isOwnerTab ? Colors.white : Colors.black87,
                            ),
                            onPressed: () => setState(() => isOwnerTab = true),
                            child: const Text('கடை நிர்வாகி'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (!isOwnerTab) ...[
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'உங்கள் பெயர்', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'செல்போன் எண்', border: OutlineInputBorder(), counterText: '')),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                          onPressed: _loginCustomer,
                          child: const Text('உள்நுழைக', style: TextStyle(color: Colors.white, fontSize: 15)),
                        ),
                      ),
                    ] else ...[
                      TextField(controller: pinCtrl, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'நிர்வாக PIN எண்', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
                          onPressed: _loginOwner,
                          child: const Text('நிர்வாகியாக நுழைக', style: TextStyle(color: Colors.white, fontSize: 15)),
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

class StoreHomeScreen extends StatefulWidget {
  final String userName, userPhone;
  final bool isOwner;
  const StoreHomeScreen({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  final String storePhone = "917010061548";
  int _tabIndex = 0;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _openWhatsApp(String msg) async {
    final uri = Uri.parse("https://wa.me/$storePhone?text=${Uri.encodeComponent(msg)}");
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _callStore() async {
    final uri = Uri.parse("tel:+$storePhone");
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(widget.isOwner ? 'நிர்வாக கணக்கு' : 'வணக்கம், ${widget.userName}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: _callStore),
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGateScreen()))),
        ],
      ),
      body: widget.isOwner
          ? IndexedStack(
              index: _tabIndex,
              children: [
                _buildProductsTab(),
                _buildStockTab(),
                _buildCashbookTab(),
              ],
            )
          : _buildProductsTab(),
      bottomNavigationBar: widget.isOwner
          ? BottomNavigationBar(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              selectedItemColor: const Color(0xFF1B5E20),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.store), label: 'பொருட்கள்'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'இருப்பு'),
                BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'வரவு-செலவு'),
              ],
            )
          : Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, எனது பெயர் ${widget.userName}. பாசன உபகரணங்கள் விவரங்கள் தேவை."),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('வாட்ஸ்அப்பில் விசாரிக்க', style: TextStyle(color: Colors.white, fontSize: 15)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
    );
  }

  Widget _buildProductsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1B5E20), borderRadius: BorderRadius.circular(12)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('விவசாய பாசன அமைப்புகள்', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('சொட்டு நீர் & தெளிப்பான் பாசன உபகரணங்கள்\nகொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம்.', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('பாசன உபகரணப் பிரிவுகள்', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildCategoryBtn('சொட்டு நீர் பாசனம்', Icons.water_drop),
              _buildCategoryBtn('தெளிப்பான் பாசனம்', Icons.shower),
              _buildCategoryBtn('ரெயின் கன் & ஹோஸ்', Icons.grain),
              _buildCategoryBtn('வால்வுகள் & ஃபில்டர்', Icons.filter_alt),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBtn(String title, IconData icon) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryDetailScreen(
              categoryName: title,
              isAdmin: widget.isOwner,
              onOrder: (name, price) {
                _openWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}). ஆர்டர்: $name விலை: $price");
              },
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(backgroundColor: Colors.green[50], radius: 24, child: Icon(icon, color: const Color(0xFF1B5E20), size: 26)),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildStockTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text('பொருட்கள் எதுவும் சேர்க்கப்படவில்லை.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: docs.length,
          itemBuilder: (context, idx) {
            final doc = docs[idx];
            final data = doc.data() as Map<String, dynamic>;
            final int stock = (data['stock'] ?? 0) is int ? data['stock'] : int.tryParse(data['stock'].toString()) ?? 0;

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        data['imageUrl'] ?? '',
                        width: 45,
                        height: 45,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 36),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text('விலை: ${data['price'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          Text('இருப்பு: $stock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: stock <= 5 ? Colors.red : const Color(0xFF1B5E20))),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 22),
                      onPressed: () {
                        if (stock > 0) {
                          _firestore.collection('products').doc(doc.id).update({'stock': stock - 1});
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFF1B5E20), size: 22),
                      onPressed: () {
                        _firestore.collection('products').doc(doc.id).update({'stock': stock + 1});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 18),
                      onPressed: () {
                        final ctrl = TextEditingController(text: stock.toString());
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text('${data['name']} - இருப்பு மாற்றம்'),
                            content: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'புதிய இருப்பு')),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
                              ElevatedButton(
                                onPressed: () {
                                  final val = int.tryParse(ctrl.text);
                                  if (val != null) {
                                    _firestore.collection('products').doc(doc.id).update({'stock': val});
                                    Navigator.pop(ctx);
                                  }
                                },
                                child: const Text('சேமி'),
                              ),
                            ],
                          ),
                        );
                      },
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

  Widget _buildCashbookTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('transactions').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        double inc = 0, exp = 0;
        for (var d in docs) {
          final data = d.data() as Map<String, dynamic>;
          final double amt = (data['amount'] ?? 0.0).toDouble();
          if (data['isIncome'] == true) {
            inc += amt;
          } else {
            exp += amt;
          }
        }
        double bal = inc - exp;

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openTxDialog(),
            backgroundColor: const Color(0xFF1B5E20),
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
                    Column(children: [const Text('வரவு', style: TextStyle(fontSize: 11)), Text('₹${inc.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green))]),
                    Column(children: [const Text('செலவு', style: TextStyle(fontSize: 11)), Text('₹${exp.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red))]),
                    Column(children: [const Text('இருப்பு', style: TextStyle(fontSize: 11)), Text('₹${bal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue))]),
                  ],
                ),
              ),
              Expanded(
                child: docs.isEmpty
                    ? const Center(child: Text('பதிவுகள் எதுவும் இல்லை'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: docs.length,
                        itemBuilder: (context, idx) {
                          final doc = docs[idx];
                          final tx = doc.data() as Map<String, dynamic>;
                          final bool isIncome = tx['isIncome'] ?? true;
                          final double amt = (tx['amount'] ?? 0.0).toDouble();

                          return Card(
                            child: ListTile(
                              title: Text(tx['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text('₹${amt.toStringAsFixed(0)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(isIncome ? '+ வரவு' : '- செலவு', style: TextStyle(fontWeight: FontWeight.bold, color: isIncome ? Colors.green : Colors.red)),
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue, size: 18),
                                    onPressed: () => _openTxDialog(doc.id, tx),
                                  ),
                                ],
                              ),
                            ),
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

  void _openTxDialog([String? docId, Map<String, dynamic>? data]) {
    final tCtrl = TextEditingController(text: data?['title'] ?? '');
    final aCtrl = TextEditingController(text: data != null ? data['amount'].toString() : '');
    bool isInc = data?['isIncome'] ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(docId == null ? 'புதிய வரவு/செலவு' : 'எடிட் பதிவு'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ChoiceChip(label: const Text('வரவு'), selected: isInc, onSelected: (v) => setDState(() => isInc = true)),
                  const SizedBox(width: 8),
                  ChoiceChip(label: const Text('செலவு'), selected: !isInc, onSelected: (v) => setDState(() => isInc = false)),
                ],
              ),
              TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'விவரம்')),
              TextField(controller: aCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'தொகை (₹)')),
            ],
          ),
          actions: [
            if (docId != null)
              TextButton(
                onPressed: () {
                  _firestore.collection('transactions').doc(docId).delete();
                  Navigator.pop(ctx);
                },
                child: const Text('நீக்கு', style: TextStyle(color: Colors.red)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(aCtrl.text);
                if (tCtrl.text.isNotEmpty && amt != null) {
                  if (docId == null) {
                    _firestore.collection('transactions').add({'title': tCtrl.text, 'amount': amt, 'isIncome': isInc});
                  } else {
                    _firestore.collection('transactions').doc(docId).update({'title': tCtrl.text, 'amount': amt, 'isIncome': isInc});
                  }
                  Navigator.pop(ctx);
                }
              },
              child: const Text('சேமி'),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final bool isAdmin;
  final Function(String, String) onOrder;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.isAdmin,
    required this.onOrder,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _openProductDialog([String? docId, Map<String, dynamic>? data]) {
    final nCtrl = TextEditingController(text: data?['name'] ?? '');
    final sCtrl = TextEditingController(text: data?['spec'] ?? '');
    final pCtrl = TextEditingController(text: data?['price'] ?? '');
    final stCtrl = TextEditingController(text: data?['stock'] != null ? data!['stock'].toString() : '10');
    
