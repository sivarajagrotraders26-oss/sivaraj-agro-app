import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const SivarajAgroApp());
}

// ----------------- MODELS -----------------
class ProductItem {
  String name;
  String spec;
  String price;
  int stock;
  String imageUrl;

  ProductItem({
    required this.name,
    required this.spec,
    required this.price,
    required this.stock,
    required this.imageUrl,
  });
}

class TransactionRecord {
  String title;
  double amount;
  bool isIncome;
  DateTime date;

  TransactionRecord({
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.date,
  });
}

// ----------------- MAIN APP -----------------
class SivarajAgroApp extends StatelessWidget {
  const SivarajAgroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          primary: const Color(0xFF1B5E20),
        ),
        useMaterial3: true,
      ),
      home: const AuthGateScreen(),
    );
  }
}

// ----------------- LOGIN SCREEN -----------------
class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final pinController = TextEditingController();
  bool isOwnerTab = false;

  void _loginAsCustomer() {
    if (nameController.text.trim().isEmpty || phoneController.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('சரியான பெயர் மற்றும் 10 இலக்க செல்போன் எண்ணை உள்ளிடவும்')),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => StoreHomeScreen(
          userName: nameController.text.trim(),
          userPhone: phoneController.text.trim(),
          isOwner: false,
        ),
      ),
    );
  }

  void _loginAsOwner() {
    if (pinController.text.trim() == '222910') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const StoreHomeScreen(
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
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                      child: const Icon(Icons.agriculture, size: 54, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                      textAlign: TextAlign.center,
                    ),
                    const Text(
                      'Kothari Irrigation Systems - விற்பனை & இருப்பு மேலாண்மை',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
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
                    const SizedBox(height: 20),
                    if (!isOwnerTab) ...[
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person),
                          labelText: 'உங்கள் பெயர்',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.phone),
                          labelText: 'செல்போன் எண்',
                          border: OutlineInputBorder(),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                          onPressed: _loginAsCustomer,
                          child: const Text('உள்நுழைக (Enter Store)', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.lock),
                          labelText: 'நிர்வாக PIN எண்',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[900]),
                          onPressed: _loginAsOwner,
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
  final String userName;
  final String userPhone;
  final bool isOwner;

  const StoreHomeScreen({
    super.key,
    required this.userName,
    required this.userPhone,
    required this.isOwner,
  });

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  final String primaryPhone = "917010061548";
  int _currentTabIndex = 0;

  late Map<String, List<ProductItem>> categories;
  List<TransactionRecord> transactions = [
    TransactionRecord(
      title: 'Inline Drip 400m Roll (3 Roll Sale)',
      amount: 9600,
      isIncome: true,
      date: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    TransactionRecord(
      title: 'மினி ஸ்பிரிங்க்ளர் செட் (20 Pcs Sale)',
      amount: 2800,
      isIncome: true,
      date: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    TransactionRecord(
      title: 'கடை சரக்கு லாரி வாடகை (Salem to Store)',
      amount: 850,
      isIncome: false,
      date: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    categories = {
      'சொட்டு நீர் பாசனம்': [
        ProductItem(
          name: 'Kothari Inline Drip Pipe 16mm',
          spec: 'Class 2 / 40cm Spacing - 400m Roll',
          price: '₹3,200',
          stock: 45,
          imageUrl: 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Online Lateral Pipe 16mm',
          spec: 'Heavy UV Stabilized Virgin Material',
          price: '₹2,400',
          stock: 60,
          imageUrl: 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Turbo Drippers',
          spec: '4 LPH / 8 LPH Clog Free Emitters',
          price: '₹3.50 / Pc',
          stock: 1500,
          imageUrl: 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=400&auto=format&fit=crop&q=60',
        ),
      ],
      'தெளிப்பான் பாசனம்': [
        ProductItem(
          name: 'Kothari Mini Sprinkler Set',
          spec: 'Set with 1.2m Stand, Nozzle & Tube',
          price: '₹140 / Set',
          stock: 120,
          imageUrl: 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Micro Overhead Sprinkler',
          spec: '360° Uniform Spray for Veg Crops',
          price: '₹45 / Pc',
          stock: 8,
          imageUrl: 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=400&auto=format&fit=crop&q=60',
        ),
      ],
      'ரெயின் கன் & ஹோஸ்': [
        ProductItem(
          name: 'Kothari Rain Gun 1.5 Inch',
          spec: 'Heavy Brass Gear with 30m Tripod',
          price: '₹4,500',
          stock: 12,
          imageUrl: 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Rain Hose 40mm',
          spec: 'Laser Punched Multi-Hole - 100m Roll',
          price: '₹1,850',
          stock: 35,
          imageUrl: 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&auto=format&fit=crop&q=60',
        ),
      ],
      'வால்வுகள் & ஃபில்டர்': [
        ProductItem(
          name: 'Kothari Screen Filter 2 Inch',
          spec: '120 Mesh Heavy Duty Sand Filter',
          price: '₹1,950',
          stock: 18,
          imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Disc Filter 2.5 Inch',
          spec: 'High Volume Algae Cleaning Filter',
          price: '₹2,800',
          stock: 4,
          imageUrl: 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?w=400&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Venturi Fertilizer Injector',
          spec: '2 Inch Suction Manifold Assembly',
          price: '₹1,200',
          stock: 15,
          imageUrl: 'https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=400&auto=format&fit=crop&q=60',
        ),
      ],
    };
  }

  void _sendWhatsApp(String message) async {
    final Uri url = Uri.parse("https://wa.me/$primaryPhone?text=${Uri.encodeComponent(message)}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint("WhatsApp error");
    }
  }

  void _makePhoneCall() async {
    final Uri url = Uri.parse("tel:+$primaryPhone");
    if (!await launchUrl(url)) {
      debugPrint("Call error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text(
              widget.isOwner ? 'நிர்வாக கணக்கு (Owner Mode)' : 'வணக்கம், ${widget.userName}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: _makePhoneCall),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AuthGateScreen())),
          ),
        ],
      ),
      body: widget.isOwner
          ? IndexedStack(
              index: _currentTabIndex,
              children: [
                _buildCatalogView(),
                _buildStockManagementView(),
                _buildAccountsView(),
              ],
            )
          : _buildCatalogView(),
      bottomNavigationBar: widget.isOwner
          ? BottomNavigationBar(
              currentIndex: _currentTabIndex,
              onTap: (index) => setState(() => _currentTabIndex = index),
              selectedItemColor: const Color(0xFF1B5E20),
              unselectedItemColor: Colors.grey,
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
                onPressed: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, எனது பெயர் ${widget.userName}. பாசனப் பொருட்கள் விலை விவரங்கள் தேவை."),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('வாட்ஸ்அப்பில் விசாரிக்க', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
    );
  }

  // --- CATALOG VIEW ---
  Widget _buildCatalogView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kothari Irrigation Systems', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('அங்கீகரிக்கப்பட்ட விற்பனையாளர்\nகொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம்.', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('பாசன உபகரணப் பிரிவுகள்', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              _buildCategoryCard('சொட்டு நீர் பாசனம்', 'Drip Pipes & Drippers', Icons.water_drop, 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&auto=format&fit=crop&q=60'),
              _buildCategoryCard('தெளிப்பான் பாசனம்', 'Mini & Micro Sprinklers', Icons.shower, 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&auto=format&fit=crop&q=60'),
              _buildCategoryCard('ரெயின் கன் & ஹோஸ்', 'Rain Gun / Laser Hose', Icons.grain, 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&auto=format&fit=crop&q=60'),
              _buildCategoryCard('வால்வுகள் & ஃபில்டர்', 'Screen/Disc Filters', Icons.filter_alt, 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&auto=format&fit=crop&q=60'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, String sub, IconData icon, String bgImage) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryDetailScreen(
              categoryName: title,
              items: categories[title] ?? [],
              isAdmin: widget.isOwner,
              userName: widget.userName,
              onUpdate: () => setState(() {}),
              onWhatsAppOrder: (pName, pPrice) {
                _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}).\nஆர்டர் பொருள்: $pName\nவிலை: $pPrice.");
              },
            ),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 3,
