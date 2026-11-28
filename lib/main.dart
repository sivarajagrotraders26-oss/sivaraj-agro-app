import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const SivarajAgroApp());
}

class ProductItem {
  String name;
  String spec;
  String price;
  int stock;

  ProductItem({
    required this.name,
    required this.spec,
    required this.price,
    required this.stock,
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
    if (pinController.text.trim() == '222910') {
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
                    const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                    const Text('Kothari Irrigation Systems - விற்பனை & கணக்கு', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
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
                      TextField(controller: nameController, decoration: const InputDecoration(prefixIcon: Icon(Icons.person), labelText: 'உங்கள் பெயர்', border: OutlineInputBorder())),
                      const SizedBox(height: 12),
                      TextField(controller: phoneController, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(prefixIcon: Icon(Icons.phone), labelText: 'செல்போன் எண்', border: OutlineInputBorder(), counterText: '')),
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
                      TextField(controller: pinController, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock), labelText: 'நிர்வாக PIN எண்', border: OutlineInputBorder())),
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

  const StoreHomeScreen({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  final String primaryPhone = "917010061548";
  int _currentTabIndex = 0;

  late Map<String, List<ProductItem>> categories;
  List<TransactionRecord> transactions = [
    TransactionRecord(title: 'Inline Drip 400m Roll (3 Roll Sale)', amount: 9600, isIncome: true, date: DateTime.now().subtract(const Duration(hours: 3))),
    TransactionRecord(title: 'மினி ஸ்பிரிங்க்ளர் செட் (20 Pcs Sale)', amount: 2800, isIncome: true, date: DateTime.now().subtract(const Duration(hours: 2))),
    TransactionRecord(title: 'கடை சரக்கு லாரி வாடகை (Salem to Store)', amount: 850, isIncome: false, date: DateTime.now().subtract(const Duration(hours: 1))),
  ];

  @override
  void initState() {
    super.initState();
    categories = {
      'சொட்டு நீர் பாசனம்': [
        ProductItem(name: 'Kothari Inline Drip Pipe 16mm', spec: 'Class 2 / 40cm Spacing - 400m Roll', price: '₹3,200', stock: 45),
        ProductItem(name: 'Online Lateral Pipe 16mm', spec: 'Heavy UV Stabilized Virgin Material', price: '₹2,400', stock: 60),
        ProductItem(name: 'Kothari Turbo Drippers', spec: '4 LPH / 8 LPH Clog Free Emitters', price: '₹3.50 / Pc', stock: 1500),
      ],
      'தெளிப்பான் பாசனம்': [
        ProductItem(name: 'Kothari Mini Sprinkler Set', spec: 'Set with 1.2m Stand, Nozzle & Tube', price: '₹140 / Set', stock: 120),
        ProductItem(name: 'Micro Overhead Sprinkler', spec: '360° Uniform Spray for Veg Crops', price: '₹45 / Pc', stock: 8),
      ],
      'ரெயின் கன் & ஹோஸ்': [
        ProductItem(name: 'Kothari Rain Gun 1.5 Inch', spec: 'Heavy Brass Gear with 30m Tripod', price: '₹4,500', stock: 12),
        ProductItem(name: 'Kothari Rain Hose 40mm', spec: 'Laser Punched Multi-Hole - 100m Roll', price: '₹1,850', stock: 35),
      ],
      'வால்வுகள் & ஃபில்டர்': [
        ProductItem(name: 'Kothari Screen Filter 2 Inch', spec: '120 Mesh Heavy Duty Sand Filter', price: '₹1,950', stock: 18),
        ProductItem(name: 'Kothari Disc Filter 2.5 Inch', spec: 'High Volume Algae Cleaning Filter', price: '₹2,800', stock: 4),
        ProductItem(name: 'Venturi Fertilizer Injector', spec: '2 Inch Suction Manifold Assembly', price: '₹1,200', stock: 15),
      ],
    };
  }

  void _sendWhatsApp(String message) async {
    final Uri url = Uri.parse("https://wa.me/$primaryPhone?text=${Uri.encodeComponent(message)}");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) debugPrint("WhatsApp error");
  }

  void _makePhoneCall() async {
    final Uri url = Uri.parse("tel:+$primaryPhone");
    if (!await launchUrl(url)) debugPrint("Call error");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('சிவராஜ் அக்ரோ டிரேடர்ஸ்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text(widget.isOwner ? 'நிர்வாக கணக்கு (Owner Mode)' : 'வணக்கம், ${widget.userName}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: _makePhoneCall),
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthGateScreen()))),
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
              _buildCategoryCard('சொட்டு நீர் பாசனம்', 'Drip Pipes & Drippers', Icons.water_drop),
              _buildCategoryCard('தெளிப்பான் பாசனம்', 'Mini & Micro Sprinklers', Icons.shower),
              _buildCategoryCard('ரெயின் கன் & ஹோஸ்', 'Rain Gun / Laser Hose', Icons.grain),
              _buildCategoryCard('வால்வுகள் & ஃபில்டர்', 'Screen/Disc Filters', Icons.filter_alt),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, String sub, IconData icon) {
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
                _sendWhatsApp("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}).\nஆர்டர் பொருள்: $pName\nவிலை: $pPrice.");
              },
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(backgroundColor: Colors.green[50], radius: 26, child: Icon(icon, color: const Color(0xFF1B5E20), size: 28)),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 10), textAlign: TextAlign.center, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }

  // --- STOCK MANAGEMENT VIEW ---
  Widget _buildStockManagementView() {
    List<ProductItem> allItems = [];
    categories.forEach((key, list) => allItems.addAll(list));

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: allItems.length,
        itemBuilder: (context, idx) {
          final item = allItems[idx];
          final bool isLowStock = item.stock <= 5;
          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('${item.spec}\nவிலை: ${item.price}', style: const TextStyle(fontSize: 12)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'இருப்பு: ${item.stock}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isLowStock ? Colors.red : const Color(0xFF1B5E20),
                    ),
                  ),
                  if (isLowStock)
                    const Text('குறைந்த இருப்பு!', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
              onTap: () => _updateStockDialog(item),
            ),
          );
        },
      ),
    );
  }

  void _updateStockDialog(ProductItem item) {
    final stockCtrl = TextEditingController(text: item.stock.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${item.name} - இருப்பை மாற்ற'),
        content: TextField(
          controller: stockCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'புதிய இருப்பு எண்ணிக்கை', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              final newStock = int.tryParse(stockCtrl.text);
              if (newStock != null) {
                setState(() => item.stock = newStock);
                Navigator.pop(ctx);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }

  // --- ACCOUNTS / CASHBOOK VIEW ---
  Widget _buildAccountsView() {
    double totalIncome = transactions.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);
    double totalExpense = transactions.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);
    double balance = totalIncome - totalExpense;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransactionDialog,
        backgroundColor: const Color(0xFF1B5E20),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('வரவு / செலவு சேர்க்க', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryBox('மொத்த வரவு', '₹${totalIncome.toStringAsFixed(0)}', Colors.green[800]!),
                _buildSummaryBox('மொத்த செலவு', '₹${totalExpense.toStringAsFixed(0)}', Colors.red[800]!),
                _buildSummaryBox('நிகர இருப்பு', '₹${balance.toStringAsFixed(0)}', balance >= 0 ? Colors.blue[900]! : Colors.red),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: transactions.isEmpty
                ? const Center(child: Text('பதிவுகள் எதுவும் இல்லை'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: transactions.length,
                    itemBuilder: (context, idx) {
                      final tx = transactions[idx];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: tx.isIncome ? Colors.green[100] : Colors.red[100],
                            child: Icon(tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: tx.isIncome ? Colors.green : Colors.red),
                          ),
                          title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('${tx.date.day}/${tx.date.month}/${tx.date.year} - ${tx.date.hour}:${tx.date.minute.toString().padLeft(2, '0')}'),
                          trailing: Text(
                            '${tx.isIncome ? "+" : "-"} ₹${tx.amount.toStringAsFixed(0)}',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: tx.isIncome ? Colors.green[800] : Colors.red[800]),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  void _addTransactionDialog() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    bool isIncomeType = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('வரவு / செலவு பதிவு'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('வரவு (Sale)'),
                      selected: isIncomeType,
                      selectedColor: Colors.green[200],
                      onSelected: (val) => setDialogState(() => isIncomeType = true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('செலவு (Exp)'),
                      selected: !isIncomeType,
                      selectedColor: Colors.red[200],
                      onSelected: (val) => setDialogState(() => isIncomeType = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'விவரம்', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'தொகை (₹)', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(amountCtrl.text);
                if (titleCtrl.text.isNotEmpty && amt != null) {
                  setState(() {
                    transactions.insert(
                      0,
                      TransactionRecord(title: titleCtrl.text, amount: amt, isIncome: isIncomeType, date: DateTime.now()),
                    );
                  });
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
    final stockCtrl = TextEditingController(text: item?.stock.toString() ?? '10');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'புதிய பொருள் சேர்க்க' : 'பொருளை எடிட் செய்ய'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: specCtrl, decoration: const InputDecoration(labelText: 'அளவு / விவரம்', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'விலை (எ.கா: ₹1,500)', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'இருப்பு எண்ணிக்கை (Stock)', border: OutlineInputBorder())),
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
                final st = int.tryParse(stockCtrl.text) ?? 0;
                setState(() {
                  if (item == null) {
                    widget.items.add(ProductItem(
                      name: nameCtrl.text,
                      spec: specCtrl.text,
                      price: priceCtrl.text,
                      stock: st,
                    ));
                  } else {
                    item.name = nameCtrl.text;
                    item.spec = specCtrl.text;
                    item.price = priceCtrl.text;
                    item.stock = st;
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
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 2,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('${prod.spec}\nஇருப்பு: ${prod.stock} எண்ணிக்கை', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(prod.price, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20), fontSize: 15)),
                        const SizedBox(width: 8),
                        if (widget.isAdmin)
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editProductDialog(prod, idx))
                        else
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_checkout, color: Color(0xFF25D366), size: 26),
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
