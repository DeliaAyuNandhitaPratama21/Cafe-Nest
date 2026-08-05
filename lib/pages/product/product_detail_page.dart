import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/services/cart_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cafenest_app/widgets/floating_cart_bar.dart';

class ProductDetailPage extends StatefulWidget {
  final ProductModel product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;

  Widget _buildProductImage(String url) {
    bool isNetwork = url.startsWith('http://') || url.startsWith('https://');

    if (isNetwork) {
      return CachedNetworkImage(
        imageUrl: url,
        width: double.infinity,
        height: 280,
        fit: BoxFit.cover,
        alignment: Alignment.center,

        placeholder: (_, __) => Container(
          width: double.infinity,
          height: 280,
          color: AppColors.primary,
        ),

        errorWidget: (_, __, ___) => Container(
          width: double.infinity,
          height: 280,
          color: Colors.grey.shade300,
          child: const Icon(Icons.broken_image),
        ),
      );
    } else {
      return Image.asset(
        url,
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 250,
            color: Colors.grey.shade300,
            child: const Icon(Icons.fastfood, size: 50, color: Colors.grey),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final total = product.price * quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 15,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: "id_ID",
                        symbol: "Rp ",
                        decimalDigits: 0,
                      ).format(total),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      for (int i = 0; i < quantity; i++) {
                        CartService.instance.addProduct(product);
                      }

                      final action = await showDialog<String>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: const Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green),
                                SizedBox(width: 8),
                                Text("Berhasil"),
                              ],
                            ),
                            content: Text(
                              "$quantity x ${product.name} berhasil ditambahkan ke keranjang.",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context, "shopping");
                                },
                                child: const Text("Lanjut Belanja"),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context, "checkout");
                                },
                                child: const Text("Checkout"),
                              ),
                            ],
                          );
                        },
                      );

                      if (!mounted) return;

                      if (action == "shopping") {
                        Navigator.pop(context);
                      }

                      if (action == "checkout") {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text(
                      "Tambah ke Keranjang",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                    child: SizedBox(
                      height: 340,
                      width: double.infinity,
                      child: _buildProductImage(product.imageUrl),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.black45,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Transform.translate(
                offset: const Offset(0, -25),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 5),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Text(
                            "  •  ",
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            "${product.totalSold} Terjual",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(product.category),
                            avatar: const Icon(
                              Icons.local_cafe,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),

                          if (product.isPopular)
                            const Chip(
                              visualDensity: VisualDensity.compact,
                              backgroundColor: Color(0xfffff3cd),
                              avatar: Icon(
                                Icons.local_fire_department,
                                size: 18,
                                color: Colors.orange,
                              ),
                              label: Text("Best Seller"),
                            ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        "Deskripsi",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        product.description,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 25),

                      Text(
                        "Harga",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      const SizedBox(height: 5),

                      Text(
                        NumberFormat.currency(
                          locale: "id_ID",
                          symbol: "Rp ",
                          decimalDigits: 0,
                        ).format(product.price),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(color: AppColors.primary),
                      ),

                      const SizedBox(height: 25),

                      Text(
                        "Jumlah",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      const SizedBox(height: 10),

                      Container(
                        width: 170,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: () {
                                if (quantity > 1) {
                                  setState(() {
                                    quantity--;
                                  });
                                }
                              },
                              icon: const Icon(Icons.remove_circle_outline),
                            ),

                            Text(
                              quantity.toString(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  quantity++;
                                });
                              },
                              icon: const Icon(Icons.add_circle),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 90),
            ],
          ),
          const Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: FloatingCartBar(),
          ),
        ],
      ),
    );
  }
}
