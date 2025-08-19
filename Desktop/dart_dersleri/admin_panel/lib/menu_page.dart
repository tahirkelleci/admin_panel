import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_product_page.dart';
import 'update_product_page.dart'; // Yeni sayfayı ekleyeceğiz

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  final List<String> categoryOrder = const [
    'Tavsiye',
    'Favoriler',
    'Kebap',
    'İçecek',
    'Tatlı'
  ];

  final Map<String, Color> categoryColors = const {
    'Tavsiye': Colors.orange,
    'Favoriler': Colors.red,
    'Kebap': Colors.brown,
    'İçecek': Colors.blue,
    'Tatlı': Colors.pink,
    'Popüler': Colors.purple,
  };

  final Map<String, IconData> categoryIcons = const {
    'Tavsiye': Icons.recommend,
    'Favoriler': Icons.favorite,
    'Kebap': Icons.restaurant,
    'İçecek': Icons.local_drink,
    'Tatlı': Icons.cake,
    'Popüler': Icons.star,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menülerim"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ürün Ekle',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProductPage()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('foods').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Hata oluştu: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final foodDocs = snapshot.data!.docs;

          if (foodDocs.isEmpty) {
            return const Center(child: Text("Menüde ürün bulunmamaktadır."));
          }

          Map<String, List<QueryDocumentSnapshot>> groupedFoods = {};

          for (var doc in foodDocs) {
            var data = doc.data()! as Map<String, dynamic>;
            String category = data['category']?.toString() ?? 'Diğer';

            if (!groupedFoods.containsKey(category)) {
              groupedFoods[category] = [];
            }
            groupedFoods[category]!.add(doc);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _getTotalItemCount(groupedFoods),
            itemBuilder: (context, index) {
              return _buildItem(context, index, groupedFoods);
            },
          );
        },
      ),
    );
  }

  int _getTotalItemCount(Map<String, List<QueryDocumentSnapshot>> groupedFoods) {
    int count = 0;

    for (String category in categoryOrder) {
      if (groupedFoods.containsKey(category) && groupedFoods[category]!.isNotEmpty) {
        count += 1;
        count += groupedFoods[category]!.length;
      }
    }

    for (String category in groupedFoods.keys) {
      if (!categoryOrder.contains(category) && groupedFoods[category]!.isNotEmpty) {
        count += 1;
        count += groupedFoods[category]!.length;
      }
    }

    return count;
  }

  Widget _buildItem(BuildContext context, int index, Map<String, List<QueryDocumentSnapshot>> groupedFoods) {
    int currentIndex = 0;

    for (String category in categoryOrder) {
      if (groupedFoods.containsKey(category) && groupedFoods[category]!.isNotEmpty) {
        if (currentIndex == index) {
          return _buildCategoryHeader(category);
        }
        currentIndex++;

        for (int i = 0; i < groupedFoods[category]!.length; i++) {
          if (currentIndex == index) {
            return _buildFoodItem(context, groupedFoods[category]![i]);
          }
          currentIndex++;
        }
      }
    }

    for (String category in groupedFoods.keys) {
      if (!categoryOrder.contains(category) && groupedFoods[category]!.isNotEmpty) {
        if (currentIndex == index) {
          return _buildCategoryHeader(category);
        }
        currentIndex++;

        for (int i = 0; i < groupedFoods[category]!.length; i++) {
          if (currentIndex == index) {
            return _buildFoodItem(context, groupedFoods[category]![i]);
          }
          currentIndex++;
        }
      }
    }

    return const SizedBox.shrink();
  }

  Widget _buildCategoryHeader(String category) {
    Color categoryColor = categoryColors[category] ?? Colors.grey;
    IconData categoryIcon = categoryIcons[category] ?? Icons.category;

    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [categoryColor, categoryColor.withOpacity(0.7)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: categoryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(categoryIcon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Text(
            category,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodItem(BuildContext context, QueryDocumentSnapshot doc) {
    var data = doc.data()! as Map<String, dynamic>;

    String name = data['name']?.toString() ?? 'İsimsiz Yemek';
    String imgUrl = data['imgUrl']?.toString() ?? '';
    String desc = data['desc']?.toString() ?? '';
    String waitTime = data['waitTime']?.toString() ?? '';
    double price = 0.0;
    double score = 0.0;

    if (data['price'] != null) {
      if (data['price'] is num) {
        price = data['price'].toDouble();
      } else if (data['price'] is String) {
        price = double.tryParse(data['price']) ?? 0.0;
      }
    }

    if (data['score'] != null) {
      if (data['score'] is num) {
        score = data['score'].toDouble();
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UpdateProductPage(foodDoc: doc),
                
            ),
          );
        },
        contentPadding: const EdgeInsets.all(12),
        leading: _buildImage(imgUrl),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            if (data['isFavorite'] == true)
              const Icon(Icons.favorite, color: Colors.red, size: 16),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (desc.isNotEmpty)
              Text(
                desc,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  price > 0 ? '${price.toStringAsFixed(0)} ₺' : 'Fiyat belirtilmemiş',
                  style: TextStyle(
                    color: price > 0 ? Colors.green[700] : Colors.grey[600],
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                if (score > 0) ...[
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  Text(score.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 8),
                ],
                if (waitTime.isNotEmpty)
                  Text(
                    waitTime,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          tooltip: 'Sil',
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Ürünü Sil'),
                content: Text('“$name” adlı ürünü silmek istiyor musunuz?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('İptal'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Sil', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );

            if (confirmed == true) {
              await FirebaseFirestore.instance.collection('foods').doc(doc.id).delete();
            }
          },
        ),
      ),
    );
  }

  Widget _buildImage(String imgUrl) {
    if (imgUrl.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.fastfood, size: 30, color: Colors.grey),
      );
    }

    if (imgUrl.startsWith('http://') || imgUrl.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imgUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fastfood, size: 30, color: Colors.grey),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          },
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          imgUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.fastfood, size: 30, color: Colors.grey),
            );
          },
        ),
      );
    }
  }
}
