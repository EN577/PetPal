import 'package:flutter/material.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import '../widgets/article_card.dart';

class AdminPetPalPediaScreen extends StatelessWidget {
  const AdminPetPalPediaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetPalPediaProvider>();
    final articles = provider.filteredArticles;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetPalPedia'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.adminPetpalpediaForm),
        backgroundColor: AppColors.primary300,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: AppColors.dark, size: 30),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text('Artículos actuales',
                  style: AppTextStyles.sectionTitle
                      .copyWith(color: AppColors.dark)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: articles.isEmpty
                  ? _buildEmpty()
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: articles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => ArticleCard(
                        article: articles[i],
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.adminPetpalpediaForm,
                          arguments: articles[i],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => const Center(
    child: Padding(
      padding: EdgeInsets.only(bottom: 60),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.auto_stories, size: 56, color: AppColors.gray300),
        SizedBox(height: 16),
        Text('No hay artículos.\nPulsa + para añadir.',
            textAlign: TextAlign.center),
      ]),
    ),
  );
}
