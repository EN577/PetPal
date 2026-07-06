import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/vetclinic_model.dart';
import 'package:petpal_app/presentation/features/petcare24/providers/petcare24_provider.dart';
import 'package:petpal_app/presentation/features/petcare24/widgets/appointment_card.dart';
import 'package:petpal_app/presentation/features/petcare24/widgets/favorite_hospital_card.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/app_drawer.dart';
import 'package:petpal_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


enum _Tab { appointments, favorites, history }

class PetCareScreen extends StatefulWidget {
  const PetCareScreen({super.key});
  @override
  State<PetCareScreen> createState() => _PetCareScreenState();
}

class _PetCareScreenState extends State<PetCareScreen> {
  _Tab _tab = _Tab.appointments;

  @override
  void initState() {
    super.initState();
    final petCareProvider = context.read<PetCareProvider>();
    Future.microtask(() => petCareProvider.loadAll());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetCareProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'PetCare24'),
      drawer: const AppDrawer(),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      floatingActionButton: _tab == _Tab.appointments
          ? FloatingActionButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.petcare24AddAppointment,
              ),
              backgroundColor: AppColors.primary300,
              elevation: 0,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: AppColors.dark, size: 30),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.petcare24Search),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.secondary, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_hospital_outlined,
                      color: AppColors.dark,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Buscar hospital o clínica',
                      style: AppTextStyles.smallSemibold.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _tabBtn(Icons.calendar_today, _Tab.appointments),
                ),
                const SizedBox(width: 12),
                Expanded(child: _tabBtn(Icons.star_border, _Tab.favorites)),
                const SizedBox(width: 12),
                Expanded(child: _tabBtn(Icons.access_time, _Tab.history)),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                _tabTitle(),
                style: AppTextStyles.sectionTitle.copyWith(
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildContent(context, provider)),
          ],
        ),
      ),
    );
  }

  String _tabTitle() {
    switch (_tab) {
      case _Tab.appointments:
        return 'Citas programadas';
      case _Tab.favorites:
        return 'Lista de favoritos';
      case _Tab.history:
        return 'Historial';
    }
  }

  Widget _buildContent(BuildContext context, PetCareProvider provider) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryMain),
      );
    }

    switch (_tab) {
      case _Tab.appointments:
        final list = provider.upcoming;
        if (list.isEmpty) return _empty('No tienes citas programadas');
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final visit = list[i];
            final clinic = provider.filteredClinics
                .cast<VetClinic?>()
                .firstWhere((c) => c?.id == visit.clinicId, orElse: () => null);
            return AppointmentCard(
              visit: visit,
              clinic: clinic,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.petcare24Appointment,
                arguments: visit,
              ),
            );
          },
        );

      case _Tab.favorites:
        final favs = provider.favorites;
        if (favs.isEmpty) return _empty('No tienes favoritos guardados');
        return ListView.separated(
          itemCount: favs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final fav = favs[i];
            final fullClinic = provider.filteredClinics
                .cast<VetClinic?>()
                .firstWhere((c) => c?.id == fav.clinicId, orElse: () => null);
            return FavoriteHospitalCard(
              favorite: fav,
              fullClinic: fullClinic,
              onTap: fullClinic != null
                  ? () => Navigator.pushNamed(
                      context,
                      AppRoutes.petcare24Hospital,
                      arguments: fullClinic,
                    )
                  : null,
              onRemoveFavorite: fullClinic != null
                  ? () => provider.toggleFavorite(fullClinic)
                  : null,
            );
          },
        );

      case _Tab.history:
        final list = provider.history;
        if (list.isEmpty) return _empty('No hay citas pasadas');
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final visit = list[i];
            final clinic = provider.filteredClinics
                .cast<VetClinic?>()
                .firstWhere((c) => c?.id == visit.clinicId, orElse: () => null);
            return AppointmentCard(
              visit: visit,
              clinic: clinic,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.petcare24Appointment,
                arguments: visit,
              ),
            );
          },
        );
    }
  }

  Widget _tabBtn(IconData icon, _Tab tab) {
    final isActive = _tab == tab;
    return GestureDetector(
      onTap: () => setState(() => _tab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.secondary200 : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive ? AppColors.secondary200 : AppColors.gray200,
            width: 1.5,
          ),
        ),
        child: Icon(icon, color: AppColors.dark, size: 26),
      ),
    );
  }

  Widget _empty(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Text(
        text,
        style: AppTextStyles.smallRegular.copyWith(color: AppColors.gray500),
        textAlign: TextAlign.center,
      ),
    ),
  );
}
