import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config/app_config.dart';

/// Representation of a real-time event received from the BobKasir backend.
class SocketEvent {
  final String event;
  final dynamic data;
  final DateTime receivedAt;

  SocketEvent({
    required this.event,
    this.data,
    DateTime? receivedAt,
  }) : receivedAt = receivedAt ?? DateTime.now();

  @override
  String toString() => 'SocketEvent(event: $event, data: $data, receivedAt: $receivedAt)';
}

/// Abstract contract for real-time WebSocket communication.
abstract class SocketService {
  /// All 14 real-time server events emitted by BobKasir backend.
  static const List<String> serverEvents = [
    'catalog:updated',
    'order:updated',
    'order:cancelled',
    'cancel_request:created',
    'cancel_request:decided',
    'reservation:updated',
    'settings:updated',
    'receipt_settings:updated',
    'store:pending_deletion',
    'shift:updated',
    'shift:closed',
    'device:revoked',
    'subscription:updated',
    'sync:updated',
  ];

  factory SocketService({AppConfig? appConfig}) = DefaultSocketService;

  void connect({String? baseUrl, required String accessToken});

  void disconnect();

  Stream<SocketEvent> get events;

  bool get isConnected;

  void dispose();
}

/// Default implementation of [SocketService] using `socket_io_client`.
class DefaultSocketService implements SocketService {
  final AppConfig? appConfig;
  final StreamController<SocketEvent> _eventController =
      StreamController<SocketEvent>.broadcast();

  io.Socket? _socket;
  bool _isConnected = false;

  DefaultSocketService({this.appConfig});

  @override
  Stream<SocketEvent> get events => _eventController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  void connect({String? baseUrl, required String accessToken}) {
    disconnect();

    final targetUrl = baseUrl ?? appConfig?.apiBaseUrl ?? 'http://10.0.2.2:3000';

    final options = io.OptionBuilder()
        .setTransports(['websocket'])
        .enableAutoConnect()
        .enableReconnection()
        .setReconnectionDelay(1000)
        .setReconnectionDelayMax(5000)
        .setAuth({'token': accessToken})
        .setExtraHeaders({'Authorization': 'Bearer $accessToken'})
        .build();

    final socket = io.io(targetUrl, options);

    socket.onConnect((_) {
      _isConnected = true;
    });

    socket.onDisconnect((_) {
      _isConnected = false;
    });

    socket.onConnectError((_) {
      _isConnected = false;
    });

    for (final eventName in SocketService.serverEvents) {
      socket.on(eventName, (data) {
        if (!_eventController.isClosed) {
          _eventController.add(SocketEvent(event: eventName, data: data));
        }
      });
    }

    _socket = socket;
  }

  @override
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
    _isConnected = false;
  }

  @override
  void dispose() {
    disconnect();
    _eventController.close();
  }
}
