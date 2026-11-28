import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase init: $e");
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
      home: const AuthGateScreen(),
    );
  }
}

// ----------------- LOGIN / AUTH GATE -----------------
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
        const SnackBar(content: Text('தவறான PIN! உங்கள் ரகசிய PIN எண்ணை உள்ளிடவும்')),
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
                      child: Icon(Icons.agriculture, size: 36, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 10),
                    const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                    const Text('விவசாய பாசன உபகரணங்கள் & கணக்கு மேலாண்மை', style: TextStyle(fontSize: 11, color: Colors.grey)),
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
                    const SizedBox(height: 16),
                    if (!isOwnerTab) ...[
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'உங்கள் பெயர்', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'செல்போன் எண்', border: OutlineInputBorder(), counterText: '')),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                          onPressed: _loginCustomer,
                          child: const Text('உள்நுழைக', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ] else ...[
                      TextField(controller: pinCtrl, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'நிர்வாக PIN எண்', border: OutlineInputBorder())),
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

// ----------------- STORE HOME SCREEN -----------------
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

  @override
  void initState() {
    super.initState();
    _seedDefaultProductsIfEmpty();
  }

  // முதல் முறை ஆப் தொடங்கும் போது டேட்டாபேஸில் ஆரம்பப் பொருட்களைச் சேர்த்தல்
  void _seedDefaultProductsIfEmpty() async {
    try {
      final snap = await _firestore.collection('products').limit(1).get();
      if (snap.docs.isEmpty) {
        final List> defaultList = [
          {'name': 'இன்லைன் டிரிப் பைப் 16mm', 'category': 'சொட்டு நீர் பாசனம்', 'spec': 'Class 2 / 40cm Spacing - 400m Roll', 'price': '₹3,200', 'stock': 45, 'imageUrl': 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60'},
          {'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm', 'category': 'சொட்டு நீர் பாசனம்', 'spec': 'Heavy UV Stabilized Material', 'price': '₹2,400', 'stock': 60, 'imageUrl': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=400&q=60'},
          {'name': 'டர்போ டிரிப்பர்கள்', 'category': 'சொட்டு நீர் பாசனம்', 'spec': '4 LPH / 8 LPH Clog Free Emitters', 'price': '₹3.50 / Pc', 'stock': 1500, 'imageUrl': 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=400&q=60'},
          {'name': 'மினி ஸ்பிரிங்க்ளர் செட்', 'category': 'தெளிப்பான் பாசனம்', 'spec': 'Set with Stand, Nozzle & Tube', 'price': '₹140 / Set', 'stock': 120, 'imageUrl': 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&q=60'},
          {'name': 'மைக்ரோ ஸ்பிரிங்க்ளர்', 'category': 'தெளிப்பான் பாசனம்', 'spec': '360 Degree Spray for Crops', 'price': '₹45 / Pc', 'stock': 8, 'imageUrl': 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=400&q=60'},
          {'name': 'ரெயின் கன் 1.5 Inch', 'category': 'ரெயின் கன் & ஹோஸ்', 'spec': 'Heavy Brass Gear with 30m Tripod', 'price': '₹4,500', 'stock': 12, 'imageUrl': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&q=60'},
          {'name': 'ரெயின் ஹோஸ் 40mm', 'category': 'ரெயின் கன் & ஹோஸ்', 'spec': 'Laser Punched Multi-Hole - 100m Roll', 'price': '₹1,850', 'stock': 35, 'imageUrl': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&q=60'},
          {'name': 'ஸ்கிரீன் ஃபில்டர் 2 Inch', 'category': 'வால்வுகள் & ஃபில்டர்', 'spec': '120 Mesh Heavy Duty Sand Filter', 'price': '₹1,950', 'stock': 18, 'imageUrl': 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&q=60'},
          {'name': 'டிஸ்க் ஃபில்டர் 2.5 Inch', 'category': 'வால்வுகள் & ஃபில்டர்', 'spec': 'High Volume Algae Cleaning Filter', 'price': '₹2,800', 'stock': 4, 'imageUrl': 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?w=400&q=60'},
          {'name': 'வென்சுரி இன்ஜெக்டர்', 'category': 'வால்வுகள் & ஃபில்டர்', 'spec': '2 Inch Suction Manifold Assembly', 'price': '₹1,200', 'stock': 15, 'imageUrl': 'https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=400&q=60'},
        ];
        for (var p in defaultList) {
          await _firestore.collection('products').add(p);
        }
      }
    } catch (_) {}
  }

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
            const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text(widget.isOwner ? 'நிர்வாக கணக்கு (Cloud Active)' : 'வணக்கம், ${widget.userName}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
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
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'இருப்பு (Stock)'),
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
                Text('விவசாய பாசன அமைப்புகள்', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('சொட்டு நீர் & தெளிப்பான் பாசன உபகரணங்கள்\nகொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம்.', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('பாசன உபகரணப் பிரிவுகள்', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
              onWhatsAppOrder: (pName, pPrice) {
                final orderText = "வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: " + widget.userName + " (" + widget.userPhone + "). ஆர்டர்: " + pName + " விலை: " + pPrice;
                _openWhatsApp(orderText);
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
