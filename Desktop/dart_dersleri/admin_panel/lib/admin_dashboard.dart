import 'package:flutter/material.dart';
import 'orders_page.dart';
import 'menu_page.dart';  
import 'settings_page.dart';  
class AdminDashboard extends StatelessWidget {
  final List<Map<String, IconData>> pages = [
    {"Siparişlerim": Icons.receipt_long},
    {"Menülerim": Icons.restaurant_menu},
    {"Ayarlar": Icons.settings},
  ];

  AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.blue.shade700;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Restoran Uygulaması"),
        backgroundColor: primaryColor,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
            color: Colors.white,
          ),
        ],
        elevation: 2,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: pages.length,
        itemBuilder: (context, index) {
          String key = pages[index].keys.first;
          IconData icon = pages[index].values.first;

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            shadowColor: primaryColor.withOpacity(0.3),
            child: ListTile(
              onTap: () {
                if (key == "Siparişlerim") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => OrdersPage()),
                  );
                } else if (key == "Menülerim") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MenuPage()),
                  );
                } else if (key == "Ayarlar") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsPage()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$key sayfası henüz eklenmedi')),
                  );
                }
              },
              trailing: Icon(Icons.arrow_forward_ios, size: 18, color: primaryColor),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    key,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[900],
                    ),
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
