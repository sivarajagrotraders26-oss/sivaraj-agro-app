import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const adminUid = '3xlbG0Qx9HV43knOQW7EZAKphZB3';
const shopPhone = '917010061548';
const shopGreen = Color(0xFF1B5E20);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
        colorScheme: ColorScheme.fromSeed(seedColor: shopGreen),
        useMaterial3: true,
      ),
      home: const AuthScreen(),
    );
  }
}

// ---------------- LOGIN ----------------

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

  bool isOwner = false;
  bool otpSent = false;
  bool ownerLoading = false;
  String currentOtp = '';

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    otpCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _sendOtp() {
    final name = nameCtrl.text.trim();
    final phone = phoneCtrl.text.trim();

    if (name.isEmpty) {
      _showMessage('உங்கள் பெயரை உள்ளிடவும்');
      return;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      _showMessage('சரியான 10 இலக்க போன் எண்ணை உள்ளிடவும்');
      return;
    }

    // இது சோதனை OTP மட்டுமே. SMS அனுப்பப்படாது.
    currentOtp = (1000 + Random().nextInt(9000)).toString();

    setState(() {
      otpSent = true;
      otpCtrl.clear();
    });

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('சோதனை OTP'),
        content: Text(
          'உங்கள் சோதனை OTP: $currentOtp\n'
          'உண்மையான SMS அனுப்பப்படவில்லை.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('சரி'),
          ),
        ],
      ),
    );
  }

  void _verifyOtp() {
    if (currentOtp.isEmpty || otpCtrl.text.trim() != currentOtp) {
      _showMessage('தவறான OTP!');
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => StorePage(
          userName: nameCtrl.text.trim(),
          userPhone: phoneCtrl.text.trim(),
          isOwner: false,
        ),
      ),
    );
  }

  Future<void> _loginOwner() async {
    final email = emailCtrl.text.trim();
    final password = passwordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email மற்றும் Password உள்ளிடவும்');
      return;
    }

    setState(() => ownerLoading = true);

    try {
      final credential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user?.uid != adminUid) {
        await FirebaseAuth.instance.signOut();
        throw Exception('நிர்வாகி அனுமதி இல்லை.');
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
      var message = 'Login செய்ய முடியவில்லை.';

      if (e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'user-not-found' ||
          e.code == 'invalid-email') {
        message = 'Email அல்லது Password தவறாக உள்ளது.';
      } else if (e.code == 'network-request-failed') {
        message = 'இணைய இணைப்பை சரிபார்க்கவும்.';
      }

      _showMessage(message);
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => ownerLoading = false);
      }
    }
  }

  Widget _modeButton(
    String title,
    bool selected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              selected ? shopGreen : Colors.grey.shade200,
          foregroundColor:
              selected ? Colors.white : Colors.black87,
        ),
        onPressed: onTap,
        child: Text(title),
      ),
    );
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
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(
                        Icons.agriculture,
                        size: 38,
                        color: shopGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: shopGreen,
                      ),
                    ),
                    const Text(
                      'விவசாய பாசன உபகரணங்கள்',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _modeButton(
                          'வாடிக்கையாளர்',
                          !isOwner,
                          () => setState(() {
                            isOwner = false;
                            otpSent = false;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _modeButton(
                          'கடை நிர்வாகி',
                          isOwner,
                          () => setState(() => isOwner = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!isOwner) ...[
                      if (!otpSent) ...[
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'உங்கள் பெயர்',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: const InputDecoration(
                            labelText: '10 இலக்க போன் எண்',
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: shopGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _sendOtp,
                            child: const Text('OTP பெறுக'),
                          ),
                        ),
                      ] else ...[
                        Text(
                          'எண்: ${phoneCtrl.text}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: otpCtrl,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            labelText: '4 இலக்க OTP உள்ளிடவும்',
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: shopGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _verifyOtp,
                            child: const Text('உள்நுழைக'),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => otpSent = false);
                          },
                          child: const Text('எண்ணை மாற்றுக'),
                        ),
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
                            backgroundColor: Colors.amber.shade900,
                            foregroundColor: Colors.white,
                          ),
                          onPressed:
                              ownerLoading ? null : _loginOwner,
                          child: ownerLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('நிர்வாகியாக நுழைக'),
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

// ---------------- STORE ----------------

class StorePage extends StatefulWidget {
  final String userName;
  final String userPhone;
  final bool isOwner;

  const StorePage({
    super.key,
    required this.userName,
    required this.userPhone,
    required this.isOwner,
  });

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  int tabIdx = 0;

  final db = FirebaseFirestore.instance;
  final storage = FirebaseStorage.instance;

  final List<Map<String, dynamic>> transactions = [];

  CollectionReference<Map<String, dynamic>> get productsRef =>
      db.collection('products');

  @override
  void initState() {
    super.initState();

    if (widget.isOwner) {
      _seedProductsIfEmpty();
    }
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _seedProductsIfEmpty() async {
    try {
      final existing = await productsRef.limit(1).get();

      if (existing.docs.isNotEmpty) return;

      final initialProducts = [
        {
          'name': 'இன்லைன் டிரிப் பைப் 16mm',
          'spec': 'Class 2 / 40cm Spacing - 400m Roll',
          'price': 3200.0,
          'stock': 40,
          'imageUrl': '',
        },
        {
          'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm',
          'spec': 'Heavy UV Stabilized Material',
          'price': 2400.0,
          'stock': 55,
          'imageUrl': '',
        },
        {
          'name': 'டர்போ டிரிப்பர்கள் (Drippers)',
          'spec': '4 LPH / 8 LPH Clog Free Emitters',
          'price': 3.50,
          'stock': 1200,
          'imageUrl': '',
        },
        {
          'name': 'மினி ஸ்பிரிங்க்ளர் செட்',
          'spec': 'Set with Stand, Nozzle & Tube',
          'price': 140.0,
          'stock': 85,
          'imageUrl': '',
        },
        {
          'name': 'ரெயின் கன் 1.5 Inch',
          'spec': 'Heavy Brass Gear with 30m Tripod',
          'price': 4500.0,
          'stock': 12,
          'imageUrl': '',
        },
        {
          'name': 'ரெயின் ஹோஸ் 40mm',
          'spec': 'Laser Punched Multi-Hole - 100m Roll',
          'price': 1850.0,
          'stock': 28,
          'imageUrl': '',
        },
      ];

      final batch = db.batch();

      for (final product in initialProducts) {
        batch.set(productsRef.doc(), {
          ...product,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
    } catch (e) {
      _message('தொடக்கப் பொருட்களை சேர்க்க முடியவில்லை: $e');
    }
  }

  Future<void> _sendWhatsApp(String message) async {
    final uri = Uri.parse(
      'https://wa.me/$shopPhone?text=${Uri.encodeComponent(message)}',
    );

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _message('WhatsApp திறக்க முடியவில்லை.');
      }
    } catch (e) {
      _message('WhatsApp திறப்பதில் பிழை ஏற்பட்டது.');
    }
  }

  Future<void> _logout() async {
    if (widget.isOwner) {
      await FirebaseAuth.instance.signOut();
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const AuthScreen(),
      ),
      (_) => false,
    );
  }

  Future<String?> _uploadProductImage(
    String documentId,
    String imagePath,
  ) async {
    final imageRef = storage.ref().child(
      'products/$documentId.jpg',
    );

    await imageRef.putFile(File(imagePath));

    return imageRef.getDownloadURL();
  }

  Widget _image(
    Map<String, dynamic> item, {
    double size = 72,
  }) {
    final url = (item['imageUrl'] ?? '').toString();

    if (url.isEmpty) return _placeholder(size);

    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(size),
    );
  }

  Widget _placeholder(double size) {
    return Container(
      width: size,
      height: size,
      color: Colors.green.shade50,
      child: Icon(
        Icons.water_drop,
        color: shopGreen,
        size: size * 0.5,
      ),
    );
  }  // MAIN APP SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isOwner
              ? 'நிர்வாக பலகை (Owner)'
              : 'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        backgroundColor: shopGreen,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone),
            onPressed: () async {
              final uri = Uri.parse('tel:+$shopPhone');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: widget.isOwner
          ? IndexedStack(
              index: tabIdx,
              children: [
                _buildProductsTab(),
                _buildStockTab(),
                _buildLedgerTab(),
                _buildOrdersTab(),
              ],
            )
          : _buildProductsTab(),
      bottomNavigationBar: widget.isOwner
          ? BottomNavigationBar(
              currentIndex: tabIdx,
              onTap: (index) {
                setState(() {
                  tabIdx = index;
                });
              },
              selectedItemColor: shopGreen,
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.store),
                  label: 'பொருட்கள்',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2),
                  label: 'இருப்பு',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet),
                  label: 'வரவு-செலவு',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart),
                  label: 'ஆர்டர்கள்',
                ),
              ],
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(13),
                    ),
                    icon: const Icon(Icons.chat),
                    label: const Text(
                      'வாட்ஸ்அப்பில் தொடர்புகொள்ள',
                    ),
                    onPressed: () => _sendWhatsApp(
                      'வணக்கம் சிவராஜ் அக்ரோ,\n'
                      'பெயர்: ${widget.userName}\n'
                      'போன்: ${widget.userPhone}\n'
                      'பாசன உபகரணங்கள் பற்றி தகவல் தேவை.',
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  // PROFILE CARD
  Widget _profileCard() {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE8F5E9),
          child: Icon(
            Icons.person,
            color: shopGreen,
          ),
        ),
        title: Text(
          widget.userName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${widget.isOwner ? 'கடை நிர்வாகி (Salem)' : 'விவசாயி (${widget.userPhone})'}\n'
          'கொங்கணாபுரம் & வைகுந்தம்',
        ),
      ),
    );
  }

  // PRODUCTS TAB
  Widget _buildProductsTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: productsRef.orderBy('name').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'தரவைப் பெறுவதில் பிழை: ${snapshot.error}',
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final docs = snapshot.data!.docs;

        return ListView(
          padding: const EdgeInsets.all(10),
          children: <Widget>[
            _profileCard(),
            if (widget.isOwner)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton.icon(
                  onPressed: () => _showProductDialog(),
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('புதிய பொருள் சேர்க்க'),
                ),
              ),
            if (docs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('பொருட்கள் இன்னும் சேர்க்கப்படவில்லை'),
                ),
              ),
            ...docs.map<Widget>(
              (doc) => _productCard(doc.id, doc.data()),
            ),
          ],
        );
      },
    );
  }

  // PRODUCT CARD
  Widget _productCard(
    String id,
    Map<String, dynamic> item,
  ) {
    final stock = (item['stock'] as num?)?.toInt() ?? 0;
    final price = (item['price'] as num?)?.toDouble() ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _image(item),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (item['name'] ?? '').toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    (item['spec'] ?? '').toString(),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: shopGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'இருப்பு: $stock',
                    style: TextStyle(
                      color: stock <= 10 ? Colors.red : Colors.black54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isOwner)
              IconButton(
                icon: const Icon(
                  Icons.edit,
                  color: Colors.blue,
                ),
                onPressed: () => _showProductDialog(
                  documentId: id,
                  product: item,
                ),
              )
            else
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart,
                  color: shopGreen,
                ),
                onPressed: () => _orderProduct(item),
              ),
          ],
        ),
      ),
    );
  }  // CUSTOMER ORDER
  Future<void> _orderProduct(Map<String, dynamic> item) async {
    final quantityController = TextEditingController(text: '1');
    final addressController = TextEditingController();

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('ஆர்டர் விவரங்கள்'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item['name'] ?? ''),
                Text('விலை: ₹${item['price']}'),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'தேவையான அளவு',
                  ),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'முகவரி',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('ரத்து'),
              ),
              ElevatedButton(
                onPressed: () {
                  final quantity =
                      int.tryParse(quantityController.text.trim()) ?? 0;

                  if (quantity <= 0 ||
                      addressController.text.trim().isEmpty) {
                    _message('அளவு மற்றும் முகவரியை உள்ளிடவும்');
                    return;
                  }

                  final price =
                      (item['price'] as num?)?.toDouble() ?? 0;

                  final total = price * quantity;

                  final message = '''
வணக்கம் SIVARAJ AGRO TRADERS,

வாடிக்கையாளர்: ${widget.userName}
தொலைபேசி: ${widget.userPhone}
முகவரி: ${addressController.text.trim()}

பொருள்: ${item['name']}
அளவு: $quantity
ஒரு பொருள் விலை: ₹$price
மொத்தம்: ₹$total

தயவுசெய்து ஆர்டரை உறுதி செய்யவும்.
''';

                  Navigator.pop(dialogContext);
                  _sendWhatsApp(message);
                },
                child: const Text('WhatsApp மூலம் ஆர்டர்'),
              ),
            ],
          );
        },
      );
    } finally {
      quantityController.dispose();
      addressController.dispose();
    }
  }

  // STOCK TAB
  Widget _buildStockTab() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: productsRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('இருப்பு விவரங்களைப் பெற முடியவில்லை'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final docs = snapshot.data!.docs;

        return ListView(
          padding: const EdgeInsets.all(12),
          children: docs.map<Widget>((doc) {
            final item = doc.data();
            final stock = (item['stock'] as num?)?.toInt() ?? 0;

            return Card(
              child: ListTile(
                title: Text(item['name'] ?? ''),
                subtitle: Text('இருப்பு: $stock'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () async {
                        if (!widget.isOwner || stock <= 0) return;

                        try {
                          await productsRef.doc(doc.id).update({
                            'stock': stock - 1,
                          });
                        } catch (e) {
                          _message('இருப்பை மாற்ற முடியவில்லை: $e');
                        }
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    IconButton(
                      onPressed: () async {
                        if (!widget.isOwner) return;

                        try {
                          await productsRef.doc(doc.id).update({
                            'stock': stock + 1,
                          });
                        } catch (e) {
                          _message('இருப்பை மாற்ற முடியவில்லை: $e');
                        }
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // LEDGER TAB
  Widget _buildLedgerTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'வரவு - செலவு கணக்கு',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _showTransactionDialog,
          icon: const Icon(Icons.add),
          label: const Text('புதிய பதிவு சேர்க்க'),
        ),
        const SizedBox(height: 12),
        ...transactions.map(
          (transaction) => Card(
            child: ListTile(
              leading: Icon(
                transaction['type'] == 'வரவு'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: transaction['type'] == 'வரவு'
                    ? Colors.green
                    : Colors.red,
              ),
              title: Text(transaction['title'] ?? ''),
              subtitle: Text(transaction['type'] ?? ''),
              trailing: Text('₹${transaction['amount']}'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'குறிப்பு: Ledger பதிவுகள் தற்போது இந்தச் சாதனத்தில் தற்காலிகமாக மட்டுமே இருக்கும். Firebase சேமிப்பு இன்னும் இணைக்கப்படவில்லை.',
          style: TextStyle(color: Colors.red),
        ),
      ],
    );
  }

  // ADD LEDGER ENTRY
  Future<void> _showTransactionDialog() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String type = 'வரவு';

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('புதிய வரவு / செலவு'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'விவரம்',
                      ),
                    ),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'தொகை',
                      ),
                    ),
                    DropdownButton<String>(
                      value: type,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(
                          value: 'வரவு',
                          child: Text('வரவு'),
                        ),
                        DropdownMenuItem(
                          value: 'செலவு',
                          child: Text('செலவு'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => type = value);
                        }
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('ரத்து'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final amount =
                          double.tryParse(amountController.text.trim());

                      if (titleController.text.trim().isEmpty ||
                          amount == null ||
                          amount <= 0) {
                        _message('சரியான விவரங்களை உள்ளிடவும்');
                        return;
                      }

                      setState(() {
                        transactions.insert(0, {
                          'title': titleController.text.trim(),
                          'amount': amount,
                          'type': type,
                        });
                      });

                      Navigator.pop(dialogContext);
                    },
                    child: const Text('சேமிக்க'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      titleController.dispose();
      amountController.dispose();
    }
  }  // ORDERS TAB
  Widget _buildOrdersTab() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'வாடிக்கையாளர் ஆர்டர்கள் WhatsApp மூலம் அனுப்பப்படும்.\n\n'
          'Firebase ஆர்டர் சேமிப்பு வசதி இன்னும் இணைக்கப்படவில்லை.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  // ADD / EDIT / DELETE PRODUCT
  Future<void> _showProductDialog({
    String? documentId,
    Map<String, dynamic>? product,
  }) async {
    final oldData = product ?? {};

    final nameController = TextEditingController(
      text: oldData['name'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: oldData['spec'] ?? '',
    );

    final priceController = TextEditingController(
      text: (oldData['price'] ?? '').toString(),
    );

    final stockController = TextEditingController(
      text: (oldData['stock'] ?? 0).toString(),
    );

    String? selectedImagePath;
    bool saving = false;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: Text(
                  documentId == null
                      ? 'புதிய பொருள் சேர்க்க'
                      : 'பொருளை மாற்ற',
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'பொருளின் பெயர்',
                        ),
                      ),
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'விளக்கம்',
                        ),
                        maxLines: 2,
                      ),
                      TextField(
                        controller: priceController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'விலை (₹)',
                        ),
                      ),
                      TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'இருப்பு',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final result =
                              await FilePicker.platform.pickFiles(
                            type: FileType.image,
                          );

                          if (result != null &&
                              result.files.single.path != null) {
                            setDialogState(() {
                              selectedImagePath =
                                  result.files.single.path;
                            });
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: const Text('படத்தைத் தேர்வு செய்யவும்'),
                      ),
                      if (selectedImagePath != null)
                        const Text('புதிய படம் தேர்வு செய்யப்பட்டது'),
                      if (oldData['imageUrl'] != null &&
                          selectedImagePath == null)
                        const Text('தற்போதைய படம் பயன்படுத்தப்படும்'),
                    ],
                  ),
                ),
                actions: [
                  if (documentId != null)
                    TextButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final confirm = await showDialog<bool>(
                                context: dialogContext,
                                builder: (confirmContext) => AlertDialog(
                                  title: const Text('பொருளை நீக்கவா?'),
                                  content: const Text(
                                    'இந்தப் பொருளை நிரந்தரமாக நீக்க விரும்புகிறீர்களா?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(
                                        confirmContext,
                                        false,
                                      ),
                                      child: const Text('வேண்டாம்'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(
                                        confirmContext,
                                        true,
                                      ),
                                      child: const Text('நீக்கவும்'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                try {
                                  await productsRef
                                      .doc(documentId)
                                      .delete();

                                  if (dialogContext.mounted) {
                                    Navigator.pop(dialogContext);
                                  }

                                  _message('பொருள் நீக்கப்பட்டது');
                                } catch (e) {
                                  _message('நீக்க முடியவில்லை: $e');
                                }
                              }
                            },
                      child: const Text(
                        'நீக்கவும்',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text('ரத்து'),
                  ),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            final name = nameController.text.trim();
                            final description =
                                descriptionController.text.trim();

                            final price = double.tryParse(
                              priceController.text.trim(),
                            );

                            final stock = int.tryParse(
                              stockController.text.trim(),
                            );

                            if (name.isEmpty ||
                                price == null ||
                                price < 0 ||
                                stock == null ||
                                stock < 0) {
                              _message(
                                'சரியான பொருள் விவரங்களை உள்ளிடவும்',
                              );
                              return;
                            }

                            setDialogState(() => saving = true);

                            try {
                              final docRef = documentId == null
                                  ? productsRef.doc()
                                  : productsRef.doc(documentId);

                              String imageUrl =
                                  (oldData['imageUrl'] ?? '').toString();

                                                            if (selectedImagePath != null) {
                                imageUrl = await _uploadProductImage(
                                  docRef.id,
                                  selectedImagePath!,
                                );
                              }

                              await docRef.set({
                                'name': name,
                                'spec': description,
                                'price': price,
                                'stock': stock,
                                'imageUrl': imageUrl,
                                'updatedAt': FieldValue.serverTimestamp(),
                              }, SetOptions(merge: true));

                              if (dialogContext.mounted) {
                                Navigator.pop(dialogContext);
                              }

                              _message('பொருள் வெற்றிகரமாக சேமிக்கப்பட்டது');
                            } catch (e) {
                              _message('சேமிக்க முடியவில்லை: $e');
                            } finally {
                              if (dialogContext.mounted) {
                                setDialogState(() => saving = false);
                              }
                            }
                          },
                    child: saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('சேமிக்க'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
      stockController.dispose();
    }
  }
}
