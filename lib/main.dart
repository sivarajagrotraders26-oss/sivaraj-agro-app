import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const SivarajAgroApp());

class ProductItem {
  String name, spec, price, imageUrl;
  int stock;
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

  late Map<String, List<ProductItem>> categories;
  List<TransactionRecord> transactions = [
    TransactionRecord(title: 'இன்லைன் டிரிப் பைப் விற்பனை', amount: 9600, isIncome: true, date: DateTime.now()),
    TransactionRecord(title: 'மினி ஸ்பிரிங்க்ளர் செட் விற்பனை', amount: 2800, isIncome: true, date: DateTime.now()),
    TransactionRecord(title: 'சரக்கு வாகன வாடகை', amount: 850, isIncome: false, date: DateTime.now()),
  ];

  @override
  void initState() {
    super.initState();
    categories = {
      'சொட்டு நீர் பாசனம்': [
        ProductItem(name: 'இன்லைன் டிரிப் பைப் 16mm', spec: 'Class 2 / 40cm Spacing - 400m Roll', price: '₹3,200', stock: 45, imageUrl: 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60'),
        ProductItem(name: 'ஆன்லைன் லேட்ரல் பைப் 16mm', spec: 'Heavy UV Stabilized Material', price: '₹2,400', stock: 60, imageUrl: 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=400&q=60'),
        ProductItem(name: 'டர்போ டிரிப்பர்கள்', spec: '4 LPH / 8 LPH Clog Free Emitters', price: '₹3.50 / Pc', stock: 1500, imageUrl: 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=400&q=60'),
      ],
      'தெளிப்பான் பாசனம்': [
        ProductItem(name: 'மினி ஸ்பிரிங்க்ளர் செட்', spec: 'Set with Stand, Nozzle & Tube', price: '₹140 / Set', stock: 120, imageUrl: 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&q=60'),
        ProductItem(name: 'மைக்ரோ ஸ்பிரிங்க்ளர்', spec: '360 Degree Spray for Crops', price: '₹45 / Pc', stock: 8, imageUrl: 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=400&q=60'),
      ],
      'ரெயின் கன் & ஹோஸ்': [
        ProductItem(name: 'ரெயின் கன் 1.5 Inch', spec: 'Heavy Brass Gear with 30m Tripod', price: '₹4,500', stock: 12, imageUrl: 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&q=60'),
        ProductItem(name: 'ரெயின் ஹோஸ் 40mm', spec: 'Laser Punched Multi-Hole - 100m Roll', price: '₹1,850', stock: 35, imageUrl: 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&q=60'),
      ],
      'வால்வுகள் & ஃபில்டர்': [
        ProductItem(name: 'ஸ்கிரீன் ஃபில்டர் 2 Inch', spec: '120 Mesh Heavy Duty Sand Filter', price: '₹1,950', stock: 18, imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&q=60'),
        ProductItem(name: 'டிஸ்க் ஃபில்டர் 2.5 Inch', spec: 'High Volume Algae Cleaning Filter', price: '₹2,800', stock: 4, imageUrl: 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?w=400&q=60'),
        ProductItem(name: 'வென்சுரி இன்ஜெக்டர்', spec: '2 Inch Suction Manifold Assembly', price: '₹1,200', stock: 15, imageUrl: 'https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=400&q=60'),
      ],
    };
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
              items: categories[title] ?? [],
              isAdmin: widget.isOwner,
              onUpdate: () => setState(() {}),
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
          children: [
            CircleAvatar(backgroundColor: Colors.green[50], radius: 26, child: Icon(icon, color: const Color(0xFF1B5E20), size: 28)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  // --- STOCK TAB WITH DIRECT EDIT AND +/- BUTTONS ---
  Widget _buildStockTab() {
    List<ProductItem> allItems = [];
    categories.forEach((_, list) => allItems.addAll(list));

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
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      item.imageUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 40),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('விலை: ${item.price}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        Row(
                          children: [
                            Text(
                              'இருப்பு: ${item.stock}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isLowStock ? Colors.red : const Color(0xFF1B5E20),
                              ),
                            ),
                            if (isLowStock)
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Text('(குறைந்தது!)', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Quick - Button
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                    onPressed: () {
                      if (item.stock > 0) {
                        setState(() => item.stock--);
                      }
                    },
                  ),
                  // Quick + Button
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Color(0xFF1B5E20)),
                    onPressed: () {
                      setState(() => item.stock++);
                    },
                  ),
                  // Direct Value Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                    onPressed: () => _showStockEditDialog(item),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showStockEditDialog(ProductItem item) {
    final ctrl = TextEditingController(text: item.stock.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${item.name} - ஸ்டாக் எடிட்'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'இருப்பு எண்ணிக்கை (Stock)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text);
              if (val != null) {
                setState(() => item.stock = val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }

  Widget _buildCashbookTab() {
    double inc = transactions.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);
    double exp = transactions.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);
    double bal = inc - exp;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editTransactionDialog(),
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.green[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [const Text('வரவு', style: TextStyle(fontSize: 11)), Text('₹${inc.toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.green))]),
                Column(children: [const Text('செலவு', style: TextStyle(fontSize: 11)), Text('₹${exp.toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.red))]),
                Column(children: [const Text('இருப்பு', style: TextStyle(fontSize: 11)), Text('₹${bal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blue))]),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: transactions.length,
              itemBuilder: (context, idx) {
                final tx = transactions[idx];
                return Card(
                  child: ListTile(
                    title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${tx.date.day}/${tx.date.month} - ₹${tx.amount.toStringAsFixed(0)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(tx.isIncome ? '+ வரவு' : '- செலவு', style: TextStyle(fontWeight: FontWeight.bold, color: tx.isIncome ? Colors.green : Colors.red)),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                          onPressed: () => _editTransactionDialog(tx, idx),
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
  }

  void _editTransactionDialog([TransactionRecord? tx, int? idx]) {
    final tCtrl = TextEditingController(text: tx?.title ?? '');
    final aCtrl = TextEditingController(text: tx != null ? tx.amount.toStringAsFixed(0) : '');
    bool isInc = tx?.isIncome ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(tx == null ? 'புதிய வரவு/செலவு' : 'எடிட் பதிவு'),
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
            if (tx != null)
              TextButton(
                onPressed: () {
                  setState(() => transactions.removeAt(idx!));
                  Navigator.pop(ctx);
                },
                child: const Text('நீக்கு', style: TextStyle(color: Colors.red)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
            ElevatedButton(
              onPressed: () {
                final amt = double.tryParse(aCtrl.text);
                if (tCtrl.text.isNotEmpty && amt != null) {
                  setState(() {
                    if (tx == null) {
                      transactions.insert(0, TransactionRecord(title: tCtrl.text, amount: amt, isIncome: isInc, date: DateTime.now()));
                    } else {
                      tx.title = tCtrl.text;
                      tx.amount = amt;
                      tx.isIncome = isInc;
                    }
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
  void _editProduct([ProductItem? item, int? index]) {
    final nCtrl = TextEditingController(text: item?.name ?? '');
    final sCtrl = TextEditingController(text: item?.spec ?? '');
    final pCtrl = TextEditingController(text: item?.price ?? '');
    final stCtrl = TextEditingController(text: item?.stock.toString() ?? '10');
    final imgCtrl = TextEditingController(text: item?.imageUrl ?? 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'பொருள் சேர்க்க' : 'பொருளை எடிட் செய்ய'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nCtrl, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
              TextField(controller: sCtrl, decoration: const InputDecoration(labelText: 'அளவு / விவரம்')),
              TextField(controller: pCtrl, decoration: const InputDecoration(labelText: 'விலை (₹)')),
              TextField(controller: stCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'இருப்பு எண்ணிக்கை (Stock)')),
              TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'படத்தின் லிங்க் (Image URL)')),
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
              child: const Text('நீக்கு', style: TextStyle(color: Colors.red)),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (nCtrl.text.isNotEmpty) {
                final st = int.tryParse(stCtrl.text) ?? 0;
                setState(() {
                  if (item == null) {
                    widget.items.add(ProductItem(name: nCtrl.text, spec: sCtrl.text, price: pCtrl.text, stock: st, imageUrl: imgCtrl.text));
                  } else {
                    item.name = nCtrl.text;
                    item.spec = sCtrl.text;
                    item.price = pCtrl.text;
                    item.stock = st;
                    item.imageUrl = imgCtrl.text;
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
          ? FloatingActionButton(
              onPressed: () => _editProduct(),
              backgroundColor: const Color(0xFF1B5E20),
              child: const Icon(Icons.add, color: Colors.white),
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
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(prod.imageUrl, width: 70, height: 70, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 50)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(prod.spec, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(prod.price, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20), fontSize: 14)),
                                  const SizedBox(width: 8),
                                  if (widget.isAdmin)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
                                      child: Text('இருப்பு: ${prod.stock}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (widget.isAdmin)
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editProduct(prod, idx))
                        else
                          IconButton(icon: const Icon(Icons.chat, color: Color(0xFF25D366)), onPressed: () => widget.onWhatsAppOrder(prod.name, prod.price)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
