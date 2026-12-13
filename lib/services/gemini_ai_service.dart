import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import 'secure_storage_service.dart';

/// Pesan dalam percakapan Asisten AI Kesehatan Klinik UAD.
class AiChatMessage {
  const AiChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;
}

class GeminiException implements Exception {
  const GeminiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Layanan tanya jawab kesehatan berbasis Google Gemini API.
class GeminiAiService {
  GeminiAiService({
    http.Client? client,
    SecureStorageService? storage,
  }) : _client = client ?? http.Client(),
       _storage = storage ?? SecureStorageService();

  static const String _apiKeyStorageKey = 'klinik_gemini_api_key';

  static const String _systemPrompt = '''
Anda adalah Asisten AI Kesehatan Klinik Pratama Universitas Ahmad Dahlan (Klinik UAD).
Aturan jawaban:
1. Selalu gunakan Bahasa Indonesia yang ramah, jelas, empatik, dan mudah dipahami mahasiswa maupun staf kampus.
2. Jawab ringkas dan terstruktur (gunakan poin bila membantu) untuk pertanyaan gejala ringan, edukasi kesehatan, pola hidup sehat, aturan umum obat bebas, dan informasi layanan Klinik UAD (Poli Umum, Poli Gigi, Psikologi/Konseling, Penyakit Dalam, Gizi Klinik).
3. Tegaskan secara singkat bahwa informasi ini bersifat edukasi awal dan bukan pengganti diagnosis dokter.
4. Jika pengguna menyebutkan gejala gawat darurat (nyeri dada hebat, sesak napas berat, kejang, pingsan, perdarahan hebat, atau demam sangat tinggi), segera sarankan menuju IGD atau menghubungi layanan darurat Klinik UAD di (0274) 563515 / 119.
5. Jangan pernah mengarang resep obat keras/antibiotik secara spesifik; arahkan ke dokter atau apoteker Klinik UAD.
''';

  final http.Client _client;
  final SecureStorageService _storage;

  /// Mengambil API key aktif (prioritas: key yang ditempel di aplikasi, lalu `AppConfig.geminiApiKey`).
  Future<String> getApiKey() async {
    try {
      final stored = await _storage.read(_apiKeyStorageKey);
      if (stored != null && stored.trim().isNotEmpty) {
        return stored.trim();
      }
    } catch (_) {
      // Abaikan kegagalan storage dan gunakan fallback konfigurasi kode.
    }
    return AppConfig.geminiApiKey.trim();
  }

  Future<bool> hasApiKey() async => (await getApiKey()).isNotEmpty;

  Future<void> saveApiKey(String apiKey) async {
    final cleaned = apiKey.trim();
    if (cleaned.isEmpty) {
      await _storage.delete(_apiKeyStorageKey);
      return;
    }
    await _storage.write(_apiKeyStorageKey, cleaned);
  }

  Future<void> clearSavedApiKey() => _storage.delete(_apiKeyStorageKey);

  /// Mengirim pertanyaan beserta riwayat percakapan ke Gemini API.
  Future<String> sendMessage({
    required String prompt,
    required List<AiChatMessage> history,
    String? userFirstName,
  }) async {
    final apiKey = await getApiKey();
    if (apiKey.isEmpty) {
      throw const GeminiException(
        'Gemini API Key belum diatur. Tempel API Key melalui ikon kunci di kanan atas atau di lib/core/app_config.dart.',
      );
    }

    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/${AppConfig.geminiModel}:generateContent',
    );

    // Sertakan maksimal 10 pesan terakhir agar konteks tetap terjaga namun hemat token.
    final recentHistory = history
        .where((m) => !m.isError)
        .toList()
        .reversed
        .take(10)
        .toList()
        .reversed;

    final contents = <Map<String, dynamic>>[
      for (final msg in recentHistory)
        {
          'role': msg.isUser ? 'user' : 'model',
          'parts': [
            {'text': msg.text},
          ],
        },
      {
        'role': 'user',
        'parts': [
          {'text': prompt.trim()},
        ],
      },
    ];

    final instructionText = userFirstName != null && userFirstName.isNotEmpty
        ? '$_systemPrompt\nNama depan pengguna saat ini: $userFirstName.'
        : _systemPrompt;

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': instructionText},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.5,
        'maxOutputTokens': 700,
      },
    });

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const GeminiException(
        'Waktu tunggu habis saat menghubungi Gemini. Periksa koneksi internet Anda lalu coba lagi.',
      );
    } catch (_) {
      throw const GeminiException(
        'Tidak dapat terhubung ke server Gemini. Pastikan perangkat terhubung ke internet.',
      );
    }

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates.first['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List<dynamic>?;
        if (parts != null && parts.isNotEmpty) {
          final reply = parts
              .where(
                (p) =>
                    p is Map<String, dynamic> &&
                    p['thought'] != true &&
                    p['text'] != null,
              )
              .map((p) => (p as Map<String, dynamic>)['text'].toString())
              .join()
              .trim();
          if (reply.isNotEmpty) return reply;
        }
      }
      throw const GeminiException(
        'Asisten AI tidak dapat menghasilkan jawaban untuk pertanyaan tersebut. Coba ubah kalimat pertanyaan Anda.',
      );
    }

    String serverMessage = '';
    try {
      final errBody = jsonDecode(response.body) as Map<String, dynamic>;
      serverMessage =
          (errBody['error'] as Map<String, dynamic>?)?['message']?.toString() ??
          '';
    } catch (_) {
      // Abaikan kegagalan parsing body error.
    }

    switch (response.statusCode) {
      case 400:
      case 401:
      case 403:
        throw const GeminiException(
          'Gemini API Key tidak valid atau tidak memiliki izin. Periksa kembali API Key Anda.',
        );
      case 404:
        final detail = serverMessage.isNotEmpty ? ' $serverMessage' : '';
        throw GeminiException(
          'Model Gemini (${AppConfig.geminiModel}) tidak tersedia.$detail',
        );
      case 429:
        throw const GeminiException(
          'Batas permintaan (kuota) Gemini API sedang penuh. Tunggu sebentar lalu coba lagi.',
        );
      default:
        final detail = serverMessage.isNotEmpty ? ' ($serverMessage)' : '';
        throw GeminiException(
          'Gagal memperoleh jawaban dari Gemini [HTTP ${response.statusCode}]$detail.',
        );
    }
  }
}
