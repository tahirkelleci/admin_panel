import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LocationPage extends StatefulWidget {
  final String restaurantName;
  final String address;
  final String distance;
  final GeoPoint konum; // GeoPoint olarak değiştirildi

  const LocationPage({
    super.key,
    required this.restaurantName,
    required this.address,
    required this.distance,
    required this.konum,
  });

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  bool _showInteractiveMap = false;

  // GeoPoint'ten latitude ve longitude alma
  double get latitude => widget.konum.latitude;
  double get longitude => widget.konum.longitude;

  @override
  Widget build(BuildContext context) {
    bool hasValidCoordinates = latitude != 0.0 && longitude != 0.0;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konum'),
        centerTitle: true,
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          if (hasValidCoordinates)
            IconButton(
              icon: Icon(_showInteractiveMap ? Icons.info : Icons.map),
              onPressed: () {
                setState(() {
                  _showInteractiveMap = !_showInteractiveMap;
                });
              },
              tooltip: _showInteractiveMap ? 'Bilgileri Göster' : 'İnteraktif Harita',
            ),
          IconButton(
            icon: const Icon(Icons.directions),
            onPressed: () {
              _openInMaps();
            },
            tooltip: 'Yol tarifi al',
          ),
        ],
      ),
      body: Column(
        children: [
          // Restoran bilgileri kartı
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.restaurant, color: Colors.orange[700], size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.restaurantName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.distance.isNotEmpty ? widget.distance : 'Mesafe bilgisi yok',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (widget.address.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.location_on, color: Colors.red[600], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.address,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Koordinat bilgileri (sadece interaktif harita gösterilmiyorsa)
          if (!_showInteractiveMap || !hasValidCoordinates)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: hasValidCoordinates
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Koordinatlar',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.my_location, size: 16),
                              const SizedBox(width: 8),
                              Text('Enlem: ${latitude.toStringAsFixed(6)}'),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.my_location, size: 16),
                              const SizedBox(width: 8),
                              Text('Boylam: ${longitude.toStringAsFixed(6)}'),
                            ],
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange[600],
                            size: 48,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Koordinat Bilgisi Mevcut Değil',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.address.isNotEmpty
                                ? 'Sadece adres bilgisi mevcut'
                                : 'Konum bilgisi bulunamadı',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
              ),
            ),

          const SizedBox(height: 16),

          // Harita alanı
          Expanded(
            child: Card(
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: hasValidCoordinates && _showInteractiveMap
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildInteractiveMap(),
                    )
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            hasValidCoordinates ? Icons.map : Icons.map_outlined,
                            size: 80,
                            color: hasValidCoordinates ? Colors.blue[400] : Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            hasValidCoordinates ? 'Harita Görünümü' : 'Harita Mevcut Değil',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: hasValidCoordinates ? Colors.blue[600] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            hasValidCoordinates
                                ? 'Üst menüdeki harita ikonuna\ntıklayarak interaktif haritayı görün'
                                : 'Konum koordinatları olmadan\nharita gösterilemiyor',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                          ),
                          if (hasValidCoordinates) ...[
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _showInteractiveMap = true;
                                });
                              },
                              icon: const Icon(Icons.map),
                              label: const Text('İnteraktif Haritayı Göster'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),

          // Alt butonlar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: hasValidCoordinates || widget.address.isNotEmpty ? _openInMaps : null,
                    icon: const Icon(Icons.directions),
                    label: Text(hasValidCoordinates ? 'Yol Tarifi' : 'Adres Ara'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasValidCoordinates ? Colors.blue : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _shareLocation(context);
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Bilgileri Paylaş'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // İnteraktif harita widget'ı
  Widget _buildInteractiveMap() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue[100]!,
            Colors.blue[50]!,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Grid pattern arka plan
          CustomPaint(
            painter: GridPainter(),
            size: Size.infinite,
          ),
          
          // Merkez marker ve restoran bilgisi
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated marker
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 800),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: 0.8 + (0.2 * value),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.4 * value),
                              blurRadius: 20 * value,
                              spreadRadius: 5 * value,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                
                // Restoran bilgi kartı
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.restaurantName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (widget.distance.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.distance,
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Koordinat bilgisi (sol alt köşe)
          Positioned(
            left: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.my_location, size: 14, color: Colors.blue[700]),
                      const SizedBox(width: 4),
                      const Text(
                        'Koordinatlar',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lat: ${latitude.toStringAsFixed(4)}',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    'Lng: ${longitude.toStringAsFixed(4)}',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),

          // Zoom kontrolleri (sağ alt)
          Positioned(
            right: 16,
            bottom: 16,
            child: Column(
              children: [
                _buildMapControlButton(Icons.add, 'Yakınlaştır', () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Yakınlaştır (Gerçek harita entegrasyonu gerekli)'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }),
                const SizedBox(height: 4),
                _buildMapControlButton(Icons.remove, 'Uzaklaştır', () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Uzaklaştır (Gerçek harita entegrasyonu gerekli)'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Google Maps'te aç butonu (sağ üst)
          Positioned(
            right: 16,
            top: 16,
            child: _buildMapControlButton(
              Icons.open_in_new, 
              'Google Maps\'te Aç', 
              _openInMaps,
              backgroundColor: Colors.green,
            ),
          ),

          // Merkeze dön butonu (sol üst)
          Positioned(
            left: 16,
            top: 16,
            child: _buildMapControlButton(
              Icons.my_location, 
              'Merkeze Dön', 
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Merkeze odaklandı'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              backgroundColor: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapControlButton(
    IconData icon, 
    String tooltip, 
    VoidCallback onPressed, 
    {Color? backgroundColor}
  ) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon, 
          size: 20, 
          color: backgroundColor != null ? Colors.white : Colors.grey[700],
        ),
        onPressed: onPressed,
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }

  void _openInMaps() async {
    bool hasValidCoordinates = latitude != 0.0 && longitude != 0.0;
    
    String url;
    if (hasValidCoordinates) {
      // Koordinatlarla Google Maps URL'i
      url = 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    } else if (widget.address.isNotEmpty) {
      // Adresle Google Maps URL'i
      final encodedAddress = Uri.encodeComponent(widget.address);
      url = 'https://www.google.com/maps/search/?api=1&query=$encodedAddress';
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harita açmak için konum bilgisi gerekli'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Google Maps açılamadı'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareLocation(BuildContext context) async {
    bool hasValidCoordinates = latitude != 0.0 && longitude != 0.0;
    
    String locationText;
    if (hasValidCoordinates) {
      locationText = '📍 ${widget.restaurantName}\n'
          '📍 ${widget.address}\n'
          '🗺️ Koordinatlar: $latitude, $longitude\n'
          '🔗 Google Maps: https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    } else if (widget.address.isNotEmpty) {
      final encodedAddress = Uri.encodeComponent(widget.address);
      locationText = '📍 ${widget.restaurantName}\n'
          '📍 Adres: ${widget.address}\n'
          '🔗 Google Maps: https://www.google.com/maps/search/?api=1&query=$encodedAddress';
    } else {
      locationText = '📍 ${widget.restaurantName}\n(Konum bilgisi mevcut değil)';
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Konum bilgileri hazırlandı!'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: 'PAYLAŞ',
            textColor: Colors.white,
            onPressed: () {
              // Share paketi kullanılabilir: Share.share(locationText);
              
              // Şimdilik konsola yazdırma
              debugPrint('Paylaşılacak metin: $locationText');
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Metin konsola yazdırıldı (share_plus paketi eklenebilir)'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
        ),
      );
    }
  }
}

// Grid pattern çizici
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.1)
      ..strokeWidth = 0.5;

    const double gridSpacing = 50;

    // Dikey çizgiler
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Yatay çizgiler
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}