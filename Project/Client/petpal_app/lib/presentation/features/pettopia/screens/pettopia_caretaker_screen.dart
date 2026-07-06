import 'package:flutter/material.dart';
import 'package:petpal_app/data/models/caretaker_model.dart';
import 'package:petpal_app/presentation/features/pettopia/providers/pettopia_provider.dart';
import 'package:provider/provider.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/routes/app_routes.dart';


class PetTopiaCaretakerScreen extends StatelessWidget {
  final Caretaker caretaker;
  const PetTopiaCaretakerScreen({super.key, required this.caretaker});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetTopiaProvider>();

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetTopía', showBack: true),
      bottomNavigationBar: _buildBottomBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              Container(
                width: double.infinity, height: 220,
                color: AppColors.primary100,
                child: (caretaker.image != null && caretaker.image!.isNotEmpty)
                    ? Image.network(caretaker.image!, fit: BoxFit.cover)
                    : Center(child: Icon(Icons.person_outline, size: 72,
                        color: AppColors.dark.withValues(alpha: 0.4))),
              ),
              Positioned(
                top: 12, right: 12,
                child: GestureDetector(
                  onTap: () => provider.toggleCaretakerFavorite(caretaker),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white, shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gray200),
                    ),
                    child: Icon(
                      caretaker.isFavorite ? Icons.star : Icons.star_border,
                      color: AppColors.dark, size: 22,
                    ),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(caretaker.fullName,
                      style: AppTextStyles.sectionTitle
                          .copyWith(color: AppColors.dark)),
                  if (caretaker.caretakerTitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(caretaker.caretakerTitle,
                        style: AppTextStyles.smallSemibold
                            .copyWith(color: AppColors.gray600)),
                  ],
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.gray500),
                    const SizedBox(width: 4),
                    Expanded(child: Text(caretaker.address,
                        style: AppTextStyles.smallRegular
                            .copyWith(color: AppColors.gray600))),
                  ]),
                  const SizedBox(height: 16),
                  if (caretaker.description.isNotEmpty) ...[
                    const Divider(color: AppColors.gray200),
                    const SizedBox(height: 12),
                    Text('Sobre mí',
                        style: AppTextStyles.sectionInnerTitle
                            .copyWith(color: AppColors.dark)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.gray50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.gray200),
                      ),
                      child: Text(caretaker.description,
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.gray700, height: 1.6)),
                    ),
                    const SizedBox(height: 20),
                  ],
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 12),
                  Text('Datos de contacto',
                      style: AppTextStyles.sectionInnerTitle
                          .copyWith(color: AppColors.dark)),
                  const SizedBox(height: 10),
                  if (caretaker.phoneNumber.isNotEmpty)
                    _contactRow(Icons.phone_outlined, caretaker.phoneNumber),
                  if (caretaker.email.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _contactRow(Icons.email_outlined, caretaker.email),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contactRow(IconData icon, String value) => Row(children: [
    Icon(icon, size: 16, color: AppColors.primaryMain),
    const SizedBox(width: 8),
    Expanded(child: Text(value,
        style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark))),
  ]);

  Widget _buildBottomBar(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.gray200)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pushNamed(
              context, AppRoutes.pettopiaAddAppointment,
              arguments: caretaker),
          icon: const Icon(Icons.calendar_today_outlined,
              color: AppColors.dark, size: 20),
          label: Text('Reservar cuidador',
              style: AppTextStyles.oneLinerSemibold
                  .copyWith(color: AppColors.dark)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary100,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.dark, width: 1.2),
            ),
            elevation: 0,
          ),
        ),
      ),
    ),
  );
}
