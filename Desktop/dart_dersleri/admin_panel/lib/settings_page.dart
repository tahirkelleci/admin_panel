import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'location_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String name = "";
  String label = "";
  String distance = "";
  String logoUrl = "";
  double score = 0.0;
  String waitTime = "";
  String workingHours = "";
  String address = "";

  GeoPoint? konum; // GeoPoint olarak değiştirildi

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchRestaurantData();
  }

  Future<void> fetchRestaurantData() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final collection = FirebaseFirestore.instance.collection('restaurants');
      final snapshot = await collection.limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();

        setState(() {
          name = data['name']?.toString() ?? '';
          label = data['label']?.toString() ?? '';
          distance = data['distance']?.toString() ?? '';
          logoUrl = data['logoUrl']?.toString() ?? '';
          score = (data['score'] is num) ? (data['score'] as num).toDouble() : 0.0;
          waitTime = data['waitTime']?.toString() ?? '';
          workingHours = data['workingHours']?.toString() ?? '';
          address = data['address']?.toString() ?? '';

          konum = data['konum'] is GeoPoint ? data['konum'] as GeoPoint : null;

          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Restoran verisi bulunamadı.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Hata oluştu: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Widget buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    final displayValue = (value.trim().isNotEmpty) ? value : "Bilgi mevcut değil";

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? Colors.grey[700]),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          displayValue,
          style: TextStyle(
            color: displayValue != "Bilgi mevcut değil" ? Colors.grey[700] : Colors.grey[400],
            fontStyle: displayValue == "Bilgi mevcut değil" ? FontStyle.italic : FontStyle.normal,
          ),
        ),
        trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
        onTap: onTap,
      ),
    );
  }

  Widget buildScoreTile() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: const Icon(Icons.star, color: Colors.amber),
        title: const Text("Puan", style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Row(
          children: [
            Text(
              score.toStringAsFixed(1),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            ...List.generate(5, (index) {
              return Icon(
                index < score.floor() ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 16,
              );
            }),
            const SizedBox(width: 4),
            Text(
              '(${score.toStringAsFixed(1)}/5.0)',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLocationTile() {
    final bool hasLocation = konum != null;
    final String locationInfo = hasLocation 
        ? 'Lat: ${konum!.latitude.toStringAsFixed(4)}, Lng: ${konum!.longitude.toStringAsFixed(4)}'
        : 'Haritada görüntüle';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          Icons.my_location, 
          color: hasLocation ? Colors.blue[700] : Colors.blue[700],
        ),
        title: const Text("Konum", style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          locationInfo,
          style: TextStyle(
            color: hasLocation ? Colors.grey[700] : Colors.blue[600],
            fontStyle: hasLocation ? FontStyle.normal : FontStyle.normal,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16), // Her zaman göster
        onTap: () {
          _navigateToLocationPage(); // Her zaman navigate et
        },
      ),
    );
  }

  void _navigateToLocationPage() {
    if (konum != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LocationPage(
            restaurantName: name,
            address: address,
            distance: distance,
            konum: konum!,
          ),
        ),
      );
    } else {
      // Konum yoksa varsayılan bir konum kullan (İstanbul merkez)
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LocationPage(
            restaurantName: name.isNotEmpty ? name : "Bilinmeyen Restoran",
            address: address.isNotEmpty ? address : "Konum bilgisi mevcut değil",
            distance: distance.isNotEmpty ? distance : "Bilinmiyor",
            konum: const GeoPoint(41.0082, 28.9784), // İstanbul koordinatları
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restoran Bilgileri'),
        centerTitle: true,
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchRestaurantData,
            tooltip: 'Yenile',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Restoran bilgileri yükleniyor...'),
                ],
              ),
            )
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red[600], fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: fetchRestaurantData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchRestaurantData,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      children: [
                        // Restoran başlık kartı
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: logoUrl.isNotEmpty && logoUrl.startsWith("http")
                                      ? Image.network(
                                          logoUrl,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return _buildPlaceholderIcon();
                                          },
                                        )
                                      : logoUrl.isNotEmpty
                                          ? Image.asset(
                                              logoUrl,
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return _buildPlaceholderIcon();
                                              },
                                            )
                                          : _buildPlaceholderIcon(),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name.isNotEmpty ? name : "Restoran Adı",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (label.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.blue[100],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              color: Colors.blue[800],
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bilgi kartları
                        buildInfoTile(
                          icon: Icons.location_on,
                          title: "Mesafe",
                          value: distance,
                          iconColor: Colors.green[700],
                        ),

                        buildInfoTile(
                          icon: Icons.home_work,
                          title: "Adres",
                          value: address,
                          iconColor: Colors.teal[700],
                        ),

                        buildLocationTile(),

                        buildInfoTile(
                          icon: Icons.access_time,
                          title: "Tahmini Bekleme Süresi",
                          value: waitTime,
                          iconColor: Colors.orange[700],
                        ),

                        buildInfoTile(
                          icon: Icons.schedule,
                          title: "Çalışma Saatleri",
                          value: workingHours,
                          iconColor: Colors.purple[700],
                        ),

                        buildScoreTile(),

                        const SizedBox(height: 16),

                        // Konum sayfasına git butonu
                        ElevatedButton.icon(
                          onPressed: _navigateToLocationPage,
                          icon: const Icon(Icons.map),
                          label: const Text('Konumu Haritada Görüntüle'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return CircleAvatar(
      radius: 30,
      backgroundColor: Colors.grey[300],
      child: Icon(Icons.restaurant, color: Colors.grey[600], size: 30),
    );
  }
}