import 'package:cafenest_app/services/cart_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cafenest_app/pages/product/product_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final cart = CartService.instance;

  final TextEditingController noteController = TextEditingController();

  String paymentMethod = "Cash";
  String deliveryType = "Delivery";
  String _userLocation = "Mencari lokasi...";
  bool _isLoadingLocation = false;

  final int deliveryFee = 5000;
  final int serviceFee = 2000;

  int get total {
    return cart.totalPrice.toInt() +
        (deliveryType == "Delivery" ? deliveryFee : 0) +
        serviceFee;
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
              _isLoadingLocation = false;
            });
          }
        }
      } catch (geocodeError) {
        if (mounted) {
          setState(() {
            _userLocation =
                '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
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

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildProductImage(String url) {
    bool isNetwork = url.startsWith('http://') || url.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        url,
        width: 65,
        height: 65,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 65,
            height: 65,
            color: Colors.grey.shade300,
            child: const Icon(Icons.fastfood),
          );
        },
      );
    }

    return Image.asset(
      url,
      width: 65,
      height: 65,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          width: 65,
          height: 65,
          color: Colors.grey.shade300,
          child: const Icon(Icons.fastfood),
        );
      },
    );
  }

  Widget buildCard({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  Widget paymentOption({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = paymentMethod == value;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() {
          paymentMethod = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.primary, size: 30),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),

            selected
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text(
                      "Dipilih",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.radio_button_unchecked_rounded,
                    color: AppColors.hint,
                    size: 28,
                  ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: AppBar(
          automaticallyImplyLeading: true,
          backgroundColor: AppColors.primary,
          elevation: 0,
          centerTitle: true,

          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          ),

          title: Text(
            "Checkout",
            style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),

      body: cart.items.isEmpty
          ? const Center(
              child: Text(
                "Tidak ada produk untuk checkout",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(top: 12),
              children: [
                sectionTitle("Alamat Pengiriman"),

                buildCard(
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.location_on,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Lokasi Pengiriman",
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),

                            const SizedBox(height: 4),

                            _isLoadingLocation
                                ? Text(
                                    "Mengambil lokasi...",
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  )
                                : Text(
                                    _userLocation,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                          ],
                        ),
                      ),

                      TextButton(
                        onPressed: _getCurrentLocation,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text("Refresh"),
                      ),
                    ],
                  ),
                ),

                buildCard(
                  child: Column(
                    children: [
                      ...List.generate(cart.items.length, (index) {
                        final item = cart.items[index];

                        return Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: _buildProductImage(
                                    item.product.imageUrl,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        NumberFormat.currency(
                                          locale: "id_ID",
                                          symbol: "Rp ",
                                          decimalDigits: 0,
                                        ).format(item.product.price),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                      ),

                                      const SizedBox(height: 8),

                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              setState(() {
                                                cart.decrease(item.product);
                                              });
                                            },
                                            child: const Icon(
                                              Icons.remove_circle_outline,
                                              color: Colors.grey,
                                            ),
                                          ),

                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: Text(
                                              item.quantity.toString(),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),

                                          InkWell(
                                            onTap: () {
                                              setState(() {
                                                cart.increase(item.product);
                                              });
                                            },
                                            child: const Icon(
                                              Icons.add_circle,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Text(
                                  NumberFormat.currency(
                                    locale: "id_ID",
                                    symbol: "Rp ",
                                    decimalDigits: 0,
                                  ).format(item.subtotal),
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),

                            if (index != cart.items.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1),
                              ),
                          ],
                        );
                      }),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProductPage(),
                              ),
                            );

                            if (mounted) {
                              setState(() {});
                            }
                            setState(() {});
                          },
                          icon: const Icon(Icons.add),
                          label: const Text("Tambah Menu"),
                        ),
                      ),
                    ],
                  ),
                ),

                sectionTitle("Catatan"),

                buildCard(
                  child: TextField(
                    controller: noteController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Tambahkan catatan untuk barista...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                sectionTitle("Pengiriman"),

                buildCard(
                  child: Column(
                    children: [
                      RadioListTile(
                        value: "Delivery",
                        groupValue: deliveryType,
                        activeColor: AppColors.primary,
                        title: const Text("Delivery"),
                        subtitle: const Text("Estimasi 20-30 menit"),
                        onChanged: (value) {
                          setState(() {
                            deliveryType = value.toString();
                          });
                        },
                      ),

                      RadioListTile(
                        value: "Take Away",
                        groupValue: deliveryType,
                        activeColor: AppColors.primary,
                        title: const Text("Take Away"),
                        subtitle: const Text("Ambil sendiri di outlet"),
                        onChanged: (value) {
                          setState(() {
                            deliveryType = value.toString();
                          });
                        },
                      ),
                    ],
                  ),
                ),

                sectionTitle("Metode Pembayaran"),

                buildCard(
                  child: Column(
                    children: [
                      paymentOption(
                        value: "Cash",
                        icon: Icons.payments_outlined,
                        title: "Cash",
                        subtitle: "Bayar saat pesanan diterima",
                      ),

                      paymentOption(
                        value: "QRIS",
                        icon: Icons.qr_code_2,
                        title: "QRIS",
                        subtitle: "Scan QR untuk membayar",
                      ),

                      paymentOption(
                        value: "Transfer",
                        icon: Icons.account_balance,
                        title: "Transfer Bank",
                        subtitle: "Transfer ke Virtual Account",
                      ),
                    ],
                  ),
                ),

                sectionTitle("Ringkasan Pembayaran"),

                buildCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Subtotal"),
                          Text(
                            NumberFormat.currency(
                              locale: "id_ID",
                              symbol: "Rp ",
                              decimalDigits: 0,
                            ).format(cart.totalPrice),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Ongkir"),
                          Text(
                            NumberFormat.currency(
                              locale: "id_ID",
                              symbol: "Rp ",
                              decimalDigits: 0,
                            ).format(
                              deliveryType == "Delivery" ? deliveryFee : 0,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Biaya Layanan"),
                          Text(
                            NumberFormat.currency(
                              locale: "id_ID",
                              symbol: "Rp ",
                              decimalDigits: 0,
                            ).format(serviceFee),
                          ),
                        ],
                      ),

                      const Divider(height: 30),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "TOTAL",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),

                          Text(
                            NumberFormat.currency(
                              locale: "id_ID",
                              symbol: "Rp ",
                              decimalDigits: 0,
                            ).format(total),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 12,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Pembayaran",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),

                  Text(
                    NumberFormat.currency(
                      locale: "id_ID",
                      symbol: "Rp ",
                      decimalDigits: 0,
                    ).format(total),
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (cart.items.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Keranjang masih kosong")),
                      );
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Pembayaran dengan $paymentMethod"),
                      ),
                    );

                    print("Tombol ditekan");

                    Navigator.pushNamed(
                      context,
                      "/payment",
                      arguments: {
                        "deliveryType": deliveryType,
                        "paymentMethod": paymentMethod,
                        "note": noteController.text,
                        "address": _userLocation,
                        "deliveryFee": deliveryType == "Delivery"
                            ? deliveryFee.toDouble()
                            : 0.0,
                        "serviceFee": serviceFee.toDouble(),
                        "subtotal": cart.totalPrice,
                        "total": total.toDouble(),
                      },
                    );
                  },
                  child: const Text(
                    "Bayar Sekarang",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }
}
