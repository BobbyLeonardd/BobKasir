import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PushNotificationMessage {
  final String? messageId;
  final String? title;
  final String? body;
  final Map<String, String> data;

  const PushNotificationMessage({
    this.messageId,
    this.title,
    this.body,
    this.data = const {},
  });

  factory PushNotificationMessage.fromRemoteMessage(RemoteMessage msg) {
    final mappedData = <String, String>{};
    msg.data.forEach((key, value) {
      mappedData[key] = value?.toString() ?? '';
    });
    return PushNotificationMessage(
      messageId: msg.messageId,
      title: msg.notification?.title ?? mappedData['title'],
      body: msg.notification?.body ?? mappedData['body'],
      data: mappedData,
    );
  }
}

class PushNotifStatus {
  final bool isAvailable;
  final String? token;
  final String? reason;

  const PushNotifStatus({
    required this.isAvailable,
    this.token,
    this.reason,
  });
}

/// Abstract port for Firebase Cloud Messaging initialization and message streams.
abstract class PushNotifPort {
  Future<PushNotifStatus> tryInit();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;
  Stream<PushNotificationMessage> get onForegroundMessage;
  Stream<PushNotificationMessage> get onMessageOpenedApp;
  Future<PushNotificationMessage?> getInitialMessage();
  Future<void> dispose();
}

/// Safe FCM wrapper that guards against absent `google-services.json`,
/// `[core/no-app]`, `MissingPluginException`, and offline environments.
class FirebasePushNotifPort implements PushNotifPort {
  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();
  final StreamController<PushNotificationMessage> _foregroundController =
      StreamController<PushNotificationMessage>.broadcast();
  final StreamController<PushNotificationMessage> _openedAppController =
      StreamController<PushNotificationMessage>.broadcast();

  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _msgSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  bool _isAvailable = false;
  bool _listenersAttached = false;
  PushNotifStatus? _lastStatus;

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<PushNotificationMessage> get onForegroundMessage =>
      _foregroundController.stream;

  @override
  Stream<PushNotificationMessage> get onMessageOpenedApp =>
      _openedAppController.stream;

  @override
  Future<PushNotifStatus> tryInit() async {
    if (_lastStatus != null && _isAvailable) {
      return _lastStatus!;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      if (Firebase.apps.isEmpty) {
        return _markUnavailable(
          'Aplikasi Firebase default belum terkonfigurasi.',
        );
      }

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      // Backend firebase-admin sendEachForMulticast requires the FCM device token.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();

      if (!_listenersAttached) {
        _listenersAttached = true;
        // ignore: deprecated_member_use
        _tokenSub = messaging.onTokenRefresh.listen((t) {
          if (!_tokenRefreshController.isClosed) {
            _tokenRefreshController.add(t);
          }
        });
        _msgSub = FirebaseMessaging.onMessage.listen((msg) {
          if (!_foregroundController.isClosed) {
            _foregroundController.add(
              PushNotificationMessage.fromRemoteMessage(msg),
            );
          }
        });
        _openedSub = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
          if (!_openedAppController.isClosed) {
            _openedAppController.add(
              PushNotificationMessage.fromRemoteMessage(msg),
            );
          }
        });
      }

      _isAvailable = true;
      _lastStatus = PushNotifStatus(isAvailable: true, token: token);
      return _lastStatus!;
    } on FirebaseException catch (e) {
      return _markUnavailable(e.message ?? 'Firebase tidak tersedia (${e.code}).');
    } on MissingPluginException {
      return _markUnavailable('Plugin Firebase Messaging tidak tersedia.');
    } on PlatformException catch (e) {
      return _markUnavailable(e.message ?? 'Platform Firebase tidak tersedia.');
    } on FlutterError catch (e) {
      return _markUnavailable('Binding Flutter belum siap untuk Firebase: ${e.message}');
    } on UnimplementedError {
      return _markUnavailable('Firebase Messaging belum didukung di platform ini.');
    } on UnsupportedError {
      return _markUnavailable('Firebase Messaging tidak didukung di platform ini.');
    } on Exception catch (e) {
      return _markUnavailable('Inisialisasi notifikasi push dilewati: $e');
    }
  }

  PushNotifStatus _markUnavailable(String reason) {
    _isAvailable = false;
    _lastStatus = PushNotifStatus(isAvailable: false, reason: reason);
    return _lastStatus!;
  }

  @override
  Future<String?> getToken() async {
    if (!_isAvailable) return null;
    try {
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } on FirebaseException {
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FlutterError {
      return null;
    } on UnimplementedError {
      return null;
    } on UnsupportedError {
      return null;
    }
  }

  @override
  Future<PushNotificationMessage?> getInitialMessage() async {
    if (!_isAvailable) return null;
    try {
      final msg = await FirebaseMessaging.instance.getInitialMessage();
      if (msg == null) return null;
      return PushNotificationMessage.fromRemoteMessage(msg);
    } on FirebaseException {
      return null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FlutterError {
      return null;
    } on UnimplementedError {
      return null;
    } on UnsupportedError {
      return null;
    }
  }

  @override
  Future<void> dispose() async {
    await _tokenSub?.cancel();
    await _msgSub?.cancel();
    await _openedSub?.cancel();
    await _tokenRefreshController.close();
    await _foregroundController.close();
    await _openedAppController.close();
  }
}

final pushNotifPortProvider = Provider<PushNotifPort>((ref) {
  final port = FirebasePushNotifPort();
  ref.onDispose(() {
    unawaited(port.dispose());
  });
  return port;
});
