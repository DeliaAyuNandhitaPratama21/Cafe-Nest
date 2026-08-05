import 'package:cafenest_app/firebase_options.dart';
import 'package:cafenest_app/pages/checkout/checkout_page.dart';
import 'package:cafenest_app/pages/payment/payment_page.dart';
import 'package:cafenest_app/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cafenest_app/pages/main/main_page.dart';
import 'package:cafenest_app/pages/product/product_page.dart';
import 'package:cafenest_app/pages/history/history_page.dart';
import 'package:cafenest_app/pages/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.primary,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const CafeNestApp());
}

class CafeNestApp extends StatelessWidget {
  const CafeNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cafe Nest',
      theme: AppTheme.lightTheme,

      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: AppColors.primary,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: Colors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: child!,
        );
      },

      initialRoute: "/splash",

      routes: {
        "/": (_) => const MainPage(),
        "/splash": (_) => const SplashPage(),
        "/checkout": (_) => const CheckoutPage(),
        "/payment": (_) => const PaymentPage(),
        "/product": (_) => const ProductPage(),
        "/history": (_) => const HistoryPage(),
      },
    );
  }
}
