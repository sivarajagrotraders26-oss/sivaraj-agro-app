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

// ----------------- லாகின் & OTP திரை -----------------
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('10 இலக்க செல்போன் எண்ணை உள்ளிடவும்')));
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

// ----------------- முதன்மை ஆப் பக்கம் -----------------
class StorePage extends StatefulWidget {
  final String userName, userPhone;
  final bool isOwner;
  const StorePage({super.key, required this.userName, required this.userPhone, required this.isOwner});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final String phone = "917010061548";

  final products = [
    {'name': 'இன்லைன் டிரிப் பைப் 16mm', 'spec': 'Class 2 / 40cm Spacing - 400m Roll', 'price': '₹3,200'},
    {'name': 'ஆன்லைன் லேட்ரல் பைப் 16mm', 'spec': 'Heavy UV Stabilized Material', 'price': '₹2,400'},
    {'name': 'டர்போ டிரிப்பர்கள் (Drippers)', 'spec': '4 LPH / 8 LPH Clog Free Emitters', 'price': '₹3.50 / Pc'},
    {'name': 'மினி ஸ்பிரிங்க்ளர் செட்', 'spec': 'Set with Stand, Nozzle & Tube', 'price': '₹140 / Set'},
    {'name': 'மைக்ரோ ஸ்பிரிங்க்ளர்', 'spec': '360 Degree Spray for Crops', 'price': '₹45 / Pc'},
    {'name': 'ரெயின் கன் 1.5 Inch', 'spec': 'Heavy Brass Gear with 30m Tripod', 'price': '₹4,500'},
    {'name': 'ரெயின் ஹோஸ் 40mm', 'spec': 'Laser Punched Multi-Hole - 100m Roll', 'price': '₹1,850'},
    {'name': 'ஸ்கிரீன் ஃபில்டர் 2 Inch', 'spec': '120 Mesh Heavy Duty Sand Filter', 'price': '₹1,950'},
    {'name': 'டிஸ்க் ஃபில்டர் 2.5 Inch', 'spec': 'High Volume Algae Cleaning Filter', 'price': '₹2,800'},
    {'name': 'வென்சுரி இன்ஜெக்டர்', 'spec': '2 Inch Suction Manifold Assembly', 'price': '₹1,200'},
  ];

  void _sendWA(String text) async {
    final u = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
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
      body: ListView(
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
          const SizedBox(height: 10),
          for (var item in products)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.water_drop, color: Color(0xFF1B5E20)),
                ),
                title: Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('${item['spec'] ?? ''}\nவிலை: ${item['price'] ?? ''}'),
                trailing: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                  icon: const Icon(Icons.chat, color: Colors.white, size: 16),
                  label: const Text('ஆர்டர்', style: TextStyle(color: Colors.white, fontSize: 12)),
                  onPressed: () => _sendWA("வணக்கம் சிவராஜ் அக்ரோ, வாடிக்கையாளர்: ${widget.userName} (${widget.userPhone}). ஆர்டர்: ${item['name']} விலை: ${item['price']}"),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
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
}
