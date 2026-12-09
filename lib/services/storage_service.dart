import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

class StudentAccount {
  final String name;
  final String phone;
  final String grade;
  final String password;

  const StudentAccount({
    required this.name,
    required this.phone,
    required this.grade,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'grade': grade,
        'password': password,
      };

  factory StudentAccount.fromJson(Map<String, dynamic> json) {
    return StudentAccount(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      grade: json['grade'] as String? ?? 'الصف الثالث الثانوي',
      password: json['password'] as String? ?? '',
    );
  }
}

class StorageService {
  static const String _ordersKey = 'metro_student_orders_v1';
  static const String _accountsKey = 'metro_student_accounts_v1';
  static const String _currentPhoneKey = 'metro_current_student_phone';

  Future<List<StudentAccount>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => StudentAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAccounts(List<StudentAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await prefs.setString(_accountsKey, encoded);
  }

  Future<String?> registerAccount(StudentAccount account) async {
    final accounts = await _loadAccounts();
    final exists = accounts.any((a) => a.phone == account.phone);
    if (exists) {
      return 'رقم الموبايل ده مسجّل قبل كده، اختار "تسجيل الدخول".';
    }
    accounts.add(account);
    await _saveAccounts(accounts);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentPhoneKey, account.phone);
    return null;
  }

  Future<StudentAccount?> login({
    required String phone,
    required String password,
  }) async {
    final accounts = await _loadAccounts();
    for (final acc in accounts) {
      if (acc.phone == phone && acc.password == password) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_currentPhoneKey, acc.phone);
        return acc;
      }
    }
    return null;
  }

  Future<StudentAccount?> getCurrentAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentPhone = prefs.getString(_currentPhoneKey);
    if (currentPhone == null || currentPhone.isEmpty) return null;
    final accounts = await _loadAccounts();
    for (final acc in accounts) {
      if (acc.phone == currentPhone) return acc;
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentPhoneKey);
  }

  Future<List<StudentOrder>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => StudentOrder.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveOrders(List<StudentOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
    await prefs.setString(_ordersKey, encoded);
  }
}
