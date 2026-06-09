import 'package:flutter/material.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class ReportFiltersSection extends StatelessWidget {
  const ReportFiltersSection({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: ['الكل', 'مسودة', 'مرسل', 'معتمد']
            .map((filter) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: AdminFilterPill(
                    label: filter,
                    selected: selectedFilter == filter,
                    onTap: () => onFilterChanged(filter),
                  ),
                ))
            .toList(),
      ),
    );
  }
}
