import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sasacation/core/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../api/api_client.dart';
import '../model/user_model.dart';

class AuthProfileResult {
  final UserModel? user;
  final String? message;
  final bool unauthenticated;
  final bool isNetworkError;

  const AuthProfileResult.authenticated(UserModel this.user)
      : message = null,
        unauthenticated = false,
        isNetworkError = false;
  const AuthProfileResult.unauthenticated()
      : user = null,
        message = null,
        unauthenticated = true,
        isNetworkError = false;
  const AuthProfileResult.failure(this.message, {this.isNetworkError = false})
      : user = null,
        unauthenticated = false;

  bool get ok => user != null;
}

class AuthRepository {
  static final _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
  static final _firebaseAuth = fb.FirebaseAuth.instance;

  // ── Email/Password (via Firebase Auth) ──────────────────────────────────
  Future<Map<String, dynamic>> register({required String name, required String email, required String password}) async {
    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user?.updateDisplayName(name);
      return _exchangeFirebaseToken(cred.user);
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseMsg(e)};
    } catch (_) {
      return {'success': false, 'message': 'Registrasi gagal. Coba lagi.'};
    }
  }

  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      return _exchangeFirebaseToken(cred.user);
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseMsg(e)};
    } catch (_) {
      return {'success': false, 'message': 'Login gagal. Coba lagi.'};
    }
  }


  // ── Google Sign In (via Firebase Auth) ───────────────────────────────────
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return {'success': false, 'message': 'Login Google dibatalkan'};

      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await _firebaseAuth.signInWithCredential(credential);
      return _exchangeFirebaseToken(cred.user);
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseMsg(e)};
    } catch (_) {
      return {'success': false, 'message': 'Google Sign In gagal. Coba lagi.'};
    }
  }

  // ── Apple Sign In (via Firebase Auth) ────────────────────────────────────
  Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final appleCred = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      final oauthCredential = fb.OAuthProvider('apple.com').credential(
        idToken: appleCred.identityToken,
        accessToken: appleCred.authorizationCode,
      );
      final cred = await _firebaseAuth.signInWithCredential(oauthCredential);

      // Nama lengkap dari Apple hanya dikirim SEKALI saat otorisasi pertama,
      // Firebase user object tidak otomatis mengisi displayName untuk Apple.
      final name = [appleCred.givenName, appleCred.familyName].where((s) => s?.isNotEmpty == true).join(' ');
      if (name.isNotEmpty && cred.user?.displayName == null) {
        await cred.user?.updateDisplayName(name);
      }

      return _exchangeFirebaseToken(cred.user);
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseMsg(e)};
    } catch (e) {
      if (e.toString().contains('canceled')) return {'success': false, 'message': 'Login Apple dibatalkan'};
      return {'success': false, 'message': 'Apple Sign In gagal. Coba lagi.'};
    }
  }

  /// Tukar Firebase idToken dengan sesi backend Sasacation (JWT sendiri).
  /// Backend memverifikasi idToken ini via Firebase Admin SDK di endpoint
  /// POST /auth/firebase — jadi identitas user (email, uid) tidak bisa
  /// dipalsukan oleh client.
  Future<Map<String, dynamic>> _exchangeFirebaseToken(fb.User? user) async {
    if (user == null) return {'success': false, 'message': 'Login Firebase gagal'};
    try {
      final idToken = await user.getIdToken();
      final res = await ApiClient.post('/auth/firebase', data: {'idToken': idToken});
      final data = res.data['data'];
      if (data is! Map) {
        return {'success': false, 'message': 'Respons autentikasi tidak valid.'};
      }
      final token = data['token'];
      final userRaw = data['user'];
      if (token is! String || token.isEmpty || userRaw is! Map) {
        return {'success': false, 'message': 'Respons autentikasi tidak valid.'};
      }
      final userMap = Map<String, dynamic>.from(userRaw);
      await _saveSession(token, userMap);
      return {'success': true, 'user': UserModel.fromJson(userMap)};
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e, 'Gagal menghubungi server. Coba lagi.')};
    } catch (_) {
      return {'success': false, 'message': 'Gagal menghubungi server. Coba lagi.'};
    }
  }

  Future<AuthProfileResult> getProfile() async {
    try {
      final res = await ApiClient.get('/auth/me');
      return AuthProfileResult.authenticated(
          UserModel.fromJson(res.data['data']['user']));
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401) {
        await SessionStore.clear();
        return const AuthProfileResult.unauthenticated();
      }
      final isNetwork = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      final data = e.response?.data;
      final msg = data is Map && data['message'] is String
          ? data['message'] as String
          : isNetwork
              ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.'
              : 'Gagal memuat profil. Coba lagi.';
      return AuthProfileResult.failure(msg, isNetworkError: isNetwork);
    } catch (_) {
      return const AuthProfileResult.failure('Gagal memuat profil. Coba lagi.');
    }
  }

  Future<Map<String, dynamic>> updateProfile({String? name, String? avatar}) async {
    try {
      final res = await ApiClient.put('/auth/profile', data: {
        'name': ?name,
        'avatar': ?avatar,
      });
      final raw = res.data['data'];
      if (raw is! Map) {
        return {'success': false, 'message': 'Respons profil tidak valid.'};
      }
      final userRaw = raw['user'];
      if (userRaw is! Map) {
        return {'success': false, 'message': 'Respons profil tidak valid.'};
      }
      return {
        'success': true,
        'user': UserModel.fromJson(Map<String, dynamic>.from(userRaw)),
      };
    } on DioException catch (e) {
      return {'success': false, 'message': _msg(e)};
    } catch (_) {
      return {'success': false, 'message': 'Gagal memperbarui profil. Coba lagi.'};
    }
  }

  /// Kirim email reset password via Firebase. REAL — dipakai layar Security
  /// dan "Lupa Password" di login. (Ubah password sendiri lewat backend:
  /// SettingsRepository.changePassword — satu pintu dengan server.)
  Future<Map<String, dynamic>> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return {'success': true};
    } on fb.FirebaseAuthException catch (e) {
      return {'success': false, 'message': _firebaseMsg(e)};
    } catch (_) {
      return {'success': false, 'message': 'Gagal mengirim email reset'};
    }
  }

  /// Kirim lokasi GPS terakhir user ke backend (fitur geolocation "hotel terdekat").
  Future<bool> updateLocation({required double latitude, required double longitude}) async {
    try {
      await ApiClient.patch('/auth/location', data: {'latitude': latitude, 'longitude': longitude});
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut().catchError((_) => null);
    await _firebaseAuth.signOut().catchError((_) => {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.setBool('is_logged_in', false);
    await SessionStore.clear();
  }

  Future<bool> isLoggedIn() => SessionStore.isLoggedIn();

  Future<void> _saveSession(String token, Map<String, dynamic> user) async {
    await SessionStore.saveSession(token: token, userId: '${user['id']}');
  }

  String _msg(DioException e, [String fallback = 'Terjadi kesalahan jaringan']) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String && (data['message'] as String).trim().isNotEmpty) {
      return data['message'] as String;
    }
    final isNetwork = e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
    return isNetwork ? 'Koneksi bermasalah. Periksa jaringan lalu coba lagi.' : fallback;
  }

  String _firebaseMsg(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter)';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      default:
        return e.message ?? 'Autentikasi gagal';
    }
  }
}
