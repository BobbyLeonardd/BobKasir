import 'package:flutter/foundation.dart';

class AppConfig {
  final String apiBaseUrl;
  final String subscriptionPublicKeyB64;
  final bool isReleaseMode;

  const AppConfig({
    required this.apiBaseUrl,
    required this.subscriptionPublicKeyB64,
    required this.isReleaseMode,
  });

  factory AppConfig.fromEnv() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://10.0.2.2:3000',
      ),
      subscriptionPublicKeyB64: String.fromEnvironment(
        'SUBSCRIPTION_PUBLIC_KEY_B64',
        defaultValue: '',
      ),
      isReleaseMode: kReleaseMode,
    );
  }
}
