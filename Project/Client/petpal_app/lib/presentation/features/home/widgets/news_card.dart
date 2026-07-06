import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/news_model.dart';
import 'package:petpal_app/routes/app_routes.dart';


class NewsCard extends StatefulWidget {
  final News news;
  const NewsCard({super.key, required this.news});

  @override
  State<NewsCard> createState() => _NewsCardState();
}

class _NewsCardState extends State<NewsCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final news = widget.news;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRoutes.article, arguments: news),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.secondary100 : cs.secondaryContainer,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.14 : 0.05),
              blurRadius: _hovered ? 12 : 6,
              offset: const Offset(0, 4),
            )],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                width: double.infinity,
                child: _buildImage(news),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (news.sourceName != null && news.sourceName!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          const Icon(Icons.public, size: 12, color: AppColors.gray400),
                          const SizedBox(width: 4),
                          Text(news.sourceName!,
                              style: AppTextStyles.extraSmallSemibold
                                  .copyWith(color: AppColors.gray400)),
                          if (news.publishedAt != null) ...[
                            const SizedBox(width: 8),
                            Text(_fmtDate(news.publishedAt!),
                                style: AppTextStyles.extraSmallSemibold
                                    .copyWith(color: AppColors.gray400)),
                          ],
                        ]),
                      ),
                    Text(news.title,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Text(news.description,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: AppColors.gray600),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(News news) {
    if (news.hasNetworkImage) {
      return Image.network(
        news.imageUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : Container(
                color: AppColors.gray100,
                child: const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primaryMain, strokeWidth: 2)),
              ),
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
      );
    }
    if (news.hasAssetImage) {
      return Image.asset(news.imageAsset!, fit: BoxFit.cover);
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() => Container(
    color: AppColors.gray100,
    child: const Center(
      child: Icon(Icons.image_not_supported_outlined,
          size: 40, color: AppColors.gray300),
    ),
  );

  String _fmtDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return '';
    }
  }
}
