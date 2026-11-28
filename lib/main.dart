import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const SivarajAgroApp());
}

class ProductItem {
  String name;
  String spec;
  String price;
  String imageUrl;

  ProductItem({
    required this.name,
    required this.spec,
    required this.price,
    required this.imageUrl,
  });
}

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

// ----------------- LOGIN / AUTH GATE -----------------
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
        builder: (_) => StoreHomeScreen(
          userName: nameController.text.trim(),
          userPhone: phoneController.text.trim(),
          isOwner: false,
        ),
      ),
    );
  }

  void _loginAsOwner() {
    if (pinController.text.trim() == '1234') {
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
        const SnackBar(content: Text('தவறான PIN! ரகசிய எண்: 1234')),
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
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.agriculture, size: 54, color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)),
                      textAlign: TextAlign.center,
                    ),
                    const Text(
                      'கொத்தாரி பாசன உபகரணங்கள் & மானிய சேவை',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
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
                            child: const Text('விவசாயி / வாடிக்கையாளர்'),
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B5E20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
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
                          labelText: 'நிர்வாக PIN எண் (222910)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[900],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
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

// ----------------- HOME STORE SCREEN -----------------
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
  final String secondaryPhone = "917418561548";

  late Map<String, List<ProductItem>> categories;

  @override
  void initState() {
    super.initState();
    categories = {
      'சொட்டு நீர் பாசனம்': [
        ProductItem(
          name: 'Kothari Inline Drip Pipe 16mm',
          spec: 'Class 2 / 40cm Spacing - 400m Roll',
          price: '₹3,200',
          imageUrl: 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Online Lateral Pipe 16mm',
          spec: 'Heavy UV Stabilized Virgin Material',
          price: '₹2,400',
          imageUrl: 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Turbo Drippers',
          spec: '4 LPH / 8 LPH Clog Free Emitters',
          price: '₹3.50 / Pc',
          imageUrl: 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=500&auto=format&fit=crop&q=60',
        ),
      ],
      'தெளிப்பான் பாசனம்': [
        ProductItem(
          name: 'Kothari Mini Sprinkler Set',
          spec: 'Set with 1.2m Stand, Nozzle & Tube',
          price: '₹140 / Set',
          imageUrl: 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Micro Overhead Sprinkler',
          spec: '360° Uniform Spray for Veg Crops',
          price: '₹45 / Pc',
          imageUrl: 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=500&auto=format&fit=crop&q=60',
        ),
      ],
      'ரெயின் கன் & ஹோஸ்': [
        ProductItem(
          name: 'Kothari Rain Gun 1.5 Inch',
          spec: 'Heavy Brass Gear with 30m Radius Tripod',
          price: '₹4,500',
          imageUrl: 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Rain Hose 40mm',
          spec: 'Laser Punched Multi-Hole - 100m Roll',
          price: '₹1,850',
          imageUrl: 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=500&auto=format&fit=crop&q=60',
        ),
      ],
      'வால்வுகள் & ஃபில்டர்': [
        ProductItem(
          name: 'Kothari Screen Filter 2 Inch',
          spec: '120 Mesh Heavy Duty Sand Filter',
          price: '₹1,950',
          imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Kothari Disc Filter 2.5 Inch',
          spec: 'High Volume Algae Cleaning Filter',
          price: '₹2,800',
          imageUrl: 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?w=500&auto=format&fit=crop&q=60',
        ),
        ProductItem(
          name: 'Venturi Fertilizer Injector',
          spec: '2 Inch Suction Manifold Assembly',
          price: '₹1,200',
          imageUrl: 'https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=500&auto=format&fit=crop&q=60',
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

  void _makePhoneCall(String phone) async {
    final Uri url = Uri.parse("tel:+$phone");
    if (!await launchUrl(url)) {
      debugPrint("Call error");
    }
  }

  void _logout() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGateScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text('வணக்கம், ${widget.userName}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: () => _makePhoneCall(primaryPhone)),
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), tooltip: 'வெளியேறு', onPressed: _logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isOwner)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(8)),
                child: const Row(
                  children: [
                    Icon(Icons.admin_panel_settings, color: Colors.brown),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'கடை நிர்வாக மோடில் உள்ளீர்கள். ஏதேனும் பிரிவைத் திறந்து விலை, படம் மற்றும் பொருட்களை மாற்றலாம்.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Kothari Irrigation Systems', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.amber[700], borderRadius: BorderRadius.circular(6)),
                        child: const Text('Authorized Dealer', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('கொங்கணாபுரம் & காளிப்பட்டி பிரிவு, வைகுந்தம், சேலம்.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const Divider(color: Colors.white24, height: 16),
                  Row(
                    children: [
                      const Icon(Icons.call, size: 14, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text('70100 61548 / 74185 61548', style: TextStyle(color: Colors.green[100], fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const Text('பாசன உபகரணப் பிரிவுகள் (படங்களுடன் பார்க்க)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
            const SizedBox(height: 18),

            // Subsidy Banner
            Card(
              color: const Color(0xFFFFF9C4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFFFD54F))),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFFFB300), child: Icon(Icons.verified, color: Colors.white)),
                title: const Text('அரசு சொட்டு நீர் பாசன மானியம்', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('சிறு/குறு விவசாயிகளுக்கு 100% & இதர விவசாயிகளுக்கு 75% மானிய உதவி வழிகாட்டல்.', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, எனது பெயர் ${widget.userName}. அரசு மானிய சொட்டு நீர்ப்பாசன உதவி மற்றும் வழிமுறைகள் தேவை."),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: ElevatedButton.icon(
          onPressed: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, எனது பெயர் ${widget.userName}. பாசன உபகரணங்கள் விலை விவரங்கள் தேவை."),
          icon: const Icon(Icons.chat, color: Colors.white),
          label: const Text('வாட்ஸ்அப்பில் நேரடி ஆலோசனை', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, String sub, IconData icon, String bgImage) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryDetailScreen(
              categoryName: title,
              items: categories[title] ?? [],
              isAdmin: widget.isOwner,
              userName: widget.userName,
              onUpdate: () => setState(() {}),
              onWhatsAppOrder: (pName, pPrice) {
                _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர் பெயர்: ${widget.userName} (${widget.userPhone}).\nஆர்டர் பொருள்: $pName\nவிலை: $pPrice.");
              },
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(bgImage, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.green[100])),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.1), Colors.black.withOpacity(0.85)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: Colors.greenAccent, size: 24),
                  const SizedBox(height: 4),
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------- PRODUCT LIST & EDIT SCREEN -----------------
class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final List<ProductItem> items;
  final bool isAdmin;
  final String userName;
  final VoidCallback onUpdate;
  final Function(String, String) onWhatsAppOrder;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.items,
    required this.isAdmin,
    required this.userName,
    required this.onUpdate,
    required this.onWhatsAppOrder,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  void _editProductDialog([ProductItem? item, int? index]) {
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final specCtrl = TextEditingController(text: item?.spec ?? '');
    final priceCtrl = TextEditingController(text: item?.price ?? '');
    final imageCtrl = TextEditingController(
      text: item?.imageUrl ?? 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=500&auto=format&fit=crop&q=60',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'புதிய பொருள் சேர்க்க' : 'பொருளை எடிட் செய்ய'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
              TextField(controller: specCtrl, decoration: const InputDecoration(labelText: 'அளவு / விவரம்')),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'விலை (எ.கா: ₹1,500)')),
              TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'படத்தின் இணைய லிங்க் (Image URL)')),
            ],
          ),
        ),
        actions: [
          if (item != null)
            TextButton(
              onPressed: () {
                setState(() => widget.items.removeAt(index!));
                widget.onUpdate();
                Navigator.pop(ctx);
              },
              child: const Text('நீக்கு (Delete)', style: TextStyle(color: Colors.red)),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                setState(() {
                  if (item == null) {
                    widget.items.add(ProductItem(
                      name: nameCtrl.text,
                      spec: specCtrl.text,
                      price: priceCtrl.text,
                      imageUrl: imageCtrl.text,
                    ));
                  } else {
                    item.name = nameCtrl.text;
                    item.spec = specCtrl.text;
                    item.price = priceCtrl.text;
                    item.imageUrl = imageCtrl.text;
                  }
                });
                widget.onUpdate();
                Navigator.pop(ctx);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName, style: const TextStyle(color: Colors.white, fontSize: 17)),
        backgroundColor: const Color(0xFF1B5E20),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _editProductDialog(),
              backgroundColor: const Color(0xFF1B5E20),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('புதிய பொருள் சேர்', style: TextStyle(color: Colors.white)),
            )
          : null,
      body: widget.items.isEmpty
          ? const Center(child: Text('பொருட்கள் எதுவும் சேர்க்கப்படவில்லை.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: widget.items.length,
              itemBuilder: (context, idx) {
                final prod = widget.items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            prod.imageUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 80,
                              height: 80,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(prod.spec, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                              const SizedBox(height: 6),
                              Text(prod.price, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20), fontSize: 15)),
                            ],
                          ),
                        ),
                        if (widget.isAdmin)
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editProductDialog(prod, idx),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_checkout, color: Color(0xFF25D366), size: 28),
                            onPressed: () => widget.onWhatsAppOrder(prod.name, prod.price),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
