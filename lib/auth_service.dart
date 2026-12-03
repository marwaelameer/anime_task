import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();
  static const _accountsKey = 'accounts';
  static const _currentKey = 'current_user';
  String? _username;
  String? get username => _username;
  bool get isLoggedIn => _username != null;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _username = prefs.getString(_currentKey);
    notifyListeners();
  }

  Future<String?> signUp(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    final accounts = raw == null ? <String, String>{} : Uri.splitQueryString(raw);
    if (accounts.containsKey(username)) return 'Username already exists';
    accounts[username] = password;
    await prefs.setString(_accountsKey, Uri(queryParameters: accounts).query);
    _username = username;
    await prefs.setString(_currentKey, username);
    notifyListeners();
    return 'Account created';
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    final accounts = raw == null ? <String, String>{} : Uri.splitQueryString(raw);
    if (accounts[username] != password) return false;
    _username = username;
    await prefs.setString(_currentKey, username);
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentKey);
    _username = null;
    notifyListeners();
  }
}
