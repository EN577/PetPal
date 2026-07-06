import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';
import '../widgets/article_card.dart';

class PetPalPediaScreen extends StatefulWidget {
  const PetPalPediaScreen({super.key});

  @override
  State<PetPalPediaScreen> createState() => _PetPalPediaScreenState();
}

class _PetPalPediaScreenState extends State<PetPalPediaScreen> {
  final _searchController = TextEditingController();
  final _filterKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final petPalPediaProvider = context.read<PetPalPediaProvider>();
    Future.microtask(() {
      if (petPalPediaProvider.articles.isEmpty && !petPalPediaProvider.isLoading) {
        petPalPediaProvider.loadAll();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterMenu(BuildContext context, PetPalPediaProvider provider) {
    final RenderBox button =
        _filterKey.currentContext!.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final Offset buttonOffset =
        button.localToGlobal(Offset.zero, ancestor: overlay);
    final RelativeRect position = RelativeRect.fromLTRB(
      overlay.size.width - buttonOffset.dx - button.size.width,
      buttonOffset.dy + button.size.height + 4,
      0, 0,
    );
    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (dialogContext) => Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.pop(dialogContext),
            behavior: HitTestBehavior.translucent,
            child: const SizedBox.expand(),
          ),
        ),
        Positioned(
          right: position.right + 12,
          top: position.top,
          child: _FilterDropdown(
            provider: provider,
            onClose: () => Navigator.pop(dialogContext),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetPalPediaProvider>();
    final articles = provider.filteredArticles;
    final hasFilter = provider.hasFilter;
    final cs = Theme.of(context).colorScheme;
    final Widget articlesBody;

    if (articles.isEmpty) {
      articlesBody = _buildEmpty();
    } else {
      articlesBody = ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: articles.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) => ArticleCard(
                            article: articles[i],
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.petpalpediaArticle,
                              arguments: articles[i],
                            ),
                          ),
                        );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetPalPedia'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Búsqueda',
                style: AppTextStyles.extraSmallSemibold
                    .copyWith(color: AppColors.dark, fontSize: 11)),
            const SizedBox(height: 4),
            TextField(
              controller: _searchController,
              onChanged: provider.setSearch,
              decoration: InputDecoration(
                hintText: hasFilter
                    ? 'Buscar en ${provider.selectedAnimalTypeNames.join(', ')}...'
                    : 'Buscar artículos...',
                hintStyle:
                    AppTextStyles.body.copyWith(color: AppColors.gray500),
                filled: true,
                fillColor: AppColors.white,
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.dark, size: 22),
                suffixIcon: GestureDetector(
                  key: _filterKey,
                  onTap: () => _showFilterMenu(context, provider),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(Icons.tune_rounded,
                            color: hasFilter ? cs.secondary : AppColors.dark,
                            size: 22),
                        if (hasFilter)
                          Positioned(
                            right: -2, top: -2,
                            child: Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                  color: cs.secondary,
                                  shape: BoxShape.circle),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide:
                        const BorderSide(color: AppColors.dark, width: 1.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide:
                        const BorderSide(color: AppColors.dark, width: 1.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(
                        color: AppColors.primaryMain, width: 2)),
              ),
            ),
            if (hasFilter) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6, runSpacing: 4,
                children: [
                  ...provider.selectedAnimalTypes.map((typeId) {
                    final name = provider.animalTypes
                        .firstWhere((t) => t.id == typeId,
                            orElse: () => provider.animalTypes.first)
                        .typeName;
                    return _FilterChip(
                      label: name,
                      onRemove: () => provider.removeAnimalType(typeId),
                    );
                  }),
                  if (provider.selectedAnimalTypes.length > 1)
                    GestureDetector(
                      onTap: provider.clearFilters,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.gray100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.gray300, width: 1),
                        ),
                        child: Text('Limpiar todo',
                            style: AppTextStyles.extraSmallSemibold
                                .copyWith(color: AppColors.gray500)),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Center(
              child: Text('Artículos',
                  style: AppTextStyles.sectionTitle
                      .copyWith(color: AppColors.dark)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: provider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryMain))
                  : articlesBody
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_stories, size: 56, color: AppColors.gray300),
        const SizedBox(height: 16),
        Text('No hay artículos disponibles',
            style: AppTextStyles.smallRegular
                .copyWith(color: AppColors.gray500),
            textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;
  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label,
              style: AppTextStyles.extraSmallSemibold
                  .copyWith(color: AppColors.dark)),
          const SizedBox(width: 4),
          const Icon(Icons.close, size: 13, color: AppColors.dark),
        ]),
      ),
    );
  }
}

class _FilterDropdown extends StatefulWidget {
  final PetPalPediaProvider provider;
  final VoidCallback onClose;
  const _FilterDropdown({required this.provider, required this.onClose});

  @override
  State<_FilterDropdown> createState() => _FilterDropdownState();
}

class _FilterDropdownState extends State<_FilterDropdown> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final types = widget.provider.animalTypes;

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(14),
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        width: 200,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: types.map((type) {
            final isSelected =
                widget.provider.selectedAnimalTypes.contains(type.id);
            return InkWell(
              onTap: () {
                widget.provider.toggleAnimalType(type.id);
                setState(() {});
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                child: Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      color: isSelected ? cs.secondary : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: isSelected ? cs.secondary : AppColors.gray400,
                        width: 1.5,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(type.typeName,
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: isSelected ? cs.secondary : AppColors.dark,
                      )),
                ]),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
