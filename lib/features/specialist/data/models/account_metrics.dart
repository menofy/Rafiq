class AccountMetrics {
  const AccountMetrics({
    this.childrenCount,
    this.appointmentsCount,
  });

  final int? childrenCount;
  final int? appointmentsCount;

  String get childrenCountLabel => childrenCount?.toString() ?? '--';
  String get appointmentsCountLabel => appointmentsCount?.toString() ?? '--';
}
