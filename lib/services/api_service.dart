import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../models/toko_bunga_model.dart';
import '../models/bunga_model.dart';
import '../models/paginated_result.dart';
import '../models/user_model.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;

  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'http://localhost:8080';

  static String fotoUrl(String? path) {
    if (path == null || path.isEmpty) {
      return 'https://images.unsplash.com/photo-1561181286-d3fee7d55364?w=500';
    }
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return path;
  }

  Future _authHeaders() async {
    final token = await TokenStorage.ambil();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map _ekstrakPayloadJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      return payload is Map ? payload : {};
    } catch (_) {
      return {};
    }
  }

  String _ambilPesanError(Map body, String fallback) {
    final errorObj = body['error'];
    return body['message']?.toString() ??
        (errorObj is Map
            ? errorObj['message']?.toString()
            : errorObj?.toString()) ??
        fallback;
  }

  // =========================
  // AUTH BACKEND
  // =========================

  Future<void> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw ApiException('Email dan password wajib diisi');
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map body = {};

      try {
        final hasil = jsonDecode(response.body);
        if (hasil is Map) {
          body = hasil;
        }
      } catch (_) {
        throw ApiException('Respons server tidak valid');
      }

      if (response.statusCode == 200) {
        if (body['success'] == false) {
          throw ApiException(body['message']?.toString() ?? 'Login gagal');
        }

        final data = body['data'];
        final token = data is Map
            ? (data['token'] ?? data['accessToken'])
            : (body['token'] ?? body['accessToken']);

        if (token == null || token.toString().isEmpty) {
          throw ApiException('Token login tidak ditemukan');
        }

        final tokenStr = token.toString();
        await TokenStorage.simpan(tokenStr);

        final jwtPayload = _ekstrakPayloadJwt(tokenStr);
        final userMap = (data is Map && data['user'] is Map)
            ? Map.from(data['user'])
            : (body['user'] is Map ? Map.from(body['user']) : {});

        final namaUser = userMap['nama']?.toString() ??
            (data is Map ? data['nama']?.toString() : null) ??
            jwtPayload['nama']?.toString() ??
            jwtPayload['name']?.toString() ??
            email.trim().split('@').first;

        final emailUser = userMap['email']?.toString() ??
            (data is Map ? data['email']?.toString() : null) ??
            jwtPayload['email']?.toString() ??
            email.trim();

        final rawId = userMap['id'] ??
            (data is Map ? data['id'] : null) ??
            jwtPayload['id'] ??
            jwtPayload['userId'] ??
            jwtPayload['sub'];

        final idUser = int.tryParse(rawId?.toString() ?? '1') ?? 1;

        await TokenStorage.simpanUser({
          'id': idUser,
          'nama': namaUser,
          'email': emailUser,
        });
        return;
      }

      throw ApiException(
        _ambilPesanError(body, 'Login gagal. Silakan coba lagi.'),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi ke server timeout');
    } catch (e) {
      throw ApiException('Gagal menghubungi server: $e');
    }
  }

  Future<void> register(
    String nama,
    String email,
    String password,
  ) async {
    if (nama.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw ApiException('Nama, email, dan password wajib diisi');
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/register'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'nama': nama.trim(),
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map body = {};

      try {
        final hasil = jsonDecode(response.body);
        if (hasil is Map) {
          body = hasil;
        }
      } catch (_) {
        throw ApiException('Respons server tidak valid');
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body['success'] == false) {
          throw ApiException(
            body['message']?.toString() ?? 'Registrasi gagal',
          );
        }
        return;
      }

      throw ApiException(
        _ambilPesanError(body, 'Registrasi gagal. Silakan coba lagi.'),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi ke server timeout');
    } catch (e) {
      throw ApiException('Gagal menghubungi server: $e');
    }
  }

  Future<void> logout() async {
    await TokenStorage.hapus();
  }

  // =========================
  // PROFILE BACKEND (POSTGRESQL)
  // =========================

  Future<User> getProfile() async {
    try {
      final headers = await _authHeaders() as Map<String, String>;
      final response = await http
          .get(
            Uri.parse('$baseUrl/api/profile'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      final body = decoded is Map ? decoded : {};

      if (response.statusCode == 200) {
        final rawUser = body['data'] is Map ? body['data'] as Map : body;
        final user = User(
          id: int.tryParse(rawUser['id']?.toString() ?? '1') ?? 1,
          nama: rawUser['nama']?.toString() ?? 'Pengguna',
          email: rawUser['email']?.toString() ?? '',
        );

        await TokenStorage.simpanUser({
          'id': user.id,
          'nama': user.nama,
          'email': user.email,
        });
        return user;
      }

      throw ApiException(_ambilPesanError(body, 'Gagal memuat profil'));
    } on ApiException {
      rethrow;
    } catch (_) {
      final saved = await TokenStorage.ambilUser();
      if (saved != null) {
        return User(
          id: int.tryParse(saved['id']?.toString() ?? '1') ?? 1,
          nama: saved['nama']?.toString() ?? 'Pengguna',
          email: saved['email']?.toString() ?? '',
        );
      }
      throw ApiException('Gagal memuat data profil');
    }
  }

  Future<void> updateProfile(String nama, String email) async {
    try {
      final headers = await _authHeaders() as Map<String, String>;
      final response = await http
          .put(
            Uri.parse('$baseUrl/api/profile'),
            headers: headers,
            body: jsonEncode({
              'nama': nama.trim(),
              'email': email.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map body = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) body = decoded;
      } catch (_) {}

      if (response.statusCode == 200) {
        final saved = await TokenStorage.ambilUser();
        await TokenStorage.simpanUser({
          'id': saved?['id'] ?? 1,
          'nama': nama.trim(),
          'email': email.trim(),
        });
        return;
      }

      throw ApiException(
        _ambilPesanError(body, 'Gagal memperbarui profil'),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi ke server timeout');
    } catch (e) {
      throw ApiException('Gagal menghubungi server: $e');
    }
  }

  Future<void> updatePassword(
    String passwordLama,
    String passwordBaru,
  ) async {
    try {
      final headers = await _authHeaders() as Map<String, String>;
      final response = await http
          .put(
            Uri.parse('$baseUrl/api/profile/password'),
            headers: headers,
            body: jsonEncode({
              'password_lama': passwordLama,
              'password_baru': passwordBaru,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map body = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) body = decoded;
      } catch (_) {}

      if (response.statusCode == 200) {
        return;
      }

      throw ApiException(
        _ambilPesanError(body, 'Gagal memperbarui password'),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi ke server timeout');
    } catch (e) {
      throw ApiException('Gagal menghubungi server: $e');
    }
  }

  // =========================
  // TOKO BUNGA LIST DUMMY
  // =========================

  static final List<toko_bunga> _listTokoDummy = [];

  Future<PaginatedResult<toko_bunga>> gettoko_bungaList({
    int page = 1,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final semuaToko = <toko_bunga>[
      if (_tokoSaya != null) _tokoSaya!,
      ..._listTokoDummy,
    ];

    return PaginatedResult<toko_bunga>(
      data: semuaToko,
      page: 1,
      limit: 10,
      total: semuaToko.length,
    );
  }

  Future<toko_bunga> gettoko_bungaDetail(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final semuaToko = <toko_bunga>[
      if (_tokoSaya != null) _tokoSaya!,
      ..._listTokoDummy,
    ];

    return semuaToko.firstWhere(
      (t) => t.id == id,
      orElse: () => semuaToko.first,
    );
  }

  // =========================
  // TOKO SAYA DUMMY
  // =========================

  static toko_bunga? _tokoSaya = toko_bunga(
    id: 1,
    userId: 1,
    nama: 'Kebun Bunga Gemoy 🌸',
    alamat: 'Jl. Kelopak Cinta No. 99, Kota Bandar Lampung',
    deskripsi: 'Bunga segar semerbak, cocok buat minta maaf pas lagi ngambek!',
    foto:
        'https://images.unsplash.com/photo-1526047932273-341f2a7631f9?w=500',
  );

  Future<toko_bunga?> gettoko_bungaSaya() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _tokoSaya;
  }

  Future<void> simpantoko_bunga({
    int? id,
    required String nama,
    required String deskripsi,
    required String alamat,
    String? fotoPath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    _tokoSaya = toko_bunga(
      id: id ?? 1,
      userId: 1,
      nama: nama,
      deskripsi: deskripsi,
      alamat: alamat,
      foto: fotoPath ?? _tokoSaya?.foto ?? '',
    );
  }

  Future<void> hapustoko_bunga(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _tokoSaya = null;
  }

  // =========================
  // BUNGA (TERHUBUNG KE POSTGRESQL)
  // =========================

  Future<PaginatedResult<Bunga>> getBungaList({int page = 1}) async {
    try {
      final headers = await _authHeaders() as Map<String, String>;
      final response = await http
          .get(
            Uri.parse('$baseUrl/api/bunga?page=$page'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final rawList = body['data'] is List
            ? body['data'] as List
            : (body['data'] is Map && body['data']['data'] is List
                ? body['data']['data'] as List
                : []);

        final listBunga = rawList
            .map((item) => Bunga.fromJson(item as Map<String, dynamic>))
            .toList();

        return PaginatedResult<Bunga>(
          data: listBunga,
          page: page,
          limit: 10,
          total: listBunga.length,
        );
      }

      throw ApiException(
          body['message']?.toString() ?? 'Gagal memuat data bunga');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal menghubungi server: $e');
    }
  }

  Future<void> simpanBunga({
    int? id,
    required String nama,
    required String warna,
    required dynamic harga,
    required int stok,
    String? deskripsi,
    XFile? fotoFile,
  }) async {
    final hargaBersih = harga.toString().replaceAll(RegExp(r'[^0-9]'), '');
    final hargaNum = harga is num
        ? harga.toDouble()
        : (double.tryParse(hargaBersih) ?? 0);

    try {
      final token = await TokenStorage.ambil();
      final uri = id != null
          ? Uri.parse('$baseUrl/api/bunga/$id')
          : Uri.parse('$baseUrl/api/bunga');

      final request = http.MultipartRequest(id != null ? 'PUT' : 'POST', uri);
      request.headers['Accept'] = 'application/json';
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields['nama'] = nama.trim();
      request.fields['warna'] = warna.trim();
      request.fields['harga'] = hargaNum.toString();
      request.fields['stok'] = stok.toString();
      request.fields['deskripsi'] = deskripsi?.trim() ?? '';

      if (fotoFile != null) {
        final bytes = await fotoFile.readAsBytes();
        final fileName =
            fotoFile.name.contains('.') ? fotoFile.name : 'foto.png';
        final ext = fileName.split('.').last.toLowerCase();
        final subType = ext == 'png'
            ? 'png'
            : (ext == 'webp' ? 'webp' : 'jpeg');

        request.files.add(
          http.MultipartFile.fromBytes(
            'foto',
            bytes,
            filename: fileName,
            contentType: MediaType('image', subType),
          ),
        );
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 20));
      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic> body = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        }
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      final pesan = _ambilPesanError(
        body,
        'Gagal menyimpan (${response.statusCode}): ${response.body}',
      );

      throw ApiException(pesan);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal menyimpan bunga: $e');
    }
  }

  Future<void> hapusBunga(int id) async {
    try {
      final headers = await _authHeaders() as Map<String, String>;
      final response = await http
          .delete(
            Uri.parse('$baseUrl/api/bunga/$id'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(
          body['message']?.toString() ?? 'Gagal menghapus bunga');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal menghapus bunga: $e');
    }
  }
}