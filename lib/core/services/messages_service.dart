import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class MessagesService {
  final ApiClient _apiClient;

  MessagesService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<PagedResult<MessageItem>> getMessagesByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      return await _apiClient.get<PagedResult<MessageItem>>(
        '/Messages/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => MessageItem.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<MessageItem> sendMessage({
    required String childId,
    required String receiverUserId,
    required String content,
    String? attachmentMediaId,
  }) async {
    try {
      return await _apiClient.post<MessageItem>(
        '/Messages',
        data: {
          'childId': childId,
          'receiverUserId': receiverUserId,
          'content': content.trim(),
          if (attachmentMediaId != null && attachmentMediaId.trim().isNotEmpty)
            'attachmentMediaId': attachmentMediaId,
        },
        fromJson: (json) => MessageItem.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> markMessageAsRead({required String messageId}) async {
    try {
      await _apiClient.patch<void>('/Messages/$messageId/read');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> deleteMessage({required String messageId}) async {
    try {
      await _apiClient.delete<void>('/Messages/$messageId');
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
