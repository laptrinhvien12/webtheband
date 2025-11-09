import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_service.dart';

class _User {
  final String email;
  _User(this.email);
}

class AuthService extends ChangeNotifier {
  static final AuthService _inst =
      AuthService._internal();
  factory AuthService() => _inst;
  AuthService._internal();

  // DEMO: lưu local (email -> password). Không dùng production!
  final Map<String, String> _users = {};
  // DEMO: email -> mã reset 6 số
  final Map<String, String> _resetCodes = {};

  _User? _user;
  _User? get user => _user;
  bool get isLoggedIn => _user != null;

  // ===== Init / Persist =======================================================
  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();

    // Load saved users
    final rawUsers = sp.getString('users');
    print('Loading saved users: $rawUsers'); // Debug log
    if (rawUsers != null) {
      final map = jsonDecode(rawUsers) as Map<String, dynamic>;
      _users.clear();
      _users.addAll(map.map((k, v) => MapEntry(k, v.toString())));
      print('Loaded users: ${_users.keys.toList()}'); // Debug log
    }

    // Ensure admin account exists without overwriting other users
    if (!_users.containsKey('admin')) {
      _users['admin'] = '123456';
      print('Added admin account'); // Debug log
    }
    await _saveUsers(); // Save initial state

    // Load current user
    final current = sp.getString('current_user');
    if (current != null && current.isNotEmpty && _users.containsKey(current)) {
      _user = _User(current);
      print('Restored user session: $current'); // Debug log
    }

    // Load reset codes
    final rawCodes = sp.getString('reset_codes');
    if (rawCodes != null) {
      final map = jsonDecode(rawCodes) as Map<String, dynamic>;
      _resetCodes.clear();
      _resetCodes.addAll(map.map((k, v) => MapEntry(k, v.toString())));
      print('Loaded reset codes'); // Debug log
    }
  }

  // ===== Admin / management helpers =========================================
  /// Returns a list of registered emails (normalized)
  List<String> getAllUsers() => _users.keys.toList();

  /// Delete a user (not the admin account). Returns true if deleted.
  Future<bool> deleteUser(String email) async {
    final em = email.trim().toLowerCase();
    if (em == 'admin') return false;
    final removed = _users.remove(em) != null;
    if (removed) await _saveUsers();
    return removed;
  }

  /// Update a user's password. Returns null on success or an error message.
  Future<String?> updateUserPassword(String email, String newPassword) async {
    final em = email.trim().toLowerCase();
    if (!_users.containsKey(em)) return 'Tài khoản không tồn tại';
    if (newPassword.length < 4) return 'Mật khẩu mới tối thiểu 4 ký tự';
    _users[em] = newPassword;
    await _saveUsers();
    return null;
  }

  Future<void> _saveUsers() async {
    final sp =
        await SharedPreferences.getInstance();
    await sp.setString(
      'users',
      jsonEncode(_users),
    );
    await sp.setString(
      'current_user',
      _user?.email ?? '',
    );
  }

  Future<void> _saveResetCodes() async {
    final sp =
        await SharedPreferences.getInstance();
    await sp.setString(
      'reset_codes',
      jsonEncode(_resetCodes),
    );
  }

  // ===== Auth =================================================================
  Future<String?> login(
    String email,
    String password,
  ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 250),
    );

    // normalize email to avoid case-sensitivity issues
    final em = email.trim().toLowerCase();

    // Quick login cho 'admin': chấp nhận mật khẩu 1..6 để test
    if (em == 'admin') {
      if (password.isNotEmpty && password.length <= 6) {
        _user = _User('admin');
        await _saveUsers();
        notifyListeners();
        return null;
      }
      return 'Mật khẩu admin chỉ dùng để demo (1…6).';
    }

    final pass = _users[em];
    if (pass == null) return 'Tài khoản không tồn tại';
    if (pass != password) return 'Sai mật khẩu';

    _user = _User(em);
    await _saveUsers();
    notifyListeners();
    return null;
  }

  /// Đăng ký – tự đăng nhập sau khi tạo
  Future<String?> register(
    String email,
    String password,
  ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 250),
    );
  final e = email.trim().toLowerCase();
  if (e.isEmpty) return 'Vui lòng nhập email';
  if (!e.endsWith('@gmail.com')) return 'Email phải có đuôi @gmail.com';
  if (password.length < 4) return 'Mật khẩu tối thiểu 4 ký tự';
  if (_users.containsKey(e)) return 'Email đã được đăng ký';

    _users[e] = password;
    _user = _User(e);
    await _saveUsers();
    notifyListeners();
    return null;
  }

  void logout() {
    _user = null;
    _saveUsers();
    notifyListeners();
  }

  // ===== Password features ====================================================
  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_user == null)
      return 'Bạn chưa đăng nhập';
    final email = _user!.email;

    if (email == 'admin') {
      if (oldPassword.isEmpty)
        return 'Vui lòng nhập mật khẩu cũ';
      if (newPassword.length < 4)
        return 'Mật khẩu mới tối thiểu 4 ký tự';
      _users[email] =
          newPassword; // demo cho phép đổi
      await _saveUsers();
      return null;
    }

    final current = _users[email];
    if (current != oldPassword)
      return 'Mật khẩu cũ không đúng';
    if (newPassword.length < 4)
      return 'Mật khẩu mới tối thiểu 4 ký tự';

    _users[email] = newPassword;
    await _saveUsers();
    return null;
  }

  /// Gửi yêu cầu reset – trả về mã 6 số (DEMO hiển thị trực tiếp)
  Future<String?> requestPasswordReset(
    String email,
  ) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 250),
    );
    final em = email.trim().toLowerCase();
    if (!_users.containsKey(em) && em != 'admin') {
      return 'Email chưa được đăng ký';
    }
    final code = _genCode();
    _resetCodes[em] = code;
    await _saveResetCodes();
    return code; // DEMO: trả về để hiển thị
  }

  /// Đặt lại mật khẩu bằng mã
  Future<String?> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(
      const Duration(milliseconds: 250),
    );
    final em = email.trim().toLowerCase();
    final saved = _resetCodes[em];
    if (saved == null || saved != code)
      return 'Mã xác minh không đúng hoặc đã hết hạn';
    if (newPassword.length < 4) return 'Mật khẩu mới tối thiểu 4 ký tự';

    _users[em] = newPassword;
    _resetCodes.remove(em);
    await _saveUsers();
    await _saveResetCodes();

    // tự đăng nhập
    _user = _User(em);
    await _saveUsers();
    notifyListeners();
    return null;
  }

  // ===== Helpers ==============================================================
  String _genCode() {
    final rnd = Random.secure();
    final n = rnd.nextInt(900000) + 100000; // 6 digits
    return n.toString();
  }
}

final auth = AuthService();
