import 'package:flutter/material.dart';

import 'package:cafenest_app/pages/home/home_page.dart';
import 'package:cafenest_app/pages/product/product_page.dart';
import 'package:cafenest_app/pages/cart/cart_page.dart';
import 'package:cafenest_app/pages/history/history_page.dart';
import 'package:cafenest_app/pages/profile/profile_page.dart';
import 'package:cafenest_app/widgets/custom_bottom_navbar.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;

  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int currentIndex;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;

    pages = const [
      HomePage(),
      ProductPage(),
      CartPage(),
      HistoryPage(),
      ProfilePage(),
    ];
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
