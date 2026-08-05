import 'package:cafenest_app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class CustomBottomNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        "icon": Icons.home_outlined,
        "active": Icons.home,
        "label": "Home",
      },
      {
        "icon": Icons.coffee_outlined,
        "active": Icons.coffee,
        "label": "Menu",
      },
      {
        "icon": Icons.shopping_cart_outlined,
        "active": Icons.shopping_cart,
        "label": "Keranjang",
      },
      {
        "icon": Icons.receipt_long_outlined,
        "active": Icons.receipt_long,
        "label": "Pesanan",
      },
      {
        "icon": Icons.person_outline,
        "active": Icons.person,
        "label": "Profil",
      },
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final selected = currentIndex == index;

            return Expanded(
              child: InkWell(
                onTap: selected ? null : () => onTap(index),
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected
                            ? items[index]["active"] as IconData
                            : items[index]["icon"] as IconData,
                        size: 26,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index]["label"] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}