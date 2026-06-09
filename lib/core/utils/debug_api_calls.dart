import 'package:flutter/foundation.dart';

class DebugApiCalls {
  static void logProgressReportRequest({
    required String childId,
    required int pageNumber,
    required int pageSize,
    String? fromDate,
    String? toDate,
  }) {
    if (kDebugMode) {
      debugPrint('''
═══════════════════════════════════════════════════════════
📊 PROGRESS REPORTS API REQUEST
═══════════════════════════════════════════════════════════
🆔 Child ID: $childId
📄 Page: $pageNumber / Size: $pageSize
📅 From Date: ${fromDate ?? 'null'}
📅 To Date: ${toDate ?? 'null'}
URL: /ProgressReports/child/$childId?pageNumber=$pageNumber&pageSize=$pageSize${fromDate != null ? '&fromDate=$fromDate' : ''}${toDate != null ? '&toDate=$toDate' : ''}
═══════════════════════════════════════════════════════════
      ''');
    }
  }

  static void logProgressReportResponse({
    required int itemCount,
    required int totalCount,
    required int pageNumber,
    required int pageSize,
  }) {
    if (kDebugMode) {
      debugPrint('''
═══════════════════════════════════════════════════════════
📊 PROGRESS REPORTS API RESPONSE
═══════════════════════════════════════════════════════════
✓ Items: $itemCount
📊 Total: $totalCount
📄 Page: $pageNumber / Size: $pageSize
═══════════════════════════════════════════════════════════
      ''');
    }
  }
}
