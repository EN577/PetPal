import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class PetCareHospitalScreen extends StatefulWidget {
  final VetClinic clinic;
  const PetCareHospitalScreen({super.key, required this.clinic});

  @override
  State<PetCareHospitalScreen> createState() => _PetCareHospitalScreenState();
}

class _PetCareHospitalScreenState extends State<PetCareHospitalScreen> {
  @override
  void initState() {
    super.initState();
    final petCareProvider = context.read<PetCareProvider>();
    Future.microtask(() => petCareProvider.loadDoctors(widget.clinic.id));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final clinic = widget.clinic;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetCare24', showBack: true),
      bottomNavigationBar: _buildBottomBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              SizedBox(
                width: double.infinity,
                height: 220,
                child: AppNetworkImage(
                  imageUrl: clinic.coverImage,
                  placeholder: Container(
                    color: cs.secondaryContainer,
                    child: Center(child: Icon(
                      Icons.local_hospital_outlined, size: 72,
                      color: AppColors.dark.withValues(alpha: 0.35),
                    )),
                  ),
                ),
              ),
              Positioned(top: 12, right: 12,
                child: GestureDetector(
                  onTap: () => provider.toggleFavorite(clinic),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gray200),
                    ),
                    child: Icon(
                      clinic.isFavorite ? Icons.star : Icons.star_border,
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
                  Text(clinic.clinicName,
                      style: AppTextStyles.sectionTitle
                          .copyWith(color: AppColors.dark)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppColors.gray500),
                    const SizedBox(width: 4),
                    Expanded(child: Text(
                        '${clinic.address}, ${clinic.city}',
                        style: AppTextStyles.smallRegular
                            .copyWith(color: AppColors.gray600))),
                  ]),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 12),
                  Text('Datos de contacto',
                      style: AppTextStyles.sectionInnerTitle
                          .copyWith(color: AppColors.dark)),
                  const SizedBox(height: 10),
                  _contactRow(Icons.phone_outlined, clinic.phoneNumber),
                  const SizedBox(height: 6),
                  _contactRow(Icons.email_outlined, clinic.email),
                  const SizedBox(height: 20),
                  Text('Profesionales',
                      style: AppTextStyles.sectionInnerTitle
                          .copyWith(color: AppColors.dark)),
                  const SizedBox(height: 10),
                  if (provider.isLoading)
                    const Center(child: CircularProgressIndicator(
                        color: AppColors.primaryMain, strokeWidth: 2))
                  else if (provider.doctors.isEmpty)
                    Text('No hay profesionales registrados.',
                        style: AppTextStyles.smallRegular
                            .copyWith(color: AppColors.gray400))
                  else
                    ...provider.doctors.map((d) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        const Icon(Icons.person_outline,
                            size: 18, color: AppColors.dark),
                        const SizedBox(width: 8),
                        Text(d.fullName,
                            style: AppTextStyles.smallSemibold
                                .copyWith(color: AppColors.dark)),
                      ]),
                    )),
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
    Text(value, style: AppTextStyles.smallSemibold.copyWith(color: AppColors.dark)),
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
              context, AppRoutes.petcare24AddAppointment,
              arguments: widget.clinic),
          icon: const Icon(Icons.calendar_today_outlined,
              color: AppColors.dark, size: 20),
          label: Text('Pedir cita',
              style: AppTextStyles.oneLinerSemibold
                  .copyWith(color: AppColors.dark)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary200,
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
