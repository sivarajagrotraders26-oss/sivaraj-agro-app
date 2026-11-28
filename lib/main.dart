import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const SivarajAgroApp());
}

class ProductItem {
  String name;
  String spec;
  String price;

  ProductItem({required this.name, required this.spec, required this.price});
}

class SivarajAgroApp extends StatelessWidget {
  const SivarajAgroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sivaraj Agro Traders',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const StoreHomeScreen(),
    );
  }
}

class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  final String ownerPhone = "917010061548";
  bool isAdminMode = false;

  // இயல்புநிலை பாசனப் பொருட்கள் பட்டியல்
  Map<String, List<ProductItem>> categories = {
    'சொட்டு நீர் பாசனம்': [
      ProductItem(name: 'Kothari Inline Drip Pipe 16mm', spec: 'Class 2 / 40cm Spacing (400m Roll)', price: '₹3,200'),
      ProductItem(name: 'Online Lateral Pipe 16mm', spec: 'Heavy Duty UV Stabilized', price: '₹2,400'),
      ProductItem(name: 'Drippers / Emitters', spec: '4 LPH / 8 LPH Turbo Key', price: '₹3.50 / Pc'),
    ],
    'தெளிப்பான் பாசனம்': [
      ProductItem(name: 'Kothari Mini Sprinkler', spec: 'Complete Set with 1.2m Stand & Tube', price: '₹140 / Set'),
      ProductItem(name: 'Micro Sprinkler', spec: 'Full Circle 360 Degree Mist', price: '₹45 / Pc'),
    ],
    'ரெயின் கன் & ஹோஸ்': [
      ProductItem(name: 'Rain Gun 1.5 Inch', spec: 'Adjustable 30m Radius with Heavy Tripod', price: '₹4,500'),
      ProductItem(name: 'Kothari Rain Hose', spec: '40mm Laser Punched 100m Roll', price: '₹1,850'),
    ],
    'வால்வுகள் & ஃபில்டர்': [
      ProductItem(name: 'Screen Filter 2 Inch', spec: '120 Mesh Flow Rate 25m3/hr', price: '₹1,950'),
      ProductItem(name: 'Disc Filter 2.5 Inch', spec: 'Heavy Flow Sand & Algae Clean', price: '₹2,800'),
      ProductItem(name: 'Venturi Fertilizer Injector', spec: '2 Inch Assembly with Suction Pipe', price: '₹1,200'),
    ],
  };

  void _sendWhatsApp(String message) async {
    final Uri url = Uri.parse("https://wa.me/$ownerPhone?text=${Uri.encodeComponent(message)}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint("WhatsApp error");
    }
  }

  void _callStore() async {
    final Uri url = Uri.parse("tel:+917010061548");
    if (!await launchUrl(url)) {
      debugPrint("Call error");
    }
  }

  void _toggleAdminMode() {
    if (isAdminMode) {
      setState(() => isAdminMode = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('எடிட் மோட் மூடப்பட்டது.')));
      return;
    }

    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('உரிமையாளர் உள்நுழைவு'),
        content: TextField(
          controller: passController,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'பாஸ்வேர்டு PIN உள்ளிடவும் (1234)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (passController.text == '1234') {
                setState(() => isAdminMode = true);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('எடிட் மோட் ஆன் செய்யப்பட்டது!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தவறான PIN!')));
              }
            },
            child: const Text('உள்நுழை'),
          ),
        ],
      ),
    );
  }

  void _openCategoryPage(String title, IconData icon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryDetailScreen(
          categoryName: title,
          items: categories[title] ?? [],
          isAdmin: isAdminMode,
          onUpdate: () => setState(() {}),
          onWhatsAppOrder: (pName, pPrice) {
            _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, நான் இந்த பொருளை ஆர்டர் செய்ய விரும்புகிறேன்:\nபொருள்: $pName\nவிலை: $pPrice");
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(
            icon: Icon(isAdminMode ? Icons.edit_off : Icons.edit, color: isAdminMode ? Colors.amberAccent : Colors.white),
            tooltip: 'பொருட்கள் விலை/விவரம் எடிட் செய்ய',
            onPressed: _toggleAdminMode,
          ),
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: _callStore),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isAdminMode)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(8)),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.brown),
                    SizedBox(width: 8),
                    Expanded(child: Text('உரிமையாளர் எடிட் மோட் ஆன் செய்யப்பட்டுள்ளது. பிரிவுகளைத் தொட்டு விலை மற்றும் விவரங்களை மாற்றலாம்.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),

            // Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kothari Irrigation Systems', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('அங்கீகரிக்கப்பட்ட விற்பனையாளர்\nகொங்கணாபுரம் & வைகுந்தம்', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.3)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('பாசன உபகரணங்கள் (தொட்டு விவரம் பார்க்கவும்)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildCard('சொட்டு நீர் பாசனம்', 'Drip Pipes', Icons.water_drop),
                _buildCard('தெளிப்பான் பாசனம்', 'Mini Sprinklers', Icons.shower),
                _buildCard('ரெயின் கன் & ஹோஸ்', 'Rain Gun / Hose', Icons.grain),
                _buildCard('வால்வுகள் & ஃபில்டர்', 'Screen/Disc Filters', Icons.filter_alt),
              ],
            ),
            const SizedBox(height: 20),

            Card(
              color: const Color(0xFFFFF8E1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Color(0xFFFFE082)),
              ),
              child: ListTile(
                leading: const Icon(Icons.assignment, color: Color(0xFF6D4C41)),
                title: const Text('அரசு மானிய உதவி விவரங்கள்', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('பட்டா, சிட்டா ஆவணங்களுடன் மானியத்திற்கு அணுகவும்', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, அரசு மானிய சொட்டு நீர்ப்பாசன உதவி மற்றும் வழிமுறைகள் தேவை."),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.white,
        child: ElevatedButton.icon(
          onPressed: () => _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, பாசனப் பொருட்கள் விலை மற்றும் விவரங்கள் தேவை."),
          icon: const Icon(Icons.chat, color: Colors.white),
          label: const Text('வாட்ஸ்அப்பில் விசாரிக்க', style: TextStyle(color: Colors.white, fontSize: 16)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, String sub, IconData icon) {
    return InkWell(
      onTap: () => _openCategoryPage(title, icon),
      borderRadius: BorderRadius.circular(10),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: const Color(0xFF1B5E20)),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;
  final List<ProductItem> items;
  final bool isAdmin;
  final VoidCallback onUpdate;
  final Function(String, String) onWhatsAppOrder;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
    required this.items,
    required this.isAdmin,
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
                    widget.items.add(ProductItem(name: nameCtrl.text, spec: specCtrl.text, price: priceCtrl.text));
                  } else {
                    item.name = nameCtrl.text;
                    item.spec = specCtrl.text;
                    item.price = priceCtrl.text;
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
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: widget.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, idx) {
                final prod = widget.items[idx];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(prod.spec, style: const TextStyle(fontSize: 12, color: Colors.black84)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(prod.price, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20), fontSize: 15)),
                      const SizedBox(width: 8),
                      if (widget.isAdmin)
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _editProductDialog(prod, idx),
                        )
                      else
                        IconButton(
                          icon: const Icon(Icons.shopping_cart_checkout, color: Color(0xFF25D366)),
                          onPressed: () => widget.onWhatsAppOrder(prod.name, prod.price),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
