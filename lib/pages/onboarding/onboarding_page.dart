import 'package:cafenest_app/pages/auth/login_page.dart';
import 'package:flutter/material.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:cafenest_app/widgets/custom_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<Map<String, dynamic>> onboardingData = [
    {
      "image": "assets/images/logo.png",
      "title": "Selamat Datang\ndi Cafe Nest",
      "description":
          "Nikmati kopi dan hidangan favoritmu dengan suasana hangat serta pelayanan terbaik.",
      "imageWidth": 200.0,
    },
    {
      "image": "assets/images/coffee.png",
      "title": "Temukan Menu Favoritmu",
      "description":
          "Jelajahi beragam pilihan kopi, minuman, dan makanan lezat yang siap menemani harimu.",
      "imageWidth": 300.0,
    },
    {
      "image": "assets/images/delivery.png",
      "title": "Pesan Lebih Mudah",
      "description":
          "Pesan menu favoritmu dengan cepat dan nikmati setiap sajian tanpa perlu menunggu lama.",
      "imageWidth": 300.0,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("onboarding_done", true);

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> nextPage() async {
    if (currentPage == onboardingData.length - 1) {
      await finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> skip() async {
    await finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: currentPage == 0
          ? AppColors.background
          : AppColors.primary,
      body: Stack(
        children: [
          if (currentPage != 0)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                height: screenHeight * 0.62,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.elliptical(screenWidth / 2, 200),
                    topRight: Radius.elliptical(screenWidth / 2, 200),
                  ),
                ),
              ),
            ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingData.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final item = onboardingData[index];

                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              const SizedBox(height: 70),
                              Image.asset(
                                item["image"],
                                width: item["imageWidth"],
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                item["title"],
                                textAlign: TextAlign.center,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineLarge,
                              ),
                              const SizedBox(height: 18),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  item["description"],
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.6,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: [
                          const SizedBox(height: 80),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Column(
                              children: [
                                Text(
                                  item["title"],
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  item["description"],
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.secondary,
                                        height: 1.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Image.asset(
                            item["image"],
                            width: item["imageWidth"],
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          onboardingData.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            width: currentPage == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: currentPage == index
                                  ? AppColors.primary
                                  : AppColors.border,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: CustomButton(
                          text: currentPage == onboardingData.length - 1
                              ? "Mulai"
                              : "Selanjutnya",
                          onPressed: nextPage,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: skip,
                        child: Text(
                          "Lewati",
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
