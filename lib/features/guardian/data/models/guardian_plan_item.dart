class GuardianPlanItem {
  const GuardianPlanItem({
    required this.name,
    required this.price,
    required this.features,
    this.highlighted = false,
    this.badge,
  });

  final String name;
  final String price;
  final List<String> features;
  final bool highlighted;
  final String? badge;
}
