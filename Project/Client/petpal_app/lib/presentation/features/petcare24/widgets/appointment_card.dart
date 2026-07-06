import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/doctor_visit_model.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class AppointmentCard extends StatelessWidget {
  final DoctorVisit visit;
  final VoidCallback onTap;
  final VetClinic? clinic;

  const AppointmentCard({
    super.key,
    required this.visit,
    required this.onTap,
    this.clinic,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final date = visit.visitDatetime;
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final timeStr = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    final Widget imgPlaceholder = Container(
      color: cs.secondary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(
          Icons.local_hospital_outlined,
          size: 34,
          color: AppColors.dark,
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 6, right: 6, left: 2, top: 2),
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
                imageUrl: clinic?.coverImage,
                placeholder: imgPlaceholder,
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
                      visit.clinicName,
                      style: AppTextStyles.oneLinerSemibold.copyWith(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _row('Doctor:', visit.doctorFullName),
                    _row('Fecha:', '$dateStr  $timeStr'),
                    _row('Mascota:', visit.petName),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 1),
    child: RichText(
      text: TextSpan(
        style: AppTextStyles.smallRegular.copyWith(color: AppColors.dark),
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
}
