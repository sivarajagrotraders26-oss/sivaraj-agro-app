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

// ----------------- AUTH GATE -----------------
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
                
