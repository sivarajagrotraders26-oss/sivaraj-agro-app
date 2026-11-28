import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const SivarajAgroApp());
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

class StoreHomeScreen extends StatelessWidget {
  const StoreHomeScreen({super.key});

  final String ownerPhone = "917010061548";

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'சிவராஜ் அக்ரோ டிரேடர்ஸ்',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1B5E20),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone, color: Colors.white),
            onPressed: _callStore,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dealer Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kothari Irrigation Systems',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'அங்கீகரிக்கப்பட்ட விற்பனையாளர்\nகொங்கணாபுரம் & வைகுந்தம்',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'பாசன உபகரணங்கள்',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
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

            // Subsidy Info Box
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
    return Card(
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
    );
  }
}
