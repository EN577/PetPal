import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/auth/providers/auth_provider.dart';
import 'package:petpal_app/presentation/features/home/providers/news_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../widgets/news_card.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final newsProvider = context.read<NewsProvider>();
    Future.microtask(() => newsProvider.loadNews());
  }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final news    = context.watch<NewsProvider>();
    final isAdmin = auth.isAdmin;
    final user    = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Home'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: RefreshIndicator(
            color: AppColors.primaryMain,
            onRefresh: () => context.read<NewsProvider>().loadNews(forceRefresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Text(
                          isAdmin
                              ? '¡Bienvenido, ${user?.firstName ?? 'Admin'}!'
                              : '¡Bienvenido, ${user?.firstName ?? ''}!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        if (isAdmin) ...[
                          const SizedBox(height: 8),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.primaryMain
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: AppColors.primaryMain
                                        .withValues(alpha: 0.4),
                                    width: 1),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                      Icons.admin_panel_settings_outlined,
                                      size: 16,
                                      color: AppColors.primaryMain),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Panel de Administración activo',
                                    style: AppTextStyles.extraSmallSemibold
                                        .copyWith(color: AppColors.primaryMain),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Noticias animales',
                                style: AppTextStyles.sectionTitle
                                    .copyWith(color: AppColors.dark)),
                            if (!news.isLoading && news.hasArticles)
                              GestureDetector(
                                onTap: () => context
                                    .read<NewsProvider>()
                                    .loadNews(forceRefresh: true),
                                child: Row(children: [
                                  const Icon(Icons.refresh,
                                      size: 16, color: AppColors.primaryMain),
                                  const SizedBox(width: 4),
                                  Text('Actualizar',
                                      style: AppTextStyles.extraSmallSemibold
                                          .copyWith(
                                              color: AppColors.primaryMain)),
                                ]),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (news.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryMain),
                    ),
                  )
                else if (news.error != null && !news.hasArticles)
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                size: 52, color: AppColors.gray300),
                            const SizedBox(height: 16),
                            Text(news.error!,
                                style: AppTextStyles.smallRegular
                                    .copyWith(color: AppColors.gray500),
                                textAlign: TextAlign.center),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => context
                                  .read<NewsProvider>()
                                  .loadNews(forceRefresh: true),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Reintentar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryMain,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (!news.hasArticles)
                  SliverFillRemaining(
                    child: Center(
                      child: Text('No hay noticias disponibles',
                          style: AppTextStyles.smallRegular
                              .copyWith(color: AppColors.gray400)),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => NewsCard(news: news.articles[i]),
                        childCount: news.articles.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
