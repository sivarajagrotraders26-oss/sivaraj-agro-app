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

    // சோதனை OTP மட்டுமே. SMS அனுப்பப்படாது.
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
          'குறிப்பு: உண்மையான SMS அனுப்பப்படவில்லை.',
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
        throw Exception('இந்தக் கணக்கிற்கு நிர்வாகி அனுமதி இல்லை.');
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
}class _StorePageState extends State<StorePage> {
  int tabIdx = 0;

  final db = FirebaseFirestore.instance;
  final storage = FirebaseStorage.instance;

  final List<Map<String, dynamic>> transactions = [
    {
      'title': 'கொங்கணாபுரம் விவசாயி சொட்டு நீர் விற்பனை',
      'amount': 12500,
      'type': 'வரவு',
    },
    {
      'title': 'கோத்தாரி பைப் கொள்முதல்',
      'amount': 28000,
      'type': 'செலவு',
    },
    {
      'title': 'மினி ஸ்பிரிங்க்ளர் விற்பனை',
      'amount': 4200,
      'type': 'வரவு',
    },
  ];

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

  // ஆரம்பப் பொருட்களை Firebase-ல் சேர்த்தல்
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
          'imageUrl':
              'https://images.unsplash.com/photo-1592417817098-8f3d6eb228cc?w=400&q=60',
        },
        {
          'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm',
          'spec': 'Heavy UV Stabilized Material',
          'price': 2400.0,
          'stock': 55,
          'imageUrl':
              'https://images.unsplash.com/photo-1589923188900-85dae523342b?w  // CUSTOMER ORDER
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
                Text(
                  'விலை: ₹${item['price']}',
                ),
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
          children: docs.map((doc) {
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
                        if (!widget.isOwner) return;

                        try {
                          await productsRef.doc(doc.id).update({
                            'stock': stock > 0 ? stock - 1 : 0,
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
