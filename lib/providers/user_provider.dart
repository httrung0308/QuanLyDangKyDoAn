import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/messaging_service.dart';

// UserProvider: quản lý trạng thái người dùng hiện tại toàn app
// Lắng nghe Firebase Auth state → tự động load/clear UserModel từ backend REST
class UserProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = true;
  late final StreamSubscription<User?> _authSubscription;

  // _isRegistering: cờ tạm thời để tránh sign out trong quá trình đăng ký
  // Đặt = true trước khi registerWithEmail, = false sau khi backend register hoàn tất
  static bool _isRegistering = false;

  // Stats migrated later with group/friendship modules.
  int _groupCount = 0;
  int _friendCount = 0;

  int get groupCount => _groupCount;
  int get friendCount => _friendCount;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  // setRegistering: đặt cờ đang đăng ký để tránh sign out khi auth state change fire trong quá trình đăng ký
  static void setRegistering(bool value) {
    _isRegistering = value;
  }

  UserProvider() {
    // Đăng ký lắng nghe thay đổi trạng thái auth ngay khi khởi tạo
    // Dùng AuthService.instance.authStateChanges — single source of truth cho auth
    _authSubscription = AuthService.instance.authStateChanges.listen(
      _onAuthStateChanged,
    );
  }

  // _onAuthStateChanged: gọi mỗi khi login/logout
  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return;
    }
    _isLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _currentUser = await UserService.instance.getMe();
      // Nếu Firebase Auth có user nhưng backend không có row
      // → đăng ký chưa hoàn tất → sign out để user đăng ký lại
      // Trừ khi đang trong quá trình đăng ký (cờ _isRegistering = true)
      if (_currentUser == null) {
        debugPrint(
          '[UserProvider] Backend user not found for uid: ${firebaseUser.uid}, isRegistering: $_isRegistering',
        );
        final isGoogleUser = firebaseUser.providerData.any(
          (provider) => provider.providerId == GoogleAuthProvider.PROVIDER_ID,
        );
        if (!_isRegistering && !isGoogleUser) {
          await AuthService.instance.signOut();
        }
        _isLoading = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
        return;
      }
      // Lưu FCM token sau khi đăng nhập thành công
      final token = await MessagingService.instance.getToken();
      if (token != null) {
        await MessagingService.instance.saveTokenToBackend(token);
      }
      // Tải thống kê hồ sơ sau khi có user. Phase sau sẽ thay bằng REST.
      await _loadStats(firebaseUser.uid);
    } catch (e) {
      // PERMISSION_DENIED hoặc lỗi mạng — user vẫn đăng nhập Firebase Auth
      debugPrint('[UserProvider] getMe failed: $e');
      _currentUser = null;
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // _loadStats: tạm thời không đọc business Firestore trong auth/profile path.
  Future<void> _loadStats(String uid) async {
    _groupCount = 0;
    _friendCount = 0;
  }

  // reload: re-fetch dữ liệu người dùng từ backend (dùng sau khi cập nhật profile)
  Future<void> reload() async {
    final uid = AuthService.instance.currentUser?.uid;
    if (uid == null) return;
    _isLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _currentUser = await UserService.instance.getMe();
      if (uid.isNotEmpty) await _loadStats(uid);
    } catch (_) {}
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // signOut: đăng xuất và xóa state người dùng
  Future<void> signOut() async {
    await AuthService.instance.signOut();
    // authStateChanges sẽ tự clear _currentUser qua _onAuthStateChanged
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
