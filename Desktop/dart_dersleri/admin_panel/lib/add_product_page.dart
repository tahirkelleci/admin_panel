import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController aboutController = TextEditingController();
  final TextEditingController calController = TextEditingController();
  final TextEditingController waitTimeController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController scoreController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController imgUrlController = TextEditingController();

  String category = 'Diğer';

  List<TextEditingController> ingredientNameControllers = [TextEditingController()];

  final List<String> categories = [
    'Tavsiye',
    'Favoriler',
    'Kebap',
    'İçecek',
    'Tatlı',
    'Popüler',
    'Diğer',
  ];

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    aboutController.dispose();
    calController.dispose();
    waitTimeController.dispose();
    priceController.dispose();
    scoreController.dispose();
    quantityController.dispose();
    imgUrlController.dispose();

    for (var controller in ingredientNameControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addIngredientField() {
    setState(() {
      ingredientNameControllers.add(TextEditingController());
    });
  }

  void _removeIngredientField(int index) {
    if (ingredientNameControllers.length > 1) {
      setState(() {
        ingredientNameControllers[index].dispose();
        ingredientNameControllers.removeAt(index);
      });
    }
  }

  List<String> _getIngredientsList() {
    return ingredientNameControllers
        .map((controller) => controller.text.trim())
        .where((name) => name.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün Ekle'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Ürün Adı',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Lütfen ürün adı girin' : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                value: category,
                items: categories
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    category = val ?? 'Diğer';
                  });
                },
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Kategori seçin' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: imgUrlController,
                decoration: const InputDecoration(
                  labelText: 'Resim URL',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Kısa Açıklama (desc)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: aboutController,
                decoration: const InputDecoration(
                  labelText: 'Detaylı Açıklama (about)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: calController,
                decoration: const InputDecoration(
                  labelText: 'Kalori (örn: 325 kcal)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: waitTimeController,
                decoration: const InputDecoration(
                  labelText: 'Bekleme Süresi (örn: 50 dakika)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'Fiyat',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: scoreController,
                decoration: const InputDecoration(
                  labelText: 'Puan (1-5)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Başlangıç Miktarı',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Malzemeler',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: _addIngredientField,
                            icon: const Icon(Icons.add, color: Colors.green),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(ingredientNameControllers.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: ingredientNameControllers[index],
                                  decoration: InputDecoration(
                                    labelText: 'Malzeme ${index + 1}',
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              if (ingredientNameControllers.length > 1)
                                IconButton(
                                  onPressed: () => _removeIngredientField(index),
                                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Kaydet', style: TextStyle(fontSize: 16)),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final name = nameController.text.trim();
                    final desc = descController.text.trim();
                    final about = aboutController.text.trim();
                    final cal = calController.text.trim();
                    final waitTime = waitTimeController.text.trim();
                    final imgUrl = imgUrlController.text.trim();
                    final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                    final score = double.tryParse(scoreController.text.trim()) ?? 0.0;
                    final quantity = int.tryParse(quantityController.text.trim()) ?? 0;
                    final ingredients = _getIngredientsList();

                    try {
                      await FirebaseFirestore.instance.collection('foods').add({
                        'name': name,
                        'category': category,
                        'imgUrl': imgUrl,
                        'desc': desc,
                        'about': about,
                        'cal': cal,
                        'waitTime': waitTime,
                        'price': price,
                        'score': score,
                        'quantity': quantity,
                        'ingredients': ingredients,
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ürün başarıyla eklendi'),
                          backgroundColor: Colors.green,
                        ),
                      );

                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Hata oluştu: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
