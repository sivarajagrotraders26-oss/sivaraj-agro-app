import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MaterialApp(
    title: 'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
    debugShowCheckedModeBanner: false,
    home: AuthScreen(),
  ));
}

// ----------------- லாகின் திரை -----------------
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('10 இலக்க போன் எண்ணை உள்ளிடவும்')));
      return;
    }
    currentOtp = (1000 + Random().nextInt(9000)).toString();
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
        MaterialPageRoute(builder: (_) => StorePage(userName: nameCtrl.text.trim(), userPhone: phoneCtrl.text.trim(), isOwner: false)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தவறான OTP!')));
    }
  }

  void _loginOwner() {
    if (pinCtrl.text.trim() == '222910') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const StorePage(userName: 'உரிமையாளர்', userPhone: '7010061548', isOwner: true)),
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

// ----------------- முதன்மை ஸ்டோர் பக்கம் -----------------
class StorePage extends StatefulWidget {
  final String userName, userPhone;
  final bool isOwner;
  const StorePage({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int tabIdx = 0;
  final phone = "917010061548";

  // பொருட்கள் பட்டியல் (பெயர், படம், விவரம், விலை, இருப்பு)
  final products = [
    {
      'name': 'இன்லைன் டிரிப் பைப் 16mm',
      'spec': 'Class 2 / 40cm Spacing - 400m Roll',
      'price': '₹3,200',
      'stock': 40,
      'img': 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60'
    },
    {
      'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm',
      'spec': 'Heavy UV Stabilized Material',
      'price': '₹2,400',
      'stock': 55,
      'img': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=400&q=60'
    },
    {
      'name': 'டர்போ டிரிப்பர்கள் (Drippers)',
      'spec': '4 LPH / 8 LPH Clog Free Emitters',
      'price': '₹3.50 / Pc',
      'stock': 1200,
      'img': 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=400&q=60'
    },
    {
      'name': 'மினி ஸ்பிரிங்க்ளர் செட்',
      'spec': 'Set with Stand, Nozzle & Tube',
      'price': '₹140 / Set',
      'stock': 85,
      'img': 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&q=60'
    },
    {
      'name': 'மைக்ரோ ஸ்பிரிங்க்ளர்',
      'spec': '360 Degree Spray for Crops',
      'price': '₹45 / Pc',
      'stock': 110,
      'img': 'https://images.unsplash.com/photo-1530587191325-3db32d826c18?w=400&q=60'
    },
    {
      'name': 'ரெயின் கன் 1.5 Inch',
      'spec': 'Heavy Brass Gear with 30m Tripod',
      'price': '₹4,500',
      'stock': 12,
      'img': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&q=60'
    },
    {
      'name': 'ரெயின் ஹோஸ் 40mm',
      'spec': 'Laser Punched Multi-Hole - 100m Roll',
      'price': '₹1,850',
      'stock': 28,
      'img': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&q=60'
    },
    {
      'name': 'ஸ்கிரீன் ஃபில்டர் 2 Inch',
      'spec': '120 Mesh Heavy Duty Sand Filter',
      'price': '₹1,950',
      'stock': 15,
      'img': 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400&q=60'
    },
    {
      'name': 'டிஸ்க் ஃபில்டர் 2.5 Inch',
      'spec': 'High Volume Algae Cleaning Filter',
      'price': '₹2,800',
      'stock': 8,
      'img': 'https://images.unsplash.com/photo-1581092335397-9583fe92d232?w=400&q=60'
    },
    {
      'name': 'வென்சுரி இன்ஜெக்டர்',
      'spec': '2 Inch Suction Manifold Assembly',
      'price': '₹1,200',
      'stock': 16,
      'img': 'https://images.unsplash.com/photo-1584467735871-8e85353a8413?w=400&q=60'
    },
  ];

  // கடை வரவு செலவு கணக்கு
  final transactions = [
    {'title': 'கொங்கணாபுரம் விவசாயி சொட்டு நீர் விற்பனை', 'amount': 12500, 'isIncome': true},
    {'title': 'கோத்தாரி பைப் கம்பெனி கொள்முதல்', 'amount': 28000, 'isIncome': false},
    {'title': 'வைகுந்தம் மினி ஸ்பிரிங்க்ளர் விற்பனை', 'amount': 4200, 'isIncome': true},
  ];

  // ஆர்டர் பட்டியல்
  final orders = [
    {'customer': 'முருகேசன்', 'phone': '9842512345', 'product': 'இன்லைன் டிரிப் பைப் 16mm (2 Roll)', 'status': 'டெலிவரி செய்யப்பட்டது'},
    {'customer': 'செல்வம்', 'phone': '9787611223', 'product': 'ரெயின் கன் செட் (1 Set)', 'status': 'நிலுவையில் (Pending)'},
  ];

  void _sendWA(String text) async {
    final u = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
  }

  void _customerPlaceOrder(Map item) {
    setState(() {
      orders.insert(0, {
        'customer': widget.userName,
        'phone': widget.userPhone,
        'product': '${item['name']} (${item['price']})',
        'status': 'புதிய ஆர்டர் (New)',
      });
    });
    _sendWA("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}).\nஆர்டர்: ${item['name']}\nவிலை: ${item['price']}");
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
          ? (tabIdx == 0
              ? _buildProductsTab()
              : (tabIdx == 1 ? _buildStockTab() : (tabIdx == 2 ? _buildLedgerTab() : _buildOrdersTab())))
          : _buildProductsTab(),
      bottomNavigationBar: widget.isOwner
          ? BottomNavigationBar(
              currentIndex: tabIdx,
              onTap: (i) => setState(() => tabIdx = i),
              selectedItemColor: const Color(0xFF1B5E20),
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.store), label: 'பொருட்கள்'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'இருப்பு'),
                BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'வரவு-செலவு'),
                BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'ஆர்டர்கள்'),
              ],
            )
          : Container(
              padding: const EdgeInsets.all(10),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.all(12)),
                icon: const Icon(Icons.chat, color: Colors.white),
                label: const Text('வாட்ஸ்அப்பில் தொடர்புகொள்ள', style: TextStyle(color: Colors.white, fontSize: 15)),
                onPressed: () => _sendWA("வணக்கம் சிவராஜ் அக்ரோ, பெயர்: ${widget.userName} (${widget.userPhone}). பாசன உபகரணங்கள் தேவை."),
              ),
            ),
    );
  }

  // 1. தயாரிப்புகள் முகப்புப் பக்கம் (படம், பெயர், விலை, ஆர்டர் பட்டன்)
  Widget _buildProductsTab() {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF1B5E20), borderRadius: BorderRadius.circular(10)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('விவசாய பாசன அமைப்புகள்', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              SizedBox(height: 4),
              Text('சொட்டு நீர் & தெளிப்பான் பாசன உபகரணங்கள் - கொங்கணாபுரம் & வைகுந்தம்.', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ),
        if (widget.isOwner)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
              onPressed: () => _showProductDialog(),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('புதிய பொருள் சேர்க்க', style: TextStyle(color: Colors.white)),
            ),
          ),
        const SizedBox(height: 10),
        for (var item in products)
          Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['img'].toString(),
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 70,
                        height: 70,
                        color: Colors.green[50],
                        child: const Icon(Icons.water_drop, color: Color(0xFF1B5E20), size: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(item['spec'].toString(), style: const TextStyle(color: Colors.black54, fontSize: 11)),
                        const SizedBox(height: 4),
                        Text(item['price'].toString(), style: const TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ),
                  if (widget.isOwner)
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showProductDialog(item),
                    )
                  else
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      icon: const Icon(Icons.chat, color: Colors.white, size: 16),
                      label: const Text('ஆர்டர்', style: TextStyle(color: Colors.white, fontSize: 12)),
                      onPressed: () => _customerPlaceOrder(item),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // 2. இருப்பு (Stock) திரை - நிர்வாகி மட்டும் எடிட் செய்யும் வசதி
  Widget _buildStockTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: products.length,
      itemBuilder: (context, idx) {
        final item = products[idx];
        final int st = item['stock'] as int;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(item['img'].toString(), width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image)),
            ),
            title: Text(item['name'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('விலை: ${item['price']}\nஇருப்பு: $st', style: TextStyle(color: st <= 10 ? Colors.red : const Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                  onPressed: () {
                    if (st > 0) setState(() => item['stock'] = st - 1);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: Color(0xFF1B5E20)),
                  onPressed: () {
                    setState(() => item['stock'] = st + 1);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 3. வரவு-செலவு (Ledger) திரை - நிர்வாகி மட்டும்
  Widget _buildLedgerTab() {
    int inc = 0, exp = 0;
    for (var t in transactions) {
      if (t['isIncome'] == true) {
        inc += (t['amount'] as int);
      } else {
        exp += (t['amount'] as int);
      }
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1B5E20),
        onPressed: () => _showTxDialog(),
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
                Column(children: [const Text('மொத்த வரவு', style: TextStyle(fontSize: 11)), Text('₹$inc', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15))]),
                Column(children: [const Text('மொத்த செலவு', style: TextStyle(fontSize: 11)), Text('₹$exp', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 15))]),
                Column(children: [const Text('மீத இருப்பு', style: TextStyle(fontSize: 11)), Text('₹${inc - exp}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 15))]),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: transactions.length,
              itemBuilder: (context, idx) {
                final t = transactions[idx];
                final bool isInc = t['isIncome'] as bool;
                return Card(
                  child: ListTile(
                    title: Text(t['title'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    trailing: Text('${isInc ? "+₹" : "-₹"}${t['amount']}', style: TextStyle(color: isInc ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 14)),
                    onLongPress: () {
                      setState(() => transactions.removeAt(idx));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('பதிவு நீக்கப்பட்டது')));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 4. ஆர்டர்கள் மேலாண்மை திரை - நிர்வாகி மட்டும்
  Widget _buildOrdersTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1B5E20),
        onPressed: () => _showAddOrderDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: orders.isEmpty
          ? const Center(child: Text('ஆர்டர்கள் எதுவும் இல்லை'))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: orders.length,
              itemBuilder: (context, idx) {
                final ord = orders[idx];
                final isDelivered = ord['status'] == 'டெலிவரி செய்யப்பட்டது';
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isDelivered ? Colors.green[100] : Colors.orange[100],
                      child: Icon(isDelivered ? Icons.check_circle : Icons.pending, color: isDelivered ? Colors.green : Colors.orange),
                    ),
                    title: Text('${ord['customer']} - ${ord['phone']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('பொருள்: ${ord['product']}\nநிலை: ${ord['status']}'),
                    trailing: PopupMenuButton(
                      onSelected: (val) {
                        setState(() {
                          if (val == 'delete') {
                            orders.removeAt(idx);
                          } else {
                            ord['status'] = val.toString();
                          }
                        });
                      },
                      itemBuilder: (c) => [
                        const PopupMenuItem(value: 'டெலிவரி செய்யப்பட்டது', child: Text('டெலிவரி செய்யப்பட்டது')),
                        const PopupMenuItem(value: 'நிலுவையில் (Pending)', child: Text('நிலுவையில் (Pending)')),
                        const PopupMenuItem(value: 'delete', child: Text('நீக்கு', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // பொருள் சேர்க்க/எடிட் செய்ய டயலாக்
  void _showProductDialog([Map? item]) {
    final n = TextEditingController(text: item != null ? item['name'].toString() : '');
    final s = TextEditingController(text: item != null ? item['spec'].toString() : '');
    final p = TextEditingController(text: item != null ? item['price'].toString() : '');
    final st = TextEditingController(text: item != null ? item['stock'].toString() : '10');
    final im = TextEditingController(text: item != null ? item['img'].toString() : 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60');

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(item == null ? 'புதிய பொருள் சேர்க்க' : 'பொருள் எடிட்'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: n, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
              TextField(controller: s, decoration: const InputDecoration(labelText: 'விவரம் / அளவு')),
              TextField(controller: p, decoration: const InputDecoration(labelText: 'விலை (₹)')),
              TextField(controller: st, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'இருப்பு எண்ணிக்கை')),
              TextField(controller: im, decoration: const InputDecoration(labelText: 'புகைப்பட URL லிங்க்')),
            ],
          ),
        ),
        actions: [
          if (item != null)
            TextButton(
              onPressed: () {
                setState(() => products.remove(item));
                Navigator.pop(c);
              },
              child: const Text('நீக்கு', style: TextStyle(color: Colors.red)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (n.text.isNotEmpty) {
                setState(() {
                  if (item == null) {
                    products.add({
                      'name': n.text,
                      'spec': s.text,
                      'price': p.text,
                      'stock': int.tryParse(st.text) ?? 0,
                      'img': im.text.isNotEmpty ? im.text : 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60',
                    });
                  } else {
                    item['name'] = n.text;
                    item['spec'] = s.text;
                    item['price'] = p.text;
                    item['stock'] = int.tryParse(st.text) ?? 0;
                    item['img'] = im.text;
                  }
                });
                Navigator.pop(c);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }

  // வரவு செலவு சேர்க்க டயலாக்
  void _showTxDialog() {
    final t = TextEditingController();
    final a = TextEditingController();
    bool isInc = true;

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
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
              TextField(controller: a, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'தொகை (₹)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('ரத்து')),
            ElevatedButton(
              onPressed: () {
                final val = int.tryParse(a.text);
                if (t.text.isNotEmpty && val != null) {
                  setState(() {
                    transactions.insert(0, {'title': t.text, 'amount': val, 'isIncome': isInc});
                  });
                  Navigator.pop(c);
                }
              },
              child: const Text('சேமி'),
            ),
          ],
        ),
      ),
    );
  }

  // மேனுவலாக ஆர்டர் சேர்க்க டயலாக்
  void _showAddOrderDialog() {
    final cCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final prCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('புதிய ஆர்டர் பதிவு'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cCtrl, decoration: const InputDecoration(labelText: 'விவசாயி பெயர்')),
            TextField(controller: pCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'போன் எண்')),
            TextField(controller: prCtrl, decoration: const InputDecoration(labelText: 'பொருட்கள் விவரம்')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('ரத்து')),
          ElevatedButton(
            onPressed: () {
              if (cCtrl.text.isNotEmpty) {
                setState(() {
                  orders.insert(0, {
                    'customer': cCtrl.text,
                    'phone': pCtrl.text,
                    'product': prCtrl.text,
                    'status': 'நிலுவையில் (Pending)',
                  });
                });
                Navigator.pop(c);
              }
            },
            child: const Text('சேமி'),
          ),
        ],
      ),
    );
  }
}
