import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/cubit/realtime/realtime_events_cubit.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';

class SignalRService {
  static final SignalRService _instance = SignalRService._internal();

  HubConnection? _connection;
  final AuthStorage _authStorage = AuthStorage();
  RealTimeEventsCubit? _realtimeCubit;

  bool _isConnected = false;
  bool _isConnecting = false;
  bool _isDisconnecting = false;
  String? _activeChildId;
  String? _desiredChildId;
  final Set<String> _joinedChildGroupIds = {};
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;
  static const int _baseReconnectDelaySeconds = 3;

  final _messageStreamController =
      StreamController<Map<String, dynamic>>.broadcast();

  final _sessionAnalyzedStreamController =
      StreamController<Map<String, dynamic>>.broadcast();

  final _connectionStatusStreamController = StreamController<bool>.broadcast();

  factory SignalRService() => _instance;

  SignalRService._internal();

  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;

  Stream<Map<String, dynamic>> get messageStream =>
      _messageStreamController.stream;

  Stream<Map<String, dynamic>> get sessionAnalyzedStream =>
      _sessionAnalyzedStreamController.stream;

  Stream<bool> get connectionStatusStream =>
      _connectionStatusStreamController.stream;

  /// Wire this service to the RealTimeEventsCubit so hub messages
  /// are automatically dispatched into the BLoC layer.
  void setRealtimeCubit(RealTimeEventsCubit cubit) {
    _realtimeCubit = cubit;

    // Forward message stream → cubit
    messageStream.listen((payload) {
      try {
        _realtimeCubit?.onMessageReceived(
          MessageReceivedEvent(
            messageId: payload['id']?.toString() ?? '',
            childId: payload['childId']?.toString() ?? '',
            senderId: payload['senderUserId']?.toString() ?? '',
            content: payload['content']?.toString() ?? '',
            sentAtUtc:
                DateTime.tryParse(payload['sentAtUtc']?.toString() ?? '') ??
                    DateTime.now().toUtc(),
          ),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('❌ [SignalR] Error forwarding message to cubit: $e');
        }
      }
    });

    // Forward session analyzed stream → cubit
    sessionAnalyzedStream.listen((payload) {
      try {
        _realtimeCubit?.onSessionAnalyzed(
          SessionAnalyzedEvent(
            sessionId: payload['sessionId']?.toString() ?? '',
            childId: payload['childId']?.toString() ?? '',
            completionPercentage:
                (payload['completionPercentage'] as num?)?.toDouble() ?? 0,
            analysis: (payload['analysis'] is List)
                ? (payload['analysis'] as List)
                    .map((e) => e.toString())
                    .toList()
                : <String>[],
            analyzedAtUtc:
                DateTime.tryParse(payload['analyzedAtUtc']?.toString() ?? '') ??
                    DateTime.now().toUtc(),
          ),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint(
              '❌ [SignalR] Error forwarding session analyzed to cubit: $e');
        }
      }
    });

    if (kDebugMode) {
      debugPrint('✅ [SignalR] RealTimeEventsCubit wired successfully');
    }
  }

  Future<void> connect() async {
    if (_isConnected || _isConnecting) return;

    await _authStorage.ensureReady();

    final token = _authStorage.getAccessToken();
    final hubUrl = AppConfig.current.signalRHubUrl;

    if (token == null || token.isEmpty) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Connection failed: Missing access token');
      }
      return;
    }

    if (hubUrl.isEmpty) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Connection failed: Invalid hub URL');
      }
      return;
    }

    _isConnecting = true;
    _connectionStatusStreamController.add(false);

    try {
      if (kDebugMode) {
        debugPrint('🔗 [SignalR] Hub URL: $hubUrl');
        debugPrint('🔗 [SignalR] Connecting with accessTokenFactory...');
      }

      // Build connection using signalr_netcore HubConnectionBuilder.
      // accessTokenFactory is the correct way to send JWT to ASP.NET Core SignalR.
      // The library automatically handles:
      //   - HTTP requests: Authorization: Bearer <token> header
      //   - WebSocket: ?access_token=<token> query parameter
      _connection = HubConnectionBuilder()
          .withUrl(
            hubUrl,
            options: HttpConnectionOptions(
              accessTokenFactory: () async {
                await _authStorage.ensureReady();
                return _authStorage.getAccessToken() ?? '';
              },
              // Let the library negotiate the best transport
            ),
          )
          .withAutomaticReconnect(
            retryDelays: _buildRetryDelays(),
          )
          .build();

      // ── Register hub method handlers ──────────────────────────────

      _connection!.on('ReceiveMessage', (arguments) {
        _handleHubMessage('ReceiveMessage', arguments);
      });

      _connection!.on('SessionAnalyzed', (arguments) {
        _handleHubMessage('SessionAnalyzed', arguments);
      });

      // ── Connection lifecycle callbacks ────────────────────────────

      _connection!.onclose(({error}) {
        if (kDebugMode) {
          debugPrint('⚠️ [SignalR] Connection closed: $error');
        }
        _isConnected = false;
        _isConnecting = false;
        if (_activeChildId != null) {
          _desiredChildId = _activeChildId;
        }
        _activeChildId = null;
        _joinedChildGroupIds.clear();
        _connectionStatusStreamController.add(false);
        if (!_isDisconnecting) {
          _scheduleReconnect();
        }
      });

      _connection!.onreconnecting(({error}) {
        if (kDebugMode) {
          debugPrint('🔄 [SignalR] Reconnecting: $error');
        }
        _isConnected = false;
        if (_activeChildId != null) {
          _desiredChildId = _activeChildId;
        }
        _activeChildId = null;
        _joinedChildGroupIds.clear();
        _connectionStatusStreamController.add(false);
      });

      _connection!.onreconnected(({connectionId}) {
        if (kDebugMode) {
          debugPrint(
              '✅ [SignalR] Reconnected with connectionId: $connectionId');
        }
        _isConnected = true;
        _isConnecting = false;
        _reconnectAttempts = 0;
        _connectionStatusStreamController.add(true);

        final childIdToRejoin = _desiredChildId;
        if (childIdToRejoin != null) {
          joinChildGroup(childIdToRejoin);
        }
      });

      // ── Start connection ─────────────────────────────────────────

      await _connection!.start();

      if (kDebugMode) {
        debugPrint('✅ [SignalR] Connection established successfully');
      }

      _isConnected = true;
      _isConnecting = false;
      _reconnectAttempts = 0;
      _connectionStatusStreamController.add(true);

      final childIdToJoin = _desiredChildId;
      if (childIdToJoin != null) {
        if (kDebugMode) {
          debugPrint('🔗 [SignalR] Joining child group: $childIdToJoin');
        }
        await joinChildGroup(childIdToJoin);
      }
    } on Exception catch (e) {
      _handleConnectionError(e);
    }
  }

  /// Build exponential backoff retry delays for withAutomaticReconnect.
  List<int> _buildRetryDelays() {
    // Delays in milliseconds: 0, 2s, 5s, 10s, 20s, 30s, 30s, 30s...
    return List.generate(
      _maxReconnectAttempts,
      (i) => min(_baseReconnectDelaySeconds * pow(2, i).toInt(), 30) * 1000,
    );
  }

  void _handleHubMessage(String methodName, List<Object?>? arguments) {
    if (kDebugMode) {
      debugPrint('📨 [SignalR] Received hub message: $methodName');
      debugPrint('📨 [SignalR] Arguments: $arguments');
    }

    try {
      final payload = _normalizePayload(arguments);

      if (methodName == 'ReceiveMessage') {
        if (kDebugMode) {
          debugPrint('💬 [SignalR] Processing ReceiveMessage');
        }
        _messageStreamController.add(payload);
      } else if (methodName == 'SessionAnalyzed') {
        if (kDebugMode) {
          debugPrint('📊 [SignalR] Processing SessionAnalyzed');
        }
        _sessionAnalyzedStreamController.add(payload);
      } else {
        if (kDebugMode) {
          debugPrint('⚠️ [SignalR] Unknown method: $methodName');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Error parsing hub message: $e');
        debugPrint('❌ [SignalR] Stack trace: ${StackTrace.current}');
      }
    }
  }

  void _handleConnectionError(Exception error) {
    if (kDebugMode) {
      debugPrint('❌ [SignalR] Connection error: ${error.toString()}');
      debugPrint('❌ [SignalR] Error type: ${error.runtimeType}');

      if (error.toString().contains('negotiation') ||
          error.toString().contains('negotiate')) {
        debugPrint('❌ [SignalR] NEGOTIATION FAILED - Possible causes:');
        debugPrint('   1. Token expired or invalid');
        debugPrint('   2. Backend CORS not configured for this client');
        debugPrint(
            '   3. Backend missing JwtBearerEvents.OnMessageReceived for query string token');
        debugPrint('   4. Hub URL unreachable or incorrect');
      }
    }

    _isConnected = false;
    _isConnecting = false;
    _connectionStatusStreamController.add(false);
    _scheduleReconnect();
  }

  Map<String, dynamic> _normalizePayload(dynamic message) {
    if (message is Map<String, dynamic>) {
      return message;
    }

    if (message is String) {
      try {
        final decoded = jsonDecode(message);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('❌ [SignalR] Failed to decode JSON string: $e');
        }
      }
    }

    if (message is List && message.isNotEmpty) {
      final first = message.first;

      if (first is Map<String, dynamic>) {
        return first;
      }

      if (first is String) {
        try {
          final decoded = jsonDecode(first);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('❌ [SignalR] Failed to decode JSON from list: $e');
          }
        }
      }
    }

    return {'raw': message.toString()};
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();

    if (_reconnectAttempts >= _maxReconnectAttempts) {
      if (kDebugMode) {
        debugPrint(
            '❌ [SignalR] Max reconnection attempts reached ($_maxReconnectAttempts)');
      }
      return;
    }

    _reconnectAttempts++;
    final delaySeconds = _baseReconnectDelaySeconds *
        min(pow(2, _reconnectAttempts - 1).toInt(), 32).toInt();

    if (kDebugMode) {
      debugPrint(
          '⏱️ [SignalR] Scheduling reconnect in ${delaySeconds}s (attempt $_reconnectAttempts/$_maxReconnectAttempts)');
    }

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () async {
      if (!_isConnected && !_isConnecting) {
        if (kDebugMode) {
          debugPrint('🔄 [SignalR] Attempting reconnect...');
        }
        await connect();
      }
    });
  }

  Future<void> disconnect() async {
    if (kDebugMode) {
      debugPrint('🔗 [SignalR] Disconnecting...');
    }

    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;
    _isDisconnecting = true;

    if (_connection == null) {
      if (kDebugMode) {
        debugPrint('⚠️ [SignalR] No connection to disconnect');
      }
      _isDisconnecting = false;
      return;
    }

    try {
      await _connection!.stop();
      if (kDebugMode) {
        debugPrint('✅ [SignalR] Disconnected successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ [SignalR] Error during disconnect: $e');
      }
    }

    _isConnected = false;
    _isConnecting = false;
    _isDisconnecting = false;
    _activeChildId = null;
    _desiredChildId = null;
    _joinedChildGroupIds.clear();
    _reconnectTimer?.cancel();
    _connectionStatusStreamController.add(false);
  }

  Future<void> joinChildGroup(String childId) async {
    final normalizedChildId = childId.trim();
    if (normalizedChildId.isEmpty) return;

    _desiredChildId = normalizedChildId;

    if (_connection == null ||
        _connection!.state != HubConnectionState.Connected) {
      if (kDebugMode) {
        debugPrint(
            '⚠️ [SignalR] Cannot join group - not connected. Queue child: $normalizedChildId');
      }
      return;
    }

    if (_activeChildId == normalizedChildId) {
      if (kDebugMode) {
        debugPrint('⚠️ [SignalR] Already in child group: $normalizedChildId');
      }
      return;
    }

    try {
      // Leave previous group first
      if (_activeChildId != null && _activeChildId != normalizedChildId) {
        if (kDebugMode) {
          debugPrint(
              '🔗 [SignalR] Leaving previous child group: $_activeChildId');
        }
        await _connection!.invoke(
          'LeaveChildConversation',
          args: <Object>[_activeChildId!],
        );
      }

      if (kDebugMode) {
        debugPrint('🔗 [SignalR] Joining child group: $normalizedChildId');
      }

      await _connection!.invoke(
        'JoinChildConversation',
        args: <Object>[normalizedChildId],
      );

      _activeChildId = normalizedChildId;

      if (kDebugMode) {
        debugPrint(
            '✅ [SignalR] Successfully joined child group: $normalizedChildId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '❌ [SignalR] Error joining child group $normalizedChildId: $e');
      }
    }
  }

  Future<void> leaveChildGroup(String childId) async {
    final normalizedChildId = childId.trim();
    if (normalizedChildId.isEmpty) return;

    if (_desiredChildId == normalizedChildId) {
      _desiredChildId = null;
    }

    if (_connection == null ||
        _connection!.state != HubConnectionState.Connected) {
      if (kDebugMode) {
        debugPrint('⚠️ [SignalR] Cannot leave group - not connected');
      }
      return;
    }

    try {
      if (kDebugMode) {
        debugPrint('🔗 [SignalR] Leaving child group: $normalizedChildId');
      }

      await _connection!.invoke(
        'LeaveChildConversation',
        args: <Object>[normalizedChildId],
      );

      if (_activeChildId == normalizedChildId) {
        _activeChildId = null;
      }

      if (kDebugMode) {
        debugPrint(
            '✅ [SignalR] Successfully left child group: $normalizedChildId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
            '❌ [SignalR] Error leaving child group $normalizedChildId: $e');
      }
    }
  }

  Future<void> joinChildConversationGroup(String childId) async {
    if (_connection == null ||
        _connection!.state != HubConnectionState.Connected) {
      if (kDebugMode) {
        debugPrint(
            '⚠️ [SignalR] Cannot join group (tab) - not connected: $childId');
      }
      return;
    }

    if (_joinedChildGroupIds.contains(childId)) {
      return;
    }

    try {
      if (kDebugMode) {
        debugPrint('🔗 [SignalR] Joining child group (tab): $childId');
      }

      await _connection!.invoke(
        'JoinChildConversation',
        args: <Object>[childId],
      );

      _joinedChildGroupIds.add(childId);

      if (kDebugMode) {
        debugPrint(
            '✅ [SignalR] Successfully joined child group (tab): $childId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Error joining child group (tab) $childId: $e');
      }
    }
  }

  Future<void> leaveChildConversationGroup(String childId) async {
    if (_connection == null ||
        _connection!.state != HubConnectionState.Connected) {
      return;
    }

    try {
      if (kDebugMode) {
        debugPrint('🔗 [SignalR] Leaving child group (tab): $childId');
      }

      await _connection!.invoke(
        'LeaveChildConversation',
        args: <Object>[childId],
      );

      _joinedChildGroupIds.remove(childId);

      if (kDebugMode) {
        debugPrint('✅ [SignalR] Successfully left child group (tab): $childId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Error leaving child group (tab) $childId: $e');
      }
    }
  }

  Future<void> sendMessage({
    required String childId,
    required String message,
  }) async {
    if (_connection == null ||
        _connection!.state != HubConnectionState.Connected) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Cannot send message - not connected');
      }
      throw ApiError(
        title: 'SignalR not connected',
        status: 500,
        errors: ['Cannot send realtime message'],
      );
    }

    try {
      if (kDebugMode) {
        debugPrint('📨 [SignalR] Sending message to $childId');
      }

      await _connection!.invoke(
        'SendMessage',
        args: <Object>[childId, message],
      );

      if (kDebugMode) {
        debugPrint('✅ [SignalR] Message sent successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ [SignalR] Error sending message: $e');
      }
      rethrow;
    }
  }

  Future<void> updateAccessToken(String newAccessToken) async {
    if (kDebugMode) {
      debugPrint('🔄 [SignalR] Updating access token');
    }

    await _authStorage.saveAccessToken(newAccessToken);

    // accessTokenFactory will automatically pick up the new token
    // on the next request. If we're connected, reconnect to
    // re-negotiate with the new token.
    if (_isConnected || _isConnecting) {
      if (kDebugMode) {
        debugPrint('🔄 [SignalR] Reconnecting with new token');
      }
      await disconnect();
      await Future.delayed(const Duration(milliseconds: 500));
      await connect();
    }
  }

  Future<void> dispose() async {
    if (kDebugMode) {
      debugPrint('🗑️ [SignalR] Disposing service');
    }

    _reconnectTimer?.cancel();
    await disconnect();
    await _messageStreamController.close();
    await _sessionAnalyzedStreamController.close();
    await _connectionStatusStreamController.close();

    if (kDebugMode) {
      debugPrint('✅ [SignalR] Service disposed');
    }
  }
}
