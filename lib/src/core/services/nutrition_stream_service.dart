import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

// User is accessed via SessionService, no direct import needed
import '../errors/api_exceptions.dart';
import '../network/endpoints/api_endpoints.dart';
import '../services/session_service.dart';

/// SSE event types from nutrition stream
class NutritionStreamEvent {
  const NutritionStreamEvent({
    required this.type,
    this.recordId,
    this.status,
    this.progress,
    this.isCompleted,
    this.message,
    this.record,
  });

  final String type; // 'connected', 'nutrition_update', etc.
  final String? recordId;
  final String? status; // 'pending', 'processing', 'completed', 'failed'
  final int? progress; // 0-100
  final bool? isCompleted;
  final String? message;
  final Map<String, dynamic>? record; // Full nutrition record when completed

  factory NutritionStreamEvent.fromJson(Map<String, dynamic> json) {
    return NutritionStreamEvent(
      type: json['type']?.toString() ?? '',
      recordId: json['recordId']?.toString(),
      status: json['status']?.toString(),
      progress: json['progress'] as int?,
      isCompleted: json['isCompleted'] as bool?,
      message: json['message']?.toString(),
      record: json['record'] as Map<String, dynamic>?,
    );
  }
}

@lazySingleton
class NutritionStreamService {
  NutritionStreamService(this._dio, this._sessionService);

  final Dio _dio;
  final SessionService _sessionService;
  CancelToken? _cancelToken;
  StreamController<NutritionStreamEvent>? _controller;

  /// Opens SSE connection and returns stream of nutrition updates
  Stream<NutritionStreamEvent> openStream() {
    if (_controller != null && !_controller!.isClosed) {
      return _controller!.stream;
    }

    _controller = StreamController<NutritionStreamEvent>.broadcast();
    _cancelToken = CancelToken();

    _startStreaming();

    return _controller!.stream;
  }

  void _startStreaming() async {
    try {
      final user = await _sessionService.getUser();
      if (user == null || user.spikeToken.isEmpty) {
        _controller?.addError(
          UnauthorisedException(
            401,
            'User not authenticated',
            RequestOptions(path: ApiEndpoints.nutritionStream),
          ),
        );
        return;
      }

      final response = await _dio.get(
        ApiEndpoints.nutritionStream,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Accept': 'text/event-stream',
            'x-spike-token': user.spikeToken,
          },
        ),
        cancelToken: _cancelToken,
      );

      if (response.data is! ResponseBody) {
        _controller?.addError(
          ParsingException(
            message: 'Invalid SSE response format',
            requestOptions: response.requestOptions,
          ),
        );
        return;
      }

      final stream = response.data as ResponseBody;
      String buffer = '';
      String currentData = '';

      stream.stream.listen(
        (chunk) {
          buffer += utf8.decode(chunk);
          
          // Process complete lines
          while (buffer.contains('\n')) {
            final newlineIndex = buffer.indexOf('\n');
            final line = buffer.substring(0, newlineIndex);
            buffer = buffer.substring(newlineIndex + 1);

            // Empty line indicates end of event - process accumulated data
            if (line.trim().isEmpty) {
              if (currentData.isNotEmpty) {
                _processDataLine(currentData.trim());
                currentData = '';
              }
              continue;
            }

            // Handle heartbeat
            if (line.trim() == ': heartbeat') {
              // Heartbeat received, connection is alive
              continue;
            }

            // Accumulate data lines (SSE can have multiple data: lines per event)
            if (line.startsWith('data: ')) {
              final dataContent = line.substring(6); // Remove 'data: ' prefix
              if (currentData.isNotEmpty) {
                currentData += '\n'; // Join multiple data lines with newline
              }
              currentData += dataContent;
            }
          }
          
          // If buffer still has content but no newline, it's an incomplete line
          // Keep it in buffer for next chunk
        },
        onError: (error) {
          _controller?.addError(
            UnknownException(message: 'Stream error: $error'),
          );
        },
        onDone: () {
          // Process any remaining data
          if (currentData.isNotEmpty) {
            _processDataLine(currentData.trim());
          }
          _controller?.close();
        },
        cancelOnError: false,
      );
    } catch (error) {
      _controller?.addError(
        UnknownException(message: 'Failed to open stream: $error'),
      );
    }
  }

  void _processDataLine(String jsonStr) {
    if (jsonStr.isEmpty) return;
    
    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      final event = NutritionStreamEvent.fromJson(json);
      _controller?.add(event);

      // Close stream if final status received
      if (event.isCompleted == true) {
        close();
      }
    } catch (e) {
      // Log parsing errors for debugging but don't break the stream
      // Skip invalid JSON lines
    }
  }

  void close() {
    _cancelToken?.cancel();
    _controller?.close();
    _controller = null;
    _cancelToken = null;
  }
}

