import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/pages/product/product_detail_page.dart';
import 'package:cafenest_app/services/firestore_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/product_card.dart';
import 'package:flutter/material.dart';

class CategoryProductsPage extends StatefulWidget {
  final String category;

  const CategoryProductsPage({super.key, required this.category});

  @override
  State<CategoryProductsPage> createState() => _CategoryProductsPageState();
}

class _CategoryProductsPageState extends State<CategoryProductsPage> {
  String search = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: Text(
          widget.category == "Semua" ? "Semua Menu" : widget.category,
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: widget.category == "Semua"
                    ? "Cari menu..."
                    : "Cari ${widget.category}",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  search = value.toLowerCase();
                });
              },
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<List<ProductModel>>(
                stream: FirestoreService.instance.streamProducts(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  List<ProductModel> products = snapshot.data!;

                  if (widget.category != "Semua") {
                    products = products
                        .where((e) => e.category == widget.category)
                        .toList();
                  }

                  if (search.isNotEmpty) {
                    products = products.where((e) {
                      return e.name.toLowerCase().contains(search);
                    }).toList();
                  }

                  if (products.isEmpty) {
                    return const Center(child: Text("Menu tidak ditemukan"));
                  }

                  return GridView.builder(
                    itemCount: products.length,

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          mainAxisExtent: 260,
                        ),

                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: products[index],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailPage(product: products[index]),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
