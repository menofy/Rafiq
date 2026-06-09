import 'package:flutter/material.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_patients_loader.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/patient_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistPatientsTab extends StatefulWidget {
  const SpecialistPatientsTab({super.key});

  @override
  State<SpecialistPatientsTab> createState() => _SpecialistPatientsTabState();
}

class _SpecialistPatientsTabState extends State<SpecialistPatientsTab> {
  final SpecialistPatientsLoader _patientsLoader = SpecialistPatientsLoader();

  late Future<List<SpecialistPatient>> _future;

  @override
  void initState() {
    super.initState();
    _future = _patientsLoader.loadPatients();
  }

  Future<void> _refresh() async {
    final nextFuture = _patientsLoader.loadPatients();

    setState(() {
      _future = nextFuture;
    });

    await nextFuture;
  }

  void _handleRefreshTap() {
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SpecialistPatient>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
              children: const [
                AppSkeletonList(count: 5),
              ],
            ),
          );
        }

        final patients = snapshot.data ?? const [];

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
              children: [
                SpecialistGradientCard(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.groups_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'الأطفال المرتبطون',
                              style: TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${patients.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SpecialistTopBar(
                  title: 'المرضى',
                  leadingIcon: Icons.refresh_rounded,
                  onLeadingTap: _handleRefreshTap,
                ),
                const SizedBox(height: 14),
                if (patients.isEmpty)
                  const AppEmptyState(
                    title: 'لا يوجد مرضى',
                    subtitle: 'سيظهر الأطفال هنا بعد الربط',
                  )
                else
                  Column(
                    children: patients
                        .map(
                          (patient) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: PatientCard(patient: patient),
                          ),
                        )
                        .toList(growable: false),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
