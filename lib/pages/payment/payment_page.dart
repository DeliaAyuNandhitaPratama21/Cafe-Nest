import 'dart:io';
import 'package:cafenest_app/services/cart_service.dart';
import 'package:cafenest_app/services/order_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cafenest_app/models/cart_model.dart';
import 'package:cafenest_app/pages/main/main_page.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool paymentSuccess = false;

  Map<String, dynamic>? args;

  String selectedBank = "BCA Virtual Account";
  File? _proofImage;
  bool _isLoading = false;

  final List<Map<String, String>> vaList = [
    {"name": "BCA Virtual Account", "number": "8801234567890"},
    {"name": "Mandiri Virtual Account", "number": "8901234567890"},
    {"name": "BNI Virtual Account", "number": "8811234567890"},
  ];

  final List<Map<String, String>> ewalletList = [
    {"name": "GoPay", "number": "081234567890"},
    {"name": "OVO", "number": "081234567890"},
    {"name": "ShopeePay", "number": "081234567890"},
  ];

  String get currentPaymentNumber {
    switch (selectedBank) {
      case "BCA Virtual Account":
        return "8801234567890";
      case "Mandiri Virtual Account":
        return "8901234567890";
      case "BNI Virtual Account":
        return "8811234567890";
      case "GoPay":
        return "081234567890";
      case "OVO":
        return "081234567890";
      case "ShopeePay":
        return "081234567890";
      default:
        return "";
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _proofImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    args ??=
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final total = args?["total"] ?? cart.totalPrice;

    final paymentMethod = args?["paymentMethod"] ?? "Cash";

    final deliveryType = args?["deliveryType"] ?? "Delivery";

    final note = args?["note"] ?? "";

    final address = args?["address"] ?? "Alamat tidak tersedia";

    switch (paymentMethod) {
      case "Transfer":
        selectedBank = "BCA Virtual Account";
        break;

      case "QRIS":
        selectedBank = "QRIS";
        break;

      case "Cash":
        selectedBank = "Tunai";
        break;
    }

    return Scaffold(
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
            paymentSuccess ? "Invoice Pembayaran" : "Konfirmasi Pembayaran",
            style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      child: paymentSuccess
                          ? _buildStep3InvoiceSuccess(
                              cart,
                              total,
                              address,
                              paymentMethod,
                            )
                          : _buildStep2UploadProof(
                              cart,
                              total,
                              address,
                              deliveryType,
                              note,
                              paymentMethod,
                            ),
                    ),
                  ),
                ],
              ),
            ),

      bottomNavigationBar: paymentSuccess
          ? null
          : _buildBottomButton(
              cart,
              total,
              address,
              deliveryType,
              note,
              paymentMethod,
            ),
    );
  }

  Widget _buildStep2UploadProof(
    CartService cart,
    double total,
    String address,
    String deliveryType,
    String note,
    String paymentMethod,
  ) {
    return Column(
      children: [
        if (paymentMethod == "Transfer") _buildTransferCard(total),

        if (paymentMethod == "QRIS") _buildQrisCard(total),

        if (paymentMethod == "Cash") _buildCashCard(total),

        const SizedBox(height: 8),

        if (paymentMethod != "Cash")
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Upload Bukti Transfer",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Unggah screenshot bukti transfer kamu di sini.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.5),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: _proofImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _proofImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 42,
                                  color: AppColors.primary,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  "Pilih dari Galeri",
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTransferCard(double total) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              selectedBank,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  currentPaymentNumber,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: AppColors.primary,
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.grey),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: currentPaymentNumber),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Nomor berhasil disalin!")),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              NumberFormat.currency(
                locale: "id_ID",
                symbol: "Rp ",
                decimalDigits: 0,
              ).format(total),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrisCard(double total) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "QRIS",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.qr_code_2, size: 120),
            const SizedBox(height: 20),
            Text(
              NumberFormat.currency(
                locale: "id_ID",
                symbol: "Rp ",
                decimalDigits: 0,
              ).format(total),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashCard(double total) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.payments, size: 60),
            const SizedBox(height: 15),
            const Text(
              "Pembayaran Tunai",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Silakan bayar kepada kasir saat pesanan diterima.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              NumberFormat.currency(
                locale: "id_ID",
                symbol: "Rp ",
                decimalDigits: 0,
              ).format(total),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(
    CartService cart,
    double total,
    String address,
    String deliveryType,
    String note,
    String paymentMethod,
  ) {
    return SafeArea(
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () async {
              if (paymentMethod != "Cash" && _proofImage == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Harap upload bukti transfer terlebih dahulu!",
                    ),
                  ),
                );
                return;
              }

              setState(() {
                _isLoading = true;
              });

              try {
                await OrderService.instance.createOrder(
                  items: List<CartModel>.from(cart.items),
                  totalPrice: total,
                  paymentMethod: paymentMethod,
                  address: address,
                  deliveryType: deliveryType,
                  note: note,
                );

                cart.clearCart();

                setState(() {
                  _isLoading = false;
                  paymentSuccess = true;
                });
              } catch (e) {
                setState(() {
                  _isLoading = false;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Terjadi kesalahan: $e")),
                );
              }
            },
            child: Text(
              paymentMethod == "Cash"
                  ? "Konfirmasi Pesanan"
                  : "Konfirmasi Pembayaran",
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep3InvoiceSuccess(
    CartService cart,
    double total,
    String address,
    String paymentMethod,
  ) {
    return Column(
      children: [
        const SizedBox(height: 10),
        const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
        const SizedBox(height: 12),
        Text(
          paymentMethod == "Cash" ? "Diproses!" : "Berhasil!",
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          paymentMethod == "Cash"
              ? "Pesanan kamu sedang diproses oleh CafeNest."
              : "Pesanan kamu berhasil dibuat dan sedang diproses oleh CafeNest.",
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),

        const SizedBox(height: 20),

        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Metode Pembayaran",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      selectedBank,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Status Validasi",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: paymentMethod == "Cash"
                            ? Colors.orange.shade100
                            : Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        paymentMethod == "Cash" ? "Diproses" : "Berhasil",
                        style: TextStyle(
                          color: paymentMethod == "Cash"
                              ? Colors.orange
                              : Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Alamat", style: TextStyle(color: Colors.grey)),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        address,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Bayar",
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 30),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const MainPage(initialIndex: 3),
                ),
                (route) => false,
              );
            },
            child: const Text(
              "Lihat Riwayat Pesanan",
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
