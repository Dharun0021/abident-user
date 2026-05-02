enum Environment {
  development,
  staging,
  production,
}

class EnvironmentConfig {
  final Environment environment;
  final String baseUrl;
  final bool enableLogging;
  final int timeoutSeconds;

  EnvironmentConfig({
    required this.environment,
    required this.baseUrl,
    this.enableLogging = true,
    this.timeoutSeconds = 30,
  });

  /// Development environment (Local)
  factory EnvironmentConfig.development() {
    return EnvironmentConfig(
      environment: Environment.development,
      baseUrl: 'http://localhost:5000',
      enableLogging: true,
      timeoutSeconds: 30,
    );
  }

  /// Development environment (Android Emulator)
  factory EnvironmentConfig.developmentAndroid() {
    return EnvironmentConfig(
      environment: Environment.development,
      baseUrl: 'http://10.0.2.2:5000',
      enableLogging: true,
      timeoutSeconds: 30,
    );
  }

  /// Staging environment
  factory EnvironmentConfig.staging() {
    return EnvironmentConfig(
      environment: Environment.staging,
      baseUrl: 'https://staging-api.abident.com',
      enableLogging: true,
      timeoutSeconds: 30,
    );
  }

  /// Production environment
  factory EnvironmentConfig.production() {
    return EnvironmentConfig(
      environment: Environment.production,
      baseUrl: 'https://abident-backend-1.onrender.com',
      enableLogging: false,
      timeoutSeconds: 30,
    );
  }

  @override
  String toString() => '$environment - baseUrl: $baseUrl';
}
