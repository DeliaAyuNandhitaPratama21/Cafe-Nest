import 'package:cafenest_app/pages/auth/register_page.dart';
import 'package:cafenest_app/pages/main/main_page.dart';
import 'package:cafenest_app/services/auth_service.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/custom_button.dart';
import 'package:cafenest_app/widgets/custom_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 28),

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
                        "Masuk",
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
                            "Belum punya akun? ",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              );
                            },
                            child: Text(
                              "Daftar",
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
                      "Email",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      controller: emailController,
                      hint: "Masukkan email",
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Kata Sandi",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    CustomTextField(
                      controller: passwordController,
                      hint: "Masukkan kata sandi",
                      obscureText: true,
                    ),

                    const SizedBox(height: 28),

                    CustomButton(
                      text: "Masuk",
                      isLoading: isLoading,
                      onPressed: () async {
                        if (emailController.text.isEmpty ||
                            passwordController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Email dan kata sandi wajib diisi"),
                            ),
                          );
                          return;
                        }

                        final email = emailController.text.trim();

                        final isValidEmail = RegExp(
                          r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
                        ).hasMatch(email);

                        if (!isValidEmail) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Email tidak valid")),
                          );
                          return;
                        }

                        setState(() {
                          isLoading = true;
                        });

                        try {
                          await AuthService.instance.login(
                            email: email,
                            password: passwordController.text.trim(),
                            context: context,
                          );

                          if (!mounted) return;

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const MainPage()),
                            (route) => false,
                          );
                        } on FirebaseAuthException catch (e) {
                          if (!mounted) return;

                          String message;

                          switch (e.code) {
                            case "user-not-found":
                              message = "Email belum terdaftar";
                              break;

                            case "wrong-password":
                              message = "Password salah";
                              break;

                            case "invalid-email":
                              message = "Email tidak valid";
                              break;

                            case "invalid-credential":
                              message = "Email atau password salah";
                              break;

                            default:
                              message = "Login gagal";
                          }

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(message)));
                        } finally {
                          if (mounted) {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        }
                      },
                    ),

                    const SizedBox(height: 28),

                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            "Atau",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: OutlinedButton.icon(
                        onPressed: isLoading
                            ? null
                            : () async {
                                setState(() {
                                  isLoading = true;
                                });

                                try {
                                  final userCredential = await AuthService
                                      .instance
                                      .signInWithGoogle(context: context);

                                  if (!mounted) return;

                                  if (userCredential != null) {
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const MainPage(),
                                      ),
                                      (route) => false,
                                    );
                                  }
                                } on FirebaseAuthException catch (e) {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        e.message ??
                                            "Terjadi kesalahan saat Google Sign-In",
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Gagal login dengan Google",
                                      ),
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
                        icon: Image.asset(
                          "assets/images/google.png",
                          width: 22,
                        ),
                        label: Text(
                          "Masuk dengan Google",
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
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
