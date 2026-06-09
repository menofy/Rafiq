import 'package:dio/dio.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/paged_result.dart';

class AppointmentsService {
  final ApiClient _apiClient;

  AppointmentsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<PagedResult<Appointment>> getAppointmentsByChild({
    required String childId,
    int pageNumber = 1,
    int pageSize = 20,
    String? status,
    String? fromDate,
    String? toDate,
  }) async {
    try {
      return await _apiClient.get<PagedResult<Appointment>>(
        '/Appointments/child/$childId',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (status != null && status.trim().isNotEmpty) 'status': status,
          if (fromDate != null && fromDate.trim().isNotEmpty)
            'fromDate': fromDate,
          if (toDate != null && toDate.trim().isNotEmpty) 'toDate': toDate,
        },
        fromJson: (json) => PagedResult.fromJson(
          json as Map<String, dynamic>,
          (itemJson) => Appointment.fromJson(itemJson),
        ),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Appointment> getAppointmentById({
    required String appointmentId,
  }) async {
    try {
      return await _apiClient.get<Appointment>(
        '/Appointments/$appointmentId',
        fromJson: (json) => Appointment.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Appointment> createAppointment({
    required String childId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) async {
    try {
      return await _apiClient.post<Appointment>(
        '/Appointments',
        data: {
          'childId': childId,
          'scheduledAtUtc': scheduledAtUtc.toUtc().toIso8601String(),
          'durationMinutes': durationMinutes,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes,
        },
        fromJson: (json) => Appointment.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<Appointment> updateAppointment({
    required String appointmentId,
    DateTime? scheduledAtUtc,
    int? durationMinutes,
    String? notes,
    AppointmentStatus? status,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (scheduledAtUtc != null) {
        body['scheduledAtUtc'] = scheduledAtUtc.toUtc().toIso8601String();
      }

      if (durationMinutes != null) {
        body['durationMinutes'] = durationMinutes;
      }

      if (notes != null && notes.trim().isNotEmpty) {
        body['notes'] = notes;
      }

      if (status != null) {
        body['status'] = status.value;
      }

      return await _apiClient.put<Appointment>(
        '/Appointments/$appointmentId',
        data: body,
        fromJson: (json) => Appointment.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> cancelAppointment({
    required String appointmentId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) async {
    try {
      await updateAppointment(
        appointmentId: appointmentId,
        scheduledAtUtc: scheduledAtUtc.toUtc(),
        durationMinutes: durationMinutes,
        notes: notes,
        status: AppointmentStatus.cancelled,
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

  Future<void> completeAppointment({
    required String appointmentId,
    required DateTime scheduledAtUtc,
    required int durationMinutes,
    String? notes,
  }) async {
    try {
      await updateAppointment(
        appointmentId: appointmentId,
        scheduledAtUtc: scheduledAtUtc.toUtc(),
        durationMinutes: durationMinutes,
        notes: notes,
        status: AppointmentStatus.completed,
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
