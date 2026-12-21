import 'package:hive_flutter/hive_flutter.dart';

class LocalAuthService {
  static const String _usersBoxName = 'users';
  static const String _sessionBoxName = 'session';

  Box get _usersBox => Hive.box(_usersBoxName);
  Box get _sessionBox => Hive.box(_sessionBoxName);

  String? get currentUser => _sessionBox.get('currentUser');

  // Yeni kullanıcı kaydı (Hata varsa mesaj döner, başarılıysa null)
  Future<String?> register(String username, String password) async {
    final cleanUser = username.trim().toLowerCase();
    if (cleanUser.length < 3) return 'Kullanıcı adı en az 3 karakter olmalı.';
    if (password.length < 4) return 'Şifre en az 4 karakter olmalı.';
    if (_usersBox.containsKey(cleanUser)) return 'Bu kullanıcı adı zaten alınmış.';

    await _usersBox.put(cleanUser, password);
    await _sessionBox.put('currentUser', cleanUser);
    return null;
  }

  // Giriş yapma
  Future<String?> login(String username, String password) async {
    final cleanUser = username.trim().toLowerCase();
    if (!_usersBox.containsKey(cleanUser)) return 'Kullanıcı bulunamadı.';

    final savedPassword = _usersBox.get(cleanUser);
    if (savedPassword != password) return 'Şifre hatalı.';

    await _sessionBox.put('currentUser', cleanUser);
    return null;
  }

  // Çıkış yapma
  Future<void> logout() async {
    await _sessionBox.delete('currentUser');
  }
}