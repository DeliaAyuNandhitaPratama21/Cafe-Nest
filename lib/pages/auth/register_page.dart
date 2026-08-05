import 'package:cafenest_app/models/user_model.dart';
import 'package:cafenest_app/services/auth_service.dart';
import 'package:cafenest_app/services/firestore_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/custom_button.dart';
import 'package:cafenest_app/widgets/custom_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: AppColors.background, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              Image.asset("assets/images/logo.png", width: 150),

              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.06),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Daftar",
                        style: Theme.of(
                          context,
                        ).textTheme.headlineLarge?.copyWith(fontSize: 34),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Sudah punya akun? ",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(
                              "Masuk",
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Text(
                      "Nama Lengkap",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      hint: "Masukkan nama lengkap",
                      controller: nameController,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Email",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      hint: "Masukkan email",
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Kata Sandi",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      hint: "Masukkan kata sandi",
                      controller: passwordController,
                      obscureText: true,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Konfirmasi Kata Sandi",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      hint: "Ulangi kata sandi",
                      controller: confirmPasswordController,
                      obscureText: true,
                    ),

                    const SizedBox(height: 28),

                    CustomButton(
                      text: "Daftar",
                      isLoading: isLoading,
                      onPressed: () async {
                        if (nameController.text.isEmpty ||
                            emailController.text.isEmpty ||
                            passwordController.text.isEmpty ||
                            confirmPasswordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Semua data wajib diisi"),
                            ),
                          );
                          return;
                        }

                        if (passwordController.text !=
                            confirmPasswordController.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Password tidak sama"),
                            ),
                          );
                          return;
                        }

                        setState(() {
                          isLoading = true;
                        });

                        try {
                          final credential = await AuthService.instance
                              .register(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                              );

                          await credential.user!.updateDisplayName(
                            nameController.text.trim(),
                          );

                          final user = UserModel(
                            uid: credential.user!.uid,
                            name: nameController.text.trim(),
                            email: emailController.text.trim(),
                            createdAt: DateTime.now(),
                          );

                          await FirestoreService.instance.saveUser(user);

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Registrasi berhasil"),
                            ),
                          );

                          Navigator.pop(context);
                        } on FirebaseAuthException catch (e) {
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.message ?? "Terjadi kesalahan"),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
