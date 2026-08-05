import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/pages/product/product_detail_page.dart';
import 'package:cafenest_app/services/firestore_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:cafenest_app/widgets/floating_cart_bar.dart';

class ProductPage extends StatefulWidget {
  final String initialCategory;

  const ProductPage({super.key, this.initialCategory = "Semua"});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String search = "";
  late String selectedCategory;

  final List<String> categories = [
    "Semua",
    "Coffee",
    "Non Coffee",
    "Food",
    "Dessert",
  ];

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.primary,
          elevation: 0,
          centerTitle: true,

          title: Text(
            "Menu",
            style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: "Cari menu...",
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

                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return ChoiceChip(
                        label: Text(category),
                        selected: selectedCategory == category,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selectedCategory == category
                              ? Colors.white
                              : Colors.black,
                        ),
                      );
                    },
                  ),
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

                      if (selectedCategory != "Semua") {
                        products = products
                            .where((e) => e.category == selectedCategory)
                            .toList();
                      }

                      if (search.isNotEmpty) {
                        products = products
                            .where((e) => e.name.toLowerCase().contains(search))
                            .toList();
                      }

                      if (products.isEmpty) {
                        return const Center(
                          child: Text("Menu tidak ditemukan"),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.only(bottom: 110),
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
                                  builder: (_) => ProductDetailPage(
                                    product: products[index],
                                  ),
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
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(top: false, child: const FloatingCartBar()),
          ),
        ],
      ),
    );
  }
}
