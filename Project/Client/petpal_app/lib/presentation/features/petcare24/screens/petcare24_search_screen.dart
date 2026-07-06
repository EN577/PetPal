import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/features/petcare24/widgets/hospital_card.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';

class PetCareSearchScreen extends StatefulWidget {
  const PetCareSearchScreen({super.key});
  @override
  State<PetCareSearchScreen> createState() => _PetCareSearchScreenState();
}

class _PetCareSearchScreenState extends State<PetCareSearchScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final results = provider.filteredClinics;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Buscar Hospital', showBack: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _ctrl,
                  autofocus: true,
                  onChanged: provider.setClinicSearch,
                  decoration: InputDecoration(
                    hintText: 'Nombre o dirección...',
                    hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray500),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: const Icon(Icons.search, color: AppColors.dark),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.dark, width: 1.5)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.dark, width: 1.5)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(
                            color: AppColors.primaryMain, width: 2)),
                  ),
                ),
                const SizedBox(height: 10),
                if (provider.cities.isNotEmpty) ...[
                  Text('Ciudad',
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                          color: AppColors.dark, fontSize: 11)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: provider.cities.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final city = i == 0 ? '' : provider.cities[i - 1];
                        final label = i == 0 ? 'Todas' : city;
                        final isSelected = provider.selectedCity == city;
                        return GestureDetector(
                          onTap: () => provider.setCity(city),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryMain
                                  : AppColors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryMain
                                    : AppColors.gray300,
                                width: 1.2,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(label,
                                style: AppTextStyles.extraSmallSemibold.copyWith(
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.gray600,
                                )),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  '${results.length} resultado${results.length != 1 ? 's' : ''}',
                  style: AppTextStyles.smallSemibold
                      .copyWith(color: AppColors.gray500),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Text('No se encontraron resultados',
                        style: AppTextStyles.smallRegular
                            .copyWith(color: AppColors.gray400)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => HospitalCard(
                      clinic: results[i],
                      onTap: () => Navigator.pushNamed(
                          context, AppRoutes.petcare24Hospital,
                          arguments: results[i]),
                      onFavorite: () =>
                          context.read<PetCareProvider>().toggleFavorite(results[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
