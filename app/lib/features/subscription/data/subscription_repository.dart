import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/platform/device_info_port.dart';
import '../../../core/platform/export_service.dart';
import '../../auth/data/auth_repository.dart';

class SubscriptionPlanOption {
  final String id;
  final String title;
  final int price;
  final String durationLabel;
  final String? badgeText;
  final String description;

  const SubscriptionPlanOption({
    required this.id,
    required this.title,
    required this.price,
    required this.durationLabel,
    this.badgeText,
    required this.description,
  });

  static const weekly = SubscriptionPlanOption(
    id: 'weekly',
    title: 'Paket Mingguan',
    price: 45000,
    durationLabel: '7 hari',
    description: 'Cocok untuk operasional mingguan fleksibel semua fitur.',
  );

  static const monthly = SubscriptionPlanOption(
    id: 'monthly',
    title: 'Paket Bulanan',
    price: 150000,
    durationLabel: '30 hari',
    badgeText: 'Hemat 22%',
    description: 'Pilihan terbaik UMKM dengan akses penuh 30 hari.',
  );

  static const List<SubscriptionPlanOption> paidPlans = [weekly, monthly];
}

class SubscriptionInfo {
  final String plan;
  final String status;
  final String? trialStartedAt;
  final String? expiresAt;
  final String? graceEndsAt;
  final int daysRemaining;
  final bool isGrace;
  final bool isLocked;
  final String? subscriptionToken;

  const SubscriptionInfo({
    required this.plan,
    required this.status,
    this.trialStartedAt,
    this.expiresAt,
    this.graceEndsAt,
    required this.daysRemaining,
    required this.isGrace,
    required this.isLocked,
    this.subscriptionToken,
  });

  factory SubscriptionInfo.fromJson(
    Map<String, dynamic> subJson, {
    String? token,
  }) {
    return SubscriptionInfo(
      plan: (subJson['plan'] ?? 'trial').toString(),
      status: (subJson['status'] ?? 'trial').toString(),
      trialStartedAt: subJson['trialStartedAt']?.toString(),
      expiresAt: subJson['expiresAt']?.toString(),
      graceEndsAt: subJson['graceEndsAt']?.toString(),
      daysRemaining: (subJson['daysRemaining'] as num?)?.toInt() ?? 0,
      isGrace: subJson['isGrace'] == true,
      isLocked: subJson['isLocked'] == true,
      subscriptionToken: token,
    );
  }
}

class SubscriptionPaymentRecord {
  final String id;
  final String storeId;
  final String invoiceNumber;
  final String plan;
  final int amount;
  final String status;
  final String? referenceNo;
  final String qrisString;
  final String? qrisUrl;
  final DateTime expiresAt;
  final DateTime? paidAt;
  final DateTime createdAt;

  const SubscriptionPaymentRecord({
    required this.id,
    required this.storeId,
    required this.invoiceNumber,
    required this.plan,
    required this.amount,
    required this.status,
    this.referenceNo,
    required this.qrisString,
    this.qrisUrl,
    required this.expiresAt,
    this.paidAt,
    required this.createdAt,
  });

  bool get isPaid => status.toLowerCase() == 'paid';

  factory SubscriptionPaymentRecord.fromJson(Map<String, dynamic> json) {
    final expiresRaw = json['expiresAt']?.toString();
    final paidRaw = json['paidAt']?.toString();
    final createdRaw = json['createdAt']?.toString();

    return SubscriptionPaymentRecord(
      id: (json['id'] ?? '').toString(),
      storeId: (json['storeId'] ?? '').toString(),
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      plan: (json['plan'] ?? 'monthly').toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'pending').toString(),
      referenceNo: json['referenceNo']?.toString(),
      qrisString:
          (json['qrisString'] ?? json['qrString'] ?? json['qrContent'] ?? '')
              .toString(),
      qrisUrl: json['qrisUrl']?.toString(),
      expiresAt: expiresRaw != null
          ? DateTime.parse(expiresRaw).toUtc()
          : DateTime.now().toUtc().add(const Duration(minutes: 15)),
      paidAt: paidRaw != null ? DateTime.tryParse(paidRaw)?.toUtc() : null,
      createdAt: createdRaw != null
          ? DateTime.tryParse(createdRaw)?.toUtc() ?? DateTime.now().toUtc()
          : DateTime.now().toUtc(),
    );
  }
}

Map<String, dynamic> _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return <String, dynamic>{};
}

class SubscriptionRepository {
  final ApiClient apiClient;
  final AppDatabase db;
  final ExportService exportService;
  final DeviceInfoPort? deviceInfoPort;
  final DateTime Function() clock;

  SubscriptionRepository({
    required this.apiClient,
    required this.db,
    required this.exportService,
    this.deviceInfoPort,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  Future<SubscriptionInfo> fetchCurrentSubscription() async {
    try {
      final res = await apiClient.get<dynamic>('/api/subscriptions/current');
      final map = _asMap(res.data);
      final subMap = _asMap(map['subscription']);
      final token = map['subscriptionToken']?.toString();
      final info = SubscriptionInfo.fromJson(subMap, token: token);

      final nowUtc = clock().toUtc();
      final nowIso = nowUtc.toIso8601String();
      final existing =
          await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
      if (existing != null) {
        await db.upsertSession(
          LocalSessionsCompanion(
            id: Value(existing.id),
            subscriptionToken: token != null && token.isNotEmpty
                ? Value(token)
                : const Value.absent(),
            subscriptionPlan: Value(info.plan),
            subscriptionStatus: Value(info.status),
            trialEndsAtIso: Value(info.plan == 'trial' ? info.expiresAt : null),
            currentPeriodEndsAtIso:
                Value(info.plan == 'trial' ? null : info.expiresAt),
            graceEndsAtIso: Value(info.graceEndsAt),
            lastServerTimeIso: Value(nowIso),
            lastOnlineAtIso: Value(nowIso),
            lastObservedWallIso: Value(nowIso),
            updatedAt: Value(nowUtc),
          ),
        );
      }

      return info;
    } catch (e) {
      throw AuthFriendlyException(
        code: 'SUBSCRIPTION_FETCH_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<List<SubscriptionPaymentRecord>> fetchPayments() async {
    try {
      final res = await apiClient.get<dynamic>('/api/subscriptions/payments');
      final map = _asMap(res.data);
      final rawList = map['payments'];
      if (rawList is! List) return const [];
      return rawList
          .map((item) => SubscriptionPaymentRecord.fromJson(_asMap(item)))
          .toList();
    } catch (e) {
      throw AuthFriendlyException(
        code: 'PAYMENTS_FETCH_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<SubscriptionPaymentRecord> createQrisCheckout(String plan) async {
    try {
      final res = await apiClient.post<dynamic>(
        '/api/subscriptions/checkout',
        data: {'plan': plan},
      );
      final map = _asMap(res.data);
      return SubscriptionPaymentRecord.fromJson(_asMap(map['payment']));
    } catch (e) {
      throw AuthFriendlyException(
        code: 'CHECKOUT_FAILED',
        message: extractAuthErrorMessage(e),
      );
    }
  }

  Future<ExportShareResult> exportOfflineBackupJson() async {
    final session =
        await (db.select(db.localSessions)..limit(1)).getSingleOrNull();
    final settings =
        await (db.select(db.storeSettingsLocal)..limit(1)).getSingleOrNull();
    final deviceFp = await _safeDeviceId(session);
    final jsonStr = await exportService.generateOfflineBackupJson(
      db: db,
      exportedByUserId: session?.activeUserId,
      exportedByRole: session?.activeUserRole,
      storeId: session?.activeStoreId,
      storeName: session?.activeStoreName,
      deviceId: deviceFp,
      timezone: settings?.timezone ?? 'Asia/Jakarta',
    );
    final stamp = clock().toUtc().millisecondsSinceEpoch;
    return exportService.shareFile(
      bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      fileName: 'bobkasir_backup_$stamp.json',
      mimeType: 'application/json',
      subject: 'Cadangan Offline BobKasir',
      text: 'Cadangan transaksi & antrean offline BobKasir',
    );
  }

  Future<String?> _safeDeviceId(LocalSession? session) async {
    if (session?.activeDeviceId != null && session!.activeDeviceId!.isNotEmpty) {
      return session.activeDeviceId;
    }
    if (deviceInfoPort == null) return null;
    try {
      return await deviceInfoPort!.getDeviceFingerprint();
    } catch (_) {
      return null;
    }
  }
}

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(
    apiClient: ref.watch(apiClientProvider),
    db: ref.watch(appDatabaseProvider),
    exportService: ref.watch(exportServiceProvider),
    deviceInfoPort: ref.watch(deviceInfoPortProvider),
  );
});
