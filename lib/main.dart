import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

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
  final emailCtrl = TextEditingController(
  text: 'sivarajagrotraders26@gmail.com',
);
final passwordCtrl = TextEditingController();
bool ownerLoading = false;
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

  Future<void> _loginOwner() async {
  final email = emailCtrl.text.trim();
  final password = passwordCtrl.text;

  if (email.isEmpty || password.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email மற்றும் Password உள்ளிடவும்')),
    );
    return;
  }

  setState(() => ownerLoading = true);

  try {
    final credential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (credential.user?.uid !=
        '3xlbG0Qx9HV43knOQW7EZAKphZB3') {
      await FirebaseAuth.instance.signOut();
      throw Exception('நிர்வாகி அனுமதி இல்லை');
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const StorePage(
          userName: 'உரிமையாளர்',
          userPhone: '7010061548',
          isOwner: true,
        ),
      ),
    );
  } on FirebaseAuthException catch (e) {
    String message = 'Login செய்ய முடியவில்லை.';

    if (e.code == 'invalid-credential' ||
        e.code == 'wrong-password' ||
        e.code == 'user-not-found') {
      message = 'Email அல்லது Password தவறாக உள்ளது.';
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  } finally {
    if (mounted) setState(() => ownerLoading = false);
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
                      TextField(
  controller: emailCtrl,
  keyboardType: TextInputType.emailAddress,
  decoration: const InputDecoration(
    labelText: 'நிர்வாகி Email',
    border: OutlineInputBorder(),
  ),
),
const SizedBox(height: 10),

TextField(
  controller: passwordCtrl,
  obscureText: true,
  decoration: const InputDecoration(
    labelText: 'Password',
    border: OutlineInputBorder(),
  ),
),
const SizedBox(height: 14),

SizedBox(
  width: double.infinity,
  height: 44,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.amber[900],
    ),
    onPressed: ownerLoading ? null : _loginOwner,
    child: ownerLoading
        ? const CircularProgressIndicator(color: Colors.white)
        : const Text(
            'நிர்வாகியாக நுழைக',
            style: TextStyle(color: Colors.white),
          ),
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

// ----------------- முதன்மை ஆப் பக்கம் -----------------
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
  String? profileImagePath;

  final products = [
    {
      'name': 'இன்லைன் டிரிப் பைப் 16mm',
      'spec': 'Class 2 / 40cm Spacing - 400m Roll',
      'price': '₹3,200',
      'stock': 40,
      'img': 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60',
      'isLocal': false,
    },
    {
      'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm',
      'spec': 'Heavy UV Stabilized Material',
      'price': '₹2,400',
      'stock': 55,
      'img': 'https://images.unsplash.com/photo-1589923188900-85dae523342b?w=400&q=60',
      'isLocal': false,
    },
    {
      'name': 'டர்போ டிரிப்பர்கள் (Drippers)',
      'spec': '4 LPH / 8 LPH Clog Free Emitters',
      'price': '₹3.50 / Pc',
      'stock': 1200,
      'img': 'https://images.unsplash.com/photo-1615811361523-6bd03d7748e7?w=400&q=60',
      'isLocal': false,
    },
    {
      'name': 'மினி ஸ்பிரிங்க்ளர் செட்',
      'spec': 'Set with Stand, Nozzle & Tube',
      'price': '₹140 / Set',
      'stock': 85,
      'img': 'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=400&q=60',
      'isLocal': false,
    },
    {
      'name': 'ரெயின் கன் 1.5 Inch',
      'spec': 'Heavy Brass Gear with 30m Tripod',
      'price': '₹4,500',
      'stock': 12,
      'img': 'https://images.unsplash.com/photo-1574943320219-553eb213f72d?w=400&q=60',
      'isLocal': false,
    },
    {
      'name': 'ரெயின் ஹோஸ் 40mm',
      'spec': 'Laser Punched Multi-Hole - 100m Roll',
      'price': '₹1,850',
      'stock': 28,
      'img': 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=400&q=60',
      'isLocal': false,
    },
  ];

  final transactions = [
    {'title': 'கொங்கணாபுரம் விவசாயி சொட்டு நீர் விற்பனை', 'amount': 12500, 'isIncome': true},
    {'title': 'கோத்தாரி பைப் கொள்முதல்', 'amount': 28000, 'isIncome': false},
    {'title': 'மினி ஸ்பிரிங்க்ளர் விற்பனை', 'amount': 4200, 'isIncome': true},
  ];

  final orders = [
    {'customer': 'முருகேசன்', 'phone': '9842512345', 'product': 'இன்லைன் டிரிப் பைப் 16mm (2 Roll)', 'status': 'டெலிவரி செய்யப்பட்டது'},
  ];

  void _sendWA(String text) async {
    final u = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
  }

  Future<void> _pickProfileImage() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image);
    if (res != null && res.files.single.path != null) {
      setState(() {
        profileImagePath = res.files.single.path;
      });
    }
  }

  Widget _buildProductImage(Map item, double size) {
    if (item['isLocal'] == true && item['img'] != null && item['img'].toString().isNotEmpty) {
      return Image.file(
        File(item['img'].toString()),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultImageWidget(size),
      );
    } else {
      return Image.network(
        item['img'].toString(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _defaultImageWidget(size),
      );
    }
  }

  Widget _defaultImageWidget(double size) {
    return Container(
      width: size,
      height: size,
      color: Colors.green[50],
      child: Icon(Icons.water_drop, color: const Color(0xFF1B5E20), size: size * 0.5),
    );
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
            onPressed: () async {
  if (widget.isOwner) {
    await FirebaseAuth.instance.signOut();
  }

  if (!context.mounted) return;

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const AuthScreen(),
    ),
  );
},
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

  // 1. தயாரிப்புகள் பட்டியல் & Profile கார்டு
  Widget _buildProductsTab() {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _pickProfileImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: const Color(0xFFE8F5E9),
                        backgroundImage: profileImagePath != null ? FileImage(File(profileImagePath!)) : null,
                        child: profileImagePath == null ? const Icon(Icons.person, size: 34, color: Color(0xFF1B5E20)) : null,
                      ),
                      const Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: Color(0xFF1B5E20),
                          child: Icon(Icons.camera_alt, size: 11, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(widget.isOwner ? 'கடை நிர்வாகி (Salem)' : 'விவசாயி (${widget.userPhone})', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      const Text('கொங்கணாபுரம் & வைகுந்தம்', style: TextStyle(color: Color(0xFF1B5E20), fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (widget.isOwner)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
              onPressed: () => _showProductDialog(),
              icon: const Icon(Icons.add_photo_alternate, color: Colors.white),
              label: const Text('புதிய பொருள் சேர்க்க (கேலரி படம்)', style: TextStyle(color: Colors.white)),
            ),
          ),
        const SizedBox(height: 6),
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
                    child: _buildProductImage(item, 70),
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
                      onPressed: () {
                        setState(() {
                          orders.insert(0, {
                            'customer': widget.userName,
                            'phone': widget.userPhone,
                            'product': '${item['name']} (${item['price']})',
                            'status': 'புதிய ஆர்டர்',
                          });
                        });
                        _sendWA("வணக்கம் சிவராஜ் அக்ரோ,\nவாடிக்கையாளர்: ${widget.userName} (${widget.userPhone})\nஆர்டர்: ${item['name']}\nவிலை: ${item['price']}");
                      },
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // 2. இருப்பு (Stock)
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
              child: _buildProductImage(item, 44),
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

  // 3. வரவு-செலவு (Ledger)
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

  // 4. ஆர்டர்கள் மேலாண்மை
  Widget _buildOrdersTab() {
    return orders.isEmpty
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
          );
  }

  void _showProductDialog([Map? item]) {
    final n = TextEditingController(text: item != null ? item['name'].toString() : '');
    final s = TextEditingController(text: item != null ? item['spec'].toString() : '');
    final p = TextEditingController(text: item != null ? item['price'].toString() : '');
    final st = TextEditingController(text: item != null ? item['stock'].toString() : '10');

    String chosenPath = item != null ? item['img'].toString() : '';
    bool isLocalFile = item != null ? (item['isLocal'] == true) : false;

    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(item == null ? 'புதிய பொருள் சேர்க்க' : 'பொருள் எடிட்'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final res = await FilePicker.platform.pickFiles(type: FileType.image);
                    if (res != null && res.files.single.path != null) {
                      setDialogState(() {
                        chosenPath = res.files.single.path!;
                        isLocalFile = true;
                      });
                    }
                  },
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: chosenPath.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: isLocalFile
                                ? Image.file(File(chosenPath), fit: BoxFit.cover)
                                : Image.network(chosenPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, size: 36, color: Colors.grey),
                              SizedBox(height: 4),
                              Text('கேலரியிலிருந்து படம் தேர்வு செய்ய தொடவும்', style: TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(controller: n, decoration: const InputDecoration(labelText: 'பொருளின் பெயர்')),
                TextField(controller: s, decoration: const InputDecoration(labelText: 'விவரம் / அளவு')),
                TextField(controller: p, decoration: const InputDecoration(labelText: 'விலை (₹)')),
                TextField(controller: st, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'இருப்பு எண்ணிக்கை')),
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
                        'img': chosenPath.isNotEmpty ? chosenPath : 'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60',
                        'isLocal': isLocalFile,
                      });
                    } else {
                      item['name'] = n.text;
                      item['spec'] = s.text;
                      item['price'] = p.text;
                      item['stock'] = int.tryParse(st.text) ?? 0;
                      item['img'] = chosenPath;
                      item['isLocal'] = isLocalFile;
                    }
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
}
