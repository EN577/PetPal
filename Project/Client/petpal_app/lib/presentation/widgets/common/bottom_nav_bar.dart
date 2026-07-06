import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/presentation/features/auth/providers/auth_provider.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    const activeBgColor = AppColors.secondary500;
    const activeIconColor = AppColors.secondary500;
    final inactiveColor = Theme.of(context).colorScheme.onSurface;

    final petpalpediaRoute =
        isAdmin ? AppRoutes.adminPetpalpedia : AppRoutes.petpalpedia;
    final petcare24Route =
        isAdmin ? AppRoutes.adminPetcare24 : AppRoutes.petcare24;
    final pettopiaRoute =
        isAdmin ? AppRoutes.adminPettopia : AppRoutes.pettopia;
    final petmarktRoute =
        isAdmin ? AppRoutes.adminPetmarkt : AppRoutes.petmarkt;

    return SafeArea(
      top: false,
      child: Container(
        color: Theme.of(context).colorScheme.primaryContainer,
        padding: const EdgeInsets.symmetric(vertical: 1),
        height: 70,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(context,
                icon: Icons.public,
                index: 0,
                route: petpalpediaRoute,
                activeBgColor: activeBgColor,
                activeIconColor: activeIconColor,
                inactiveColor: inactiveColor),
            _navItem(context,
                icon: Icons.twenty_four_mp,
                index: 1,
                route: petcare24Route,
                activeBgColor: activeBgColor,
                activeIconColor: activeIconColor,
                inactiveColor: inactiveColor),
            _navLogoItem(context,
                index: 2,
                route: AppRoutes.home,
                activeBgColor: activeBgColor,
                activeIconColor: activeIconColor,
                inactiveColor: inactiveColor),
            _navItem(context,
                icon: Icons.menu_book,
                index: 3,
                route: pettopiaRoute,
                activeBgColor: activeBgColor,
                activeIconColor: activeIconColor,
                inactiveColor: inactiveColor),
            _navItem(context,
                icon: Icons.shopping_cart,
                index: 4,
                route: petmarktRoute,
                activeBgColor: activeBgColor,
                activeIconColor: activeIconColor,
                inactiveColor: inactiveColor),
          ],
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, {
    required IconData icon, required int index, required String route,
    required Color activeBgColor, required Color activeIconColor,
    required Color inactiveColor,
  }) {
    final isActive = index == currentIndex;
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive ? activeBgColor.withValues(alpha: 0.2) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            color: isActive ? activeIconColor : inactiveColor,
            size: isActive ? 38 : 28),
      ),
    );
  }

  Widget _navLogoItem(BuildContext context, {
    required int index, required String route,
    required Color activeBgColor, required Color activeIconColor,
    required Color inactiveColor,
  }) {
    final isActive = index == currentIndex;
    return GestureDetector(
      onTap: () {
        if (!isActive) {
          Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive ? activeBgColor.withValues(alpha: 0.2) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          'assets/images/logo_negro.png',
          height: isActive ? 72 : 52,
          color: isActive ? activeIconColor : inactiveColor,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
    );
  }
}
