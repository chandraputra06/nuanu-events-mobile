import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:onboard_mobile/core/constants/api_constants.dart';
import 'package:onboard_mobile/core/network/api_exception.dart';
import 'package:onboard_mobile/features/events/data/models/event_model.dart';

class EventRepository {
  const EventRepository(this._dio);

  static const maxImageBytes = 2 * 1024 * 1024;

  final Dio _dio;

  Future<List<EventModel>> getEvents({String? category, EventStatus? status}) =>
      guardApi(() async {
        final trimmed = category?.trim() ?? '';
        final response = await _dio.get<Map<String, dynamic>>(
          ApiConstants.events,
          queryParameters: {
            if (trimmed.isNotEmpty) 'category': trimmed,
            if (status != null) 'status': status.value,
          },
        );
        return (response.data!['data'] as List<dynamic>)
            .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  Future<EventModel> createEvent(EventRequest request) => guardApi(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.events,
      data: request.toJson(),
    );
    return _event(response);
  });

  Future<EventModel> updateEvent(String id, EventRequest request) =>
      guardApi(() async {
        final response = await _dio.put<Map<String, dynamic>>(
          '${ApiConstants.events}/$id',
          data: request.toJson(),
        );
        return _event(response);
      });

  Future<void> deleteEvent(String id) =>
      guardApi(() => _dio.delete<dynamic>('${ApiConstants.events}/$id'));

  Future<String> uploadImage({
    required Uint8List bytes,
    required String filename,
    void Function(double progress)? onProgress,
  }) async {
    if (bytes.length > maxImageBytes) {
      throw const ApiException('Ukuran gambar maksimal 2 MB.');
    }
    return guardApi(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.uploadImage,
        data: FormData.fromMap({
          'image': MultipartFile.fromBytes(bytes, filename: filename),
        }),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
      final data = response.data!['data'] as Map<String, dynamic>;
      return data['url'] as String;
    });
  }

  EventModel _event(Response<Map<String, dynamic>> response) =>
      EventModel.fromJson(response.data!['data'] as Map<String, dynamic>);
}
