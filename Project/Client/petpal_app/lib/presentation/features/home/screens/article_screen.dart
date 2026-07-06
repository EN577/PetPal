import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/news_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:url_launcher/url_launcher.dart';


class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key});

  String _fmtDate(String? iso) {
    if (iso == null) return '';
    try {
      final date = DateTime.parse(iso).toLocal();
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final News news = ModalRoute.of(context)!.settings.arguments as News;
    final hasNetImg = news.hasNetworkImage;
    final hasAsset  = news.hasAssetImage;
    final date      = _fmtDate(news.publishedAt);
    final displayContent = news.cleanContent;
    final Widget newsImage;

    if (hasNetImg) {
      newsImage = Image.network(
                        news.imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) =>
                            progress == null
                                ? child
                                : Container(
                                    color: AppColors.gray100,
                                    child: const Center(
                                        child: CircularProgressIndicator(
                                            color: AppColors.primaryMain,
                                            strokeWidth: 2)),
                                  ),
                        errorBuilder: (_, __, ___) => _placeholder(),
                      );
    } else if (hasAsset) {
      newsImage = Image.asset(news.imageAsset!, fit: BoxFit.cover);
    } else {
      newsImage = _placeholder();
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Noticia', showBack: true),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 260,
                width: double.infinity,
                child: newsImage
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (news.sourceName != null || date.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          if (news.sourceName != null) ...[
                            const Icon(Icons.public,
                                size: 13, color: AppColors.gray400),
                            const SizedBox(width: 4),
                            Text(news.sourceName!,
                                style: AppTextStyles.extraSmallSemibold
                                    .copyWith(color: AppColors.gray400)),
                          ],
                          if (date.isNotEmpty) ...[
                            const SizedBox(width: 10),
                            const Icon(Icons.calendar_today_outlined,
                                size: 13, color: AppColors.gray400),
                            const SizedBox(width: 4),
                            Text(date,
                                style: AppTextStyles.extraSmallSemibold
                                    .copyWith(color: AppColors.gray400)),
                          ],
                        ]),
                      ),
                    Text(news.title,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Divider(color: AppColors.gray200),
                    const SizedBox(height: 16),
                    if (news.description.isNotEmpty) ...[
                      Text(news.description,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.gray700,
                                    height: 1.5,
                                    fontStyle: FontStyle.italic,
                                  )),
                      const SizedBox(height: 20),
                    ],
                    if (displayContent.isNotEmpty)
                      Text(
                        displayContent,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.7,
                              color: AppColors.gray800,
                            ),
                      ),
                    if (news.articleUrl != null &&
                        news.articleUrl!.isNotEmpty) ...[
                      const SizedBox(height: 28),
                      const Divider(color: AppColors.gray200),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.parse(news.articleUrl!);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri,
                                  mode: LaunchMode.externalApplication);
                            }
                          },
                          icon: const Icon(Icons.open_in_new,
                              size: 18, color: AppColors.primaryMain),
                          label: Text('Leer artículo completo',
                              style: AppTextStyles.smallSemibold
                                  .copyWith(color: AppColors.primaryMain)),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                                color: AppColors.primaryMain, width: 1.2),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    color: AppColors.gray100,
    child: const Center(child: Icon(Icons.image_not_supported_outlined,
        size: 48, color: AppColors.gray300)),
  );
}
