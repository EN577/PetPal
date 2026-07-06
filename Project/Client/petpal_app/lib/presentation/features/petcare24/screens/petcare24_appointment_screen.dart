import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/doctor_visit_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';
import 'package:provider/provider.dart';


class PetCareAppointmentScreen extends StatelessWidget {
  final DoctorVisit visit;
  const PetCareAppointmentScreen({super.key, required this.visit});
  static const String cancelAppointment = 'Cancelar cita';

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  int _calcAge(DateTime birth) {
    final today = DateTime.now();
    int age = today.year - birth.year;
    if (today.month < birth.month ||
        (today.month == birth.month && today.day < birth.day)) {
      age--;
    }
    return age;
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'Pendiente';
      case 'COMPLETED':
        return 'Completada';
      case 'CANCELLED':
        return 'Cancelada';
      case 'SCHEDULED':
        return 'Programada';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final cs = Theme.of(context).colorScheme;

    final VetClinic? clinic = provider.filteredClinics
        .cast<VetClinic?>()
        .firstWhere((c) => c?.id == visit.clinicId, orElse: () => null);

    final pet = provider.userPets.cast<dynamic>().firstWhere(
      (p) => p.id == visit.petId,
      orElse: () => null,
    );

    final Widget heroPlaceholder = Container(
      width: double.infinity,
      height: 200,
      color: cs.secondaryContainer,
      child: Center(
        child: Icon(
          Icons.local_hospital_outlined,
          size: 72,
          color: AppColors.dark.withValues(alpha: 0.35),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Detalle de cita', showBack: true),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 200,
              child: AppNetworkImage(
                imageUrl: clinic?.coverImage,
                placeholder: heroPlaceholder,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visit.clinicName,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (visit.observation.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.gray50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.gray200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Observaciones',
                            style: AppTextStyles.extraSmallSemibold.copyWith(
                              color: AppColors.gray500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            visit.observation,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.dark,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Divider(color: AppColors.gray200),
                  const SizedBox(height: 12),
                  _row('Doctor:', visit.doctorFullName),
                  _row('Fecha:', _fmt(visit.visitDatetime)),
                  _row('Hora:', _fmtTime(visit.visitDatetime)),
                  _row('Estado:', _statusLabel(visit.status)),
                  const SizedBox(height: 20),
                  if (pet != null) ...[
                    Text(
                      'Mascota',
                      style: AppTextStyles.sectionInnerTitle.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PetCard(
                      name: pet.name,
                      typeName: pet.animalTypeName,
                      age: pet.dateOfBirth != null
                          ? _calcAge(pet.dateOfBirth!)
                          : null,
                      image: pet.image,
                    ),
                  ],
                  if (visit.status.toUpperCase() == 'PENDING' ||
                      visit.status.toUpperCase() == 'SCHEDULED') ...[
                    const SizedBox(height: 24),
                    SafeArea(
                      top: false,
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _confirmCancel(context, provider),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                              color: AppColors.error300,
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            cancelAppointment,
                            style: AppTextStyles.oneLinerSemibold.copyWith(
                              color: AppColors.error300,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: RichText(
      text: TextSpan(
        style: AppTextStyles.body.copyWith(color: AppColors.dark),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );

  void _confirmCancel(BuildContext context, PetCareProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(cancelAppointment),
        content: const Text('¿Seguro que quieres cancelar esta cita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await provider.cancelVisit(visit.id);
              if (context.mounted && ok) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Cita cancelada')));
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error300),
            child: const Text(cancelAppointment),
          ),
        ],
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  final String name;
  final String? typeName;
  final int? age;
  final String? image;
  const _PetCard({required this.name, this.typeName, this.age, this.image});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final Widget petPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(Icons.pets, size: 32, color: AppColors.dark),
      ),
    );

    return Container(
      height: 80,
      margin: const EdgeInsets.only(bottom: 4, right: 6, left: 2, top: 2),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cs.secondary.withValues(alpha: 0.22),
            offset: const Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 80,
            child: AppNetworkImage(
              imageUrl: image,
              placeholder: petPlaceholder,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: AppColors.dark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (typeName != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      typeName!,
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                  if (age != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      '$age años',
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
