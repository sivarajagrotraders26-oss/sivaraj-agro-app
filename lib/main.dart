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
  bool isIncome; // true: வரவு, false: செலவு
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
                    const Text('Kothari Irrigation Systems - விற்பனை & இருப்பு மேலாண்மை', style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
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
                      TextField(
                        controller: pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.lock),
                          labelText: 'நிர்வாக PIN எண்',
                          border: OutlineInputBorder
