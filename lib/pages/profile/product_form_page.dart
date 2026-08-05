import 'dart:io';

import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/services/product_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProductFormPage extends StatefulWidget {
  final ProductModel? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  bool _isPopular = false;
  bool _isAvailable = true;
  double _rating = 4.8;

  File? _pickedImage;
  bool _isSaving = false;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();

    final p = widget.product;

    _nameController = TextEditingController(text: p?.name ?? "");
    _categoryController = TextEditingController(text: p?.category ?? "");
    _descriptionController = TextEditingController(text: p?.description ?? "");
    _priceController = TextEditingController(
      text: p != null ? p.price.toStringAsFixed(0) : "",
    );

    _isPopular = p?.isPopular ?? false;
    _isAvailable = p?.isAvailable ?? true;
    _rating = p?.rating ?? 4.8;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isEditMode && _pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih gambar produk dulu")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final price = int.parse(_priceController.text.trim());

      if (_isEditMode) {
        await ProductService.instance.updateProduct(
          id: widget.product!.id,
          name: _nameController.text.trim(),
          category: _categoryController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          image: _pickedImage,
          isPopular: _isPopular,
          isAvailable: _isAvailable,
          rating: _rating,
          currentImageUrl: widget.product!.imageUrl,
        );
      } else {
        await ProductService.instance.addProduct(
          name: _nameController.text.trim(),
          category: _categoryController.text.trim(),
          description: _descriptionController.text.trim(),
          price: price,
          image: _pickedImage!,
          isPopular: _isPopular,
          isAvailable: _isAvailable,
          rating: _rating,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode ? "Produk berhasil diupdate" : "Produk berhasil ditambahkan",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan: $e")),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          centerTitle: true,
          title: Text(
            _isEditMode ? "Edit Produk" : "Tambah Produk",
            style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: _pickedImage != null
                    ? Image.file(_pickedImage!, fit: BoxFit.cover)
                    : (widget.product?.imageUrl.isNotEmpty == true
                    ? Image.network(
                  widget.product!.imageUrl,
                  fit: BoxFit.cover,
                )
                    : const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 40),
                      SizedBox(height: 8),
                      Text("Tap untuk pilih gambar"),
                    ],
                  ),
                )),
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Produk"),
              validator: (v) => v == null || v.trim().isEmpty ? "Wajib diisi" : null,
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: "Kategori"),
              validator: (v) => v == null || v.trim().isEmpty ? "Wajib diisi" : null,
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Deskripsi"),
              maxLines: 3,
              validator: (v) => v == null || v.trim().isEmpty ? "Wajib diisi" : null,
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Harga (Rp)"),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return "Wajib diisi";
                if (int.tryParse(v.trim()) == null) return "Harus berupa angka";
                return null;
              },
            ),

            const SizedBox(height: 10),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Produk Populer"),
              value: _isPopular,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _isPopular = v),
            ),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Tersedia"),
              value: _isAvailable,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _isAvailable = v),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : Text(
                  _isEditMode ? "Simpan Perubahan" : "Tambah Produk",
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}