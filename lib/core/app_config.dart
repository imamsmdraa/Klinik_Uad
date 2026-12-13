/// Konfigurasi lingkungan aplikasi dan saklar mode (data simulasi vs remote API).
/// Menggunakan parameter --dart-define saat build atau run.
enum AppEnvironment { dev, staging, prod }

abstract final class AppConfig {
  static const String appName = 'Klinik UAD';
  static const String appVersion = '1.0.0';

  /// Saklar mode data:
  /// false = menggunakan data sintetis lokal dalam memori
  /// true = terhubung ke server remote (Supabase / REST API)
  static const bool useRemote = bool.fromEnvironment(
    'USE_REMOTE',
    defaultValue: false,
  );

  /// Nama environment: 'dev', 'staging', atau 'prod'
  static const String environmentName = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  /// Alamat URL API backend
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Gemini API Key untuk fitur Asisten AI Kesehatan.
  /// Tempelkan API Key Anda pada `defaultValue` di bawah ini,
  /// atau jalankan dengan `--dart-define=GEMINI_API_KEY=AIza...`,
  /// atau tempel langsung melalui tombol kunci di halaman Asisten AI.
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  /// Model Gemini yang digunakan untuk tanya jawab kesehatan.
  static const String geminiModel = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-2.5-flash',
  );

  /// Status environment saat ini
  static AppEnvironment get environment {
    switch (environmentName.toLowerCase()) {
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'staging':
        return AppEnvironment.staging;
      default:
        return AppEnvironment.dev;
    }
  }

  static bool get isDev => environment == AppEnvironment.dev;
  static bool get isStaging => environment == AppEnvironment.staging;
  static bool get isProd => environment == AppEnvironment.prod;

  static void validate() {
    if (!{
      'dev',
      'test',
      'staging',
      'prod',
      'production',
    }.contains(environmentName.toLowerCase())) {
      throw StateError('ENV harus dev, test, staging, prod, atau production.');
    }
    // ponytail: M01 offline; implementasikan remote dan tinjau izin pada M05.
    if (useRemote) throw UnsupportedError('Backend belum tersedia pada M01.');
  }
}
