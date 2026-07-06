import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/auth/providers/auth_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (r) => false,
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final isAdmin = auth.isAdmin;
    final displayName = user?.fullName ?? 'Usuario';
    final displayEmail = user?.email ?? '';
    final profileImage = user?.image;
    final cs = Theme.of(context).colorScheme;

    final Widget avatarPlaceholder = CircleAvatar(
      radius: 36,
      backgroundColor: cs.primaryContainer,
      child: Text(
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
        style: AppTextStyles.sectionTitle.copyWith(
          color: AppColors.primaryMain,
          fontSize: 28,
        ),
      ),
    );

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 36,
              backgroundColor: cs.primaryContainer,
              child: ClipOval(
                child: profileImage != null && profileImage.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: profileImage,
                        width: 72,
                        height: 72,
                        placeholder: avatarPlaceholder,
                      )
                    : avatarPlaceholder,
              ),
            ),
            const SizedBox(height: 10),
            Text(displayName, style: Theme.of(context).textTheme.titleMedium),
            if (displayEmail.isNotEmpty)
              Text(
                displayEmail,
                style: AppTextStyles.smallRegular.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            if (isAdmin) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryMain.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Admin',
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.primaryMain,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Ajustes de cuenta'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.account),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Ajustes de aplicación'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.appSettings),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Sobre Nosotros'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.about),
            ),
            if (isAdmin) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Text(
                  'Administración',
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.article_outlined),
                title: const Text('Admin PetPalPedia'),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.adminPetpalpedia),
              ),
              ListTile(
                leading: const Icon(Icons.local_hospital_outlined),
                title: const Text('Admin PetCare24'),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.adminPetcare24),
              ),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Admin PetTopía'),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.adminPettopia),
              ),
              ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: const Text('Admin PetMarkt'),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.adminPetmarkt),
              ),
            ],
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error300),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(color: AppColors.error300),
              ),
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
