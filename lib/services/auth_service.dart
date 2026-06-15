import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'user_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  bool get hasPasswordProvider =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == EmailAuthProvider.PROVIDER_ID,
      ) ??
      false;

  bool get hasGoogleProvider =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == GoogleAuthProvider.PROVIDER_ID,
      ) ??
      false;

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final credential = await _googleCredential();
      return _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-cancelled') return null;
      rethrow;
    }
  }

  Future<UserCredential> registerWithEmail(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> updateDisplayName(String name) =>
      _auth.currentUser!.updateDisplayName(name);

  /// Đổi mật khẩu — KHÔNG qua backend (Firebase Auth direct)
  Future<void> updatePassword(String newPassword) =>
      changePassword(newPassword);

  /// Đổi mật khẩu — KHÔNG qua backend (Firebase Auth direct)
  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập.');
    await user.updatePassword(newPassword);
  }

  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw Exception('Không tìm thấy email đăng nhập.');
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  Future<void> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập.');
    final credential = await _googleCredential();
    await user.reauthenticateWithCredential(credential);
  }

  Future<void> linkPasswordProvider(String newPassword) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw Exception('Không tìm thấy email đăng nhập.');
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: newPassword,
    );
    await user.linkWithCredential(credential);
    await user.reload();
  }

  Future<AuthCredential> _googleCredential() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'user-cancelled',
        message: 'Người dùng đã hủy xác thực Google.',
      );
    }
    final googleAuth = await googleUser.authentication;
    return GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
  }

  Future<void> sendPasswordReset(String email) => sendPasswordResetEmail(email);

  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Register student profile in Spring backend after Firebase Auth signup.
  /// BẮT BUỘC: force refresh idToken to pick up custom claim.
  Future<void> registerStudentOnBackend({
    required String mssv,
    required String displayName,
    String? dateOfBirth,
    String? faculty,
    String? className,
    String? academicYear,
    String? phone,
    String? avatarUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Người dùng chưa đăng nhập.');
    final idToken = await user.getIdToken();
    final payload = RegisterPayload(
      mssv: mssv,
      displayName: displayName,
      dateOfBirth: dateOfBirth,
      faculty: faculty,
      className: className,
      academicYear: academicYear,
      phone: phone,
      avatarUrl: avatarUrl,
      idToken: idToken,
    );
    await UserService.instance.register(payload);
    // Force refresh token to get role=student custom claim
    await _auth.currentUser!.getIdToken(true);
  }

  /// Save FCM token to Spring backend.
  Future<void> saveFcmTokenOnBackend(String token) async {
    await UserService.instance.updateFcmToken(token);
  }

  static String getErrorMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
        case 'invalid-credential':
          return 'Email hoặc mật khẩu không đúng';
        case 'wrong-password':
          return 'Mật khẩu không đúng';
        case 'email-already-in-use':
          return 'Email đã được sử dụng bởi tài khoản khác';
        case 'weak-password':
          return 'Mật khẩu quá yếu, cần ít nhất 6 ký tự';
        case 'invalid-email':
          return 'Địa chỉ email không hợp lệ';
        case 'too-many-requests':
          return 'Quá nhiều lần thử, vui lòng thử lại sau';
        case 'network-request-failed':
          return 'Lỗi kết nối mạng, kiểm tra lại Internet';
        case 'user-disabled':
          return 'Tài khoản đã bị vô hiệu hóa';
        case 'user-cancelled':
          return 'Bạn đã hủy xác thực Google';
        case 'requires-recent-login':
          return 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại trước khi đổi mật khẩu.';
        case 'provider-already-linked':
          return 'Tài khoản đã có mật khẩu đăng nhập.';
        case 'credential-already-in-use':
          return 'Email này đã được liên kết với tài khoản khác.';
        default:
          return 'Lỗi xác thực: ${e.message ?? e.code}';
      }
    }
    return 'Có lỗi xảy ra.';
  }
}
