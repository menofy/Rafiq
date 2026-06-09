class NotificationSummaryData {
  final int childrenCount;
  final int appointmentsCount;
  final int reportsCount;
  final bool isServerConnected;

  const NotificationSummaryData({
    required this.childrenCount,
    required this.appointmentsCount,
    required this.reportsCount,
    required this.isServerConnected,
  });

  const NotificationSummaryData.disconnected()
      : childrenCount = 0,
        appointmentsCount = 0,
        reportsCount = 0,
        isServerConnected = false;
}
