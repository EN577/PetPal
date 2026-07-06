import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:provider/provider.dart';

class PetPalPediaArticleScreen extends StatefulWidget {
  final Article article;
  const PetPalPediaArticleScreen({super.key, required this.article});

  @override
  State<PetPalPediaArticleScreen> createState() =>
      _PetPalPediaArticleScreenState();
}

class _PetPalPediaArticleScreenState extends State<PetPalPediaArticleScreen> {
  Article? _full;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFull();
  }

  Future<void> _loadFull() async {
    if (widget.article.content.isNotEmpty) {
      if (mounted) setState(() { _full = widget.article; _loading = false; });
      return;
    }
    try {
      final full = await context
          .read<PetPalPediaProvider>()
          .getArticleFull(widget.article);
      if (mounted) setState(() { _full = full; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final article = _full ?? widget.article;
    final hasImage = article.image != null && article.image!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetPalPedia', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity, height: 220,
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: hasImage
                  ? Image.network(article.image!, fit: BoxFit.cover)
                  : Center(child: Icon(Icons.auto_stories, size: 72,
                      color: AppColors.dark.withValues(alpha: 0.35))),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article.animalType.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(article.animalType,
                          style: AppTextStyles.extraSmallSemibold.copyWith(
                            color: Theme.of(context).colorScheme.secondary)),
                    ),
                  const SizedBox(height: 12),
                  Text(article.title,
                      style: AppTextStyles.sectionTitle
                          .copyWith(color: AppColors.dark)),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 16),
                  if (article.subtitle.isNotEmpty)
                    Text(article.subtitle,
                        style: AppTextStyles.oneLinerSemibold.copyWith(
                          color: AppColors.gray700,
                          fontStyle: FontStyle.italic,
                        )),
                  const SizedBox(height: 20),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: CircularProgressIndicator(
                            color: AppColors.primaryMain, strokeWidth: 2),
                      ),
                    )
                  else if (_error != null)
                    Text('No se pudo cargar el contenido.',
                        style: AppTextStyles.smallRegular
                            .copyWith(color: AppColors.gray400))
                  else
                    Text(article.content,
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.gray800, height: 1.7)),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
