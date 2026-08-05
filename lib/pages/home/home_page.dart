import 'dart:async';
import 'package:cafenest_app/models/product_model.dart';
import 'package:cafenest_app/pages/product/product_detail_page.dart';
import 'package:cafenest_app/pages/product/product_page.dart';
import 'package:cafenest_app/pages/product/recommendation_page.dart';
import 'package:cafenest_app/services/auth_service.dart';
import 'package:cafenest_app/services/firestore_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/custom_textfield.dart';
import 'package:cafenest_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cafenest_app/widgets/floating_cart_bar.dart';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static String? _cachedLocation;

  final user = AuthService.instance.currentUser;

  final TextEditingController searchController = TextEditingController();

  String searchQuery = "";

  final PageController _pageController = PageController();

  final ValueNotifier<int> currentBanner = ValueNotifier<int>(0);

  int currentIndex = 0;

  late final Stream<List<ProductModel>> _productsStream;

  String _userLocation = 'Mencari lokasi...';
  bool _isLoadingLocation = false;

  Widget sectionTitle(String title, {String? action, VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (action != null)
          TextButton(
            onPressed: onTap,
            child: Text(
              action,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget categoryItem(IconData icon, String title) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => ProductPage(initialCategory: title),
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
          ),
        );
      },
      child: Column(
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.primary, size: 32),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCard(String title, String subtitle, Color color, String image) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset(image, fit: BoxFit.cover)),

            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.primary.withOpacity(0.72),
                      AppColors.primary.withOpacity(0.20),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    subtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: 140,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: color,
                        minimumSize: const Size(140, 45),
                      ),
                      child: const Text("Order"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _productsStream = FirestoreService.instance.streamProducts();

    if (_cachedLocation != null) {
      _userLocation = _cachedLocation!;
      _isLoadingLocation = false;
    } else {
      _getCurrentLocation();
    }

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_pageController.hasClients) return;

      int next = currentBanner.value + 1;
      if (next == 3) next = 0;

      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });

    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;

      if (page != currentBanner.value) {
        currentBanner.value = page;
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoadingLocation = true;
    });

    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _userLocation = 'GPS HP belum dinyalakan';
            _isLoadingLocation = false;
          });
        }
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            setState(() {
              _userLocation = 'Izin lokasi ditolak';
              _isLoadingLocation = false;
            });
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _userLocation = 'Izin lokasi diblokir permanen';
            _isLoadingLocation = false;
          });
        }
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          String street = place.street ?? '';
          String locality = place.locality ?? '';

          String address = '$street, $locality'.replaceAll(
            RegExp(r'^, |,$'),
            '',
          );

          if (mounted) {
            setState(() {
              _userLocation = address.isNotEmpty ? address : 'Lokasi ditemukan';
              _cachedLocation = _userLocation;
              _isLoadingLocation = false;
            });
          }
        }
      } catch (geocodeError) {
        if (mounted) {
          setState(() {
            _userLocation =
                '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
            _cachedLocation = _userLocation;
            _isLoadingLocation = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userLocation = 'Gagal memuat lokasi';
          _isLoadingLocation = false;
        });
      }
    }
  }

  @override
  void dispose() {
    currentBanner.dispose();
    _timer?.cancel();
    _pageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              await _getCurrentLocation();
              setState(() {});
            },
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    MediaQuery.of(context).padding.top + 20,
                    20,
                    25,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              color: AppColors.primary,
                              size: 30,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Halo, ${user?.displayName ?? "Guest"}",
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: Colors.white),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "Mau ngopi apa hari ini? ☕",
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      CustomTextField(
                        hint: "Cari menu favoritmu...",
                        controller: searchController,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: const Icon(Icons.tune),
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SLIDER BANNER
                      SizedBox(
                        height: 190,
                        child: PageView(
                          controller: _pageController,
                          children: [
                            _promoCard(
                              "Diskon 30%",
                              "Semua Coffee",
                              AppColors.primary,
                              "assets/images/banner1.png",
                            ),

                            _promoCard(
                              "Buy 1 Get 1",
                              "Weekend Only",
                              AppColors.primary,
                              "assets/images/banner2.png",
                            ),

                            _promoCard(
                              "Gratis Dessert",
                              "Min. Belanja 100K",
                              AppColors.primary,
                              "assets/images/banner3.png",
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      ValueListenableBuilder<int>(
                        valueListenable: currentBanner,
                        builder: (context, banner, _) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              3,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: banner == index ? 18 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: banner == index
                                      ? AppColors.primary
                                      : AppColors.border,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "LOKASI PENGIRIMAN SAAT INI",
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  _isLoadingLocation
                                      ? const SizedBox(
                                          height: 14,
                                          width: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : Text(
                                          _userLocation,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      sectionTitle("Kategori"),

                      const SizedBox(height: 15),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            categoryItem(Icons.grid_view_rounded, "Semua"),
                            const SizedBox(width: 12),
                            categoryItem(Icons.coffee, "Coffee"),
                            const SizedBox(width: 12),
                            categoryItem(Icons.local_cafe, "Non Coffee"),
                            const SizedBox(width: 12),
                            categoryItem(Icons.restaurant, "Food"),
                            const SizedBox(width: 12),
                            categoryItem(Icons.cookie, "Dessert"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      sectionTitle(
                        searchQuery.isEmpty ? "Rekomendasi" : "Hasil Pencarian",
                        action: searchQuery.isEmpty ? "Lihat Semua" : null,
                        onTap: searchQuery.isEmpty
                            ? () {
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        const RecommendationPage(),
                                    transitionDuration: Duration.zero,
                                    reverseTransitionDuration: Duration.zero,
                                  ),
                                );
                              }
                            : null,
                      ),

                      const SizedBox(height: 15),

                      StreamBuilder<List<ProductModel>>(
                        stream: _productsStream,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 30),
                              child: Center(child: Text("Belum ada menu.")),
                            );
                          }

                          final allProducts = snapshot.data!;

                          List<ProductModel> products;

                          // Jika user sedang mencari
                          if (searchQuery.isNotEmpty) {
                            products = allProducts.where((product) {
                              return product.name.toLowerCase().contains(
                                searchQuery.toLowerCase(),
                              );
                            }).toList();
                          }
                          // Jika tidak sedang mencari
                          else {
                            products = allProducts
                                .where((product) => product.isPopular)
                                .toList();

                            if (products.isEmpty) {
                              products = List.from(allProducts);
                            }

                            // Home hanya tampilkan 4 rekomendasi
                            products = products.take(4).toList();
                          }

                          if (products.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 30),
                              child: Center(
                                child: Text(
                                  "Menu tidak ditemukan",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 20),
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
                                onTap: () async {
                                  final imageUrl = products[index].imageUrl;

                                  if (imageUrl.startsWith('http')) {
                                    await precacheImage(
                                      CachedNetworkImageProvider(imageUrl),
                                      context,
                                    );
                                  }

                                  if (!context.mounted) return;

                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (_, __, ___) =>
                                          ProductDetailPage(
                                            product: products[index],
                                          ),
                                      transitionDuration: Duration.zero,
                                      reverseTransitionDuration: Duration.zero,
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
