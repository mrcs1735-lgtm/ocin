import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';

/// Kontrak layanan akun. Implementasi cloud cukup mengganti [LocalAccountService]
/// di `main.dart`; UI tidak perlu diubah.
abstract class AccountService {
  ValueListenable<Account?> get currentAccount;

  Account? get account => currentAccount.value;

  bool get isSignedIn => account != null;

  Future<Account> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Account> signIn({required String email, required String password});

  Future<void> signOut();

  Future<Account> updateName(String name);
}

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Akun disimpan lokal. Ini bukan sistem autentikasi produksi: kata sandi
/// di-hash agar tidak tersimpan apa-adanya, tapi tetap bisa diganti cloud.
class LocalAccountService implements AccountService {
  static const accountsKey = 'ocin_accounts_v1';
  static const activeEmailKey = 'ocin_active_account_email';
  static const _salt = 'ocin-local-demo-v1';

  final SharedPreferences _prefs;
  late final ValueNotifier<Account?> _current;

  LocalAccountService(this._prefs) {
    _current = ValueNotifier<Account?>(
      _readAccount(_prefs.getString(activeEmailKey)),
    );
  }

  @override
  ValueListenable<Account?> get currentAccount => _current;

  @override
  Account? get account => _current.value;

  @override
  bool get isSignedIn => account != null;

  Map<String, Map<String, dynamic>> get _accounts {
    final raw = _prefs.getString(accountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
      );
    } catch (_) {
      return <String, Map<String, dynamic>>{};
    }
  }

  Future<void> _writeAccounts(Map<String, Map<String, dynamic>> accounts) =>
      _prefs.setString(accountsKey, jsonEncode(accounts));

  Account? _readAccount(String? email) {
    if (email == null) return null;
    final data = _accounts[email.toLowerCase()];
    if (data == null) return null;
    return Account.fromJson(data);
  }

  String _normalizeEmail(String raw) {
    final email = raw.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const AuthException('Masukkan alamat email yang valid.');
    }
    return email;
  }

  String _hash(String password) =>
      sha256.convert(utf8.encode('$_salt:$password')).toString();

  @override
  Future<Account> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = _normalizeEmail(email);
    final cleanName = name.trim();
    if (cleanName.length < 2) {
      throw const AuthException('Nama minimal 2 karakter.');
    }
    if (password.length < 6) {
      throw const AuthException('Kata sandi minimal 6 karakter.');
    }

    final accounts = _accounts;
    if (accounts.containsKey(normalized)) {
      throw const AuthException('Email ini sudah terdaftar di perangkat.');
    }

    final account = Account(
      email: normalized,
      name: cleanName,
      createdAt: DateTime.now(),
    );
    accounts[normalized] = {
      ...account.toJson(),
      'passwordHash': _hash(password),
    };
    await _writeAccounts(accounts);
    await _prefs.setString(activeEmailKey, normalized);
    _current.value = account;
    return account;
  }

  @override
  Future<Account> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = _normalizeEmail(email);
    final data = _accounts[normalized];
    if (data == null) {
      throw const AuthException('Akun belum terdaftar di perangkat ini.');
    }
    if (data['passwordHash'] != _hash(password)) {
      throw const AuthException('Kata sandi salah.');
    }

    await _prefs.setString(activeEmailKey, normalized);
    final account = Account.fromJson(data);
    _current.value = account;
    return account;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(activeEmailKey);
    _current.value = null;
  }

  @override
  Future<Account> updateName(String name) async {
    final current = account;
    if (current == null) {
      throw const AuthException('Masuk ke akun dulu ya.');
    }
    final cleanName = name.trim();
    if (cleanName.length < 2) {
      throw const AuthException('Nama minimal 2 karakter.');
    }

    final accounts = _accounts;
    final data = accounts[current.email];
    if (data == null) {
      throw const AuthException('Akun tidak ditemukan.');
    }
    data['name'] = cleanName;
    await _writeAccounts(accounts);

    final updated = Account(
      email: current.email,
      name: cleanName,
      createdAt: current.createdAt,
    );
    _current.value = updated;
    return updated;
  }
}
