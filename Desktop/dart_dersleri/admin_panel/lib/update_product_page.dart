import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UpdateProductPage extends StatefulWidget {
  final DocumentSnapshot foodDoc;

  const UpdateProductPage({super.key, required this.foodDoc});

  @override
  State<UpdateProductPage> createState() => _UpdateProductPageState();
}

class _UpdateProductPageState extends State<UpdateProductPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _waitTimeController;
  late TextEditingController _imgUrlController;
  late String _category;

  @override
  void initState() {
    super.initState();
    final data = widget.foodDoc.data() as Map<String, dynamic>;

    _nameController = TextEditingController(text: data['name'] ?? '');
    _descController = TextEditingController(text: data['desc'] ?? '');
    _priceController = TextEditingController(text: data['price']?.toString() ?? '');
    _waitTimeController = TextEditingController(text: data['waitTime'] ?? '');
    _imgUrlController = TextEditingController(text: data['imgUrl'] ?? '');
    _category = data['category'] ?? 'Diğer';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _waitTimeController.dispose();
    _imgUrlController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance
          .collection('foods')
          .doc(widget.foodDoc.id)
          .update({
        'name': _nameController.text.trim(),
        'desc': _descController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'waitTime': _waitTimeController.text.trim(),
        'imgUrl': _imgUrlController.text.trim(),
        'category': _category,
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ürünü Güncelle"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Yemek Adı"),
                validator: (value) => value!.isEmpty ? "Bu alan boş olamaz" : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Açıklama"),
                maxLines: 2,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Fiyat"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _waitTimeController,
                decoration: const InputDecoration(labelText: "Hazırlama Süresi"),
              ),
              TextFormField(
                controller: _imgUrlController,
                decoration: const InputDecoration(labelText: "Resim URL"),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                items: [
                  'Tavsiye',
                  'Favoriler',
                  'Kebap',
                  'İçecek',
                  'Tatlı',
                  'Popüler',
                ].map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                onChanged: (val) => setState(() => _category = val!),
                decoration: const InputDecoration(labelText: "Kategori"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateProduct,
                child: const Text("Güncelle"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
