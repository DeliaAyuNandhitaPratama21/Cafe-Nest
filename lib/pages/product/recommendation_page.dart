import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/pages/product/product_detail_page.dart';
import 'package:cafenest_app/services/firestore_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/product_card.dart';
import 'package:flutter/material.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("Pilihan Cafe Nest"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<List<ProductModel>>(
          stream: FirestoreService.instance.streamProducts(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            List<ProductModel> products = snapshot.data!;

            products.sort(
              (a, b) => b.totalSold.compareTo(a.totalSold),
            );

            if (products.isEmpty) {
              return const Center(
                child: Text("Belum ada menu."),
              );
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
    );
  }
}