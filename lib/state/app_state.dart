import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/loyalty_models.dart';

enum AppRole { owner, client }

class AppState extends ChangeNotifier {
  AppState() {
    _load();
  }

  bool _notifyScheduled = false;

  /// Evita el assert `_dependents.isEmpty` al sustituir pantallas que aún
  /// dependen del [Provider] en el mismo frame que [notifyListeners].
  void _notifyNextFrame() {
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      notifyListeners();
    });
  }

  static const _kBlob = 'fidelitity_local_data_v2';
  static const _kLegacyFranchises = 'local_franchises_json';
  static const _kOwnerFranchiseeId = 'owner_franchisee_id';
  static const _kOwnerFranchiseeName = 'owner_franchisee_name';
  static const _kClientFranchiseeId = 'client_franchisee_id';
  static const _kClientFranchiseeName = 'client_franchisee_name';
  static const _kOwnerPasswordHash = 'owner_password_hash';

  AppRole? _activeRole;
  int? _ownerFranchiseeId;
  String _ownerFranchiseeName = '';
  int? _clientFranchiseeId;
  String _clientFranchiseeName = '';
  bool _ownerPasswordIsSet = false;
  bool _ownerSessionActive = false;

  int _nextFranchiseeId = 1;
  List<Franchisee> _franchisees = [];
  int _nextCouponId = 1;
  List<StoredCoupon> _coupons = [];

  AppRole? get activeRole => _activeRole;
  int? get ownerFranchiseeId => _ownerFranchiseeId;
  String get ownerFranchiseeName => _ownerFranchiseeName;
  int? get clientFranchiseeId => _clientFranchiseeId;
  String get clientFranchiseeName => _clientFranchiseeName;

  bool get hasOwnerPasswordConfigured => _ownerPasswordIsSet;
  bool get ownerSessionActive => _ownerSessionActive;

  List<Franchisee> get franchisees => List.unmodifiable(_franchisees);

  static String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  String _newPublicToken() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_';
    final r = Random.secure();
    while (true) {
      final t = List.generate(24, (_) => chars[r.nextInt(chars.length)]).join();
      if (!_coupons.any((c) => c.publicToken == t)) return t;
    }
  }

  void _bumpIdsFromData() {
    for (final f in _franchisees) {
      if (f.id >= _nextFranchiseeId) _nextFranchiseeId = f.id + 1;
    }
    for (final c in _coupons) {
      if (c.id >= _nextCouponId) _nextCouponId = c.id + 1;
    }
  }

  Future<void> _persistBlob() async {
    final p = await SharedPreferences.getInstance();
    final map = {
      'nextFranchiseeId': _nextFranchiseeId,
      'franchisees': _franchisees.map((e) => e.toJson()).toList(),
      'nextCouponId': _nextCouponId,
      'coupons': _coupons.map((e) => e.toJson()).toList(),
    };
    await p.setString(_kBlob, jsonEncode(map));
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _ownerFranchiseeId = p.getInt(_kOwnerFranchiseeId);
    _ownerFranchiseeName = p.getString(_kOwnerFranchiseeName) ?? '';
    _clientFranchiseeId = p.getInt(_kClientFranchiseeId);
    _clientFranchiseeName = p.getString(_kClientFranchiseeName) ?? '';
    final ph = p.getString(_kOwnerPasswordHash);
    _ownerPasswordIsSet = ph != null && ph.isNotEmpty;

    final raw = p.getString(_kBlob);
    if (raw != null && raw.isNotEmpty) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        _nextFranchiseeId = (m['nextFranchiseeId'] as num?)?.toInt() ?? 1;
        final fl = m['franchisees'] as List<dynamic>? ?? [];
        _franchisees = fl.map((e) => Franchisee.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        _nextCouponId = (m['nextCouponId'] as num?)?.toInt() ?? 1;
        final cl = m['coupons'] as List<dynamic>? ?? [];
        _coupons = cl.map((e) => StoredCoupon.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        _bumpIdsFromData();
      } catch (_) {
        _franchisees = [];
        _coupons = [];
        _nextFranchiseeId = 1;
        _nextCouponId = 1;
      }
    } else {
      final legacy = p.getString(_kLegacyFranchises);
      if (legacy != null && legacy.isNotEmpty) {
        try {
          final list = jsonDecode(legacy) as List<dynamic>;
          _franchisees = list
              .map((e) => Franchisee.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
          _bumpIdsFromData();
          await _persistBlob();
        } catch (_) {
          _franchisees = [];
        }
      }
    }

    await p.remove('api_base_url');

    notifyListeners();
  }

  Franchisee? _franchiseById(int id) {
    try {
      return _franchisees.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  void _assertCodeUnique(String code, {int? exceptFranchiseId}) {
    final c = code.trim();
    if (c.isEmpty) return;
    if (_franchisees.any((f) => f.code == c && f.id != exceptFranchiseId)) {
      throw LocalLoyaltyException('Ya existe una franquicia con ese código');
    }
  }

  Future<Franchisee> createFranchise(String name, {String? code}) async {
    final n = name.trim();
    if (n.isEmpty) throw LocalLoyaltyException('El nombre es obligatorio');
    final c = (code ?? '').trim();
    _assertCodeUnique(c);
    final f = Franchisee(id: _nextFranchiseeId++, name: n, code: c);
    _franchisees = [..._franchisees, f];
    await _persistBlob();
    notifyListeners();
    return f;
  }

  Future<void> updateFranchise(int id, String name, {required String code}) async {
    final n = name.trim();
    if (n.isEmpty) throw LocalLoyaltyException('El nombre no puede estar vacío');
    final c = code.trim();
    _assertCodeUnique(c, exceptFranchiseId: id);
    final idx = _franchisees.indexWhere((e) => e.id == id);
    if (idx < 0) throw LocalLoyaltyException('Franquicia no encontrada');
    final f = Franchisee(id: id, name: n, code: c);
    _franchisees = [..._franchisees]..[idx] = f;
    await _persistBlob();
    if (_ownerFranchiseeId == id) await setOwnerFranchisee(id, f.name);
    if (_clientFranchiseeId == id) await setClientPreferredFranchisee(id, f.name);
    notifyListeners();
  }

  Future<void> removeFranchise(int id) async {
    _franchisees = _franchisees.where((e) => e.id != id).toList();
    _coupons = _coupons.where((c) => c.franchiseeId != id).toList();
    await _persistBlob();
    if (_ownerFranchiseeId == id) await setOwnerFranchisee(null);
    if (_clientFranchiseeId == id) await setClientPreferredFranchisee(null);
    notifyListeners();
  }

  Future<CouponOwnerView> createCoupon({
    required int franchiseeId,
    required String invoiceNumber,
    required String kind,
    double? discountPercent,
    double? discountAmount,
    String? rewardDescription,
    String? locationNote,
  }) async {
    final fr = _franchiseById(franchiseeId);
    if (fr == null) throw LocalLoyaltyException('Franquicia no encontrada');

    final inv = invoiceNumber.trim();
    if (inv.isEmpty) throw LocalLoyaltyException('Indica el número de factura');

    final active = _coupons.any(
      (c) => c.franchiseeId == franchiseeId && c.invoiceNumber == inv && c.status == 'active',
    );
    if (active) {
      throw LocalLoyaltyException('Ya existe un cupón activo para esta factura en esta franquicia');
    }

    if (kind == 'discount') {
      final pct = discountPercent;
      final amt = discountAmount;
      if (pct == null && amt == null) {
        throw LocalLoyaltyException('Indica porcentaje o monto de descuento');
      }
      if (pct != null && (pct < 0 || pct > 100)) {
        throw LocalLoyaltyException('El porcentaje debe estar entre 0 y 100');
      }
      if (amt != null && amt < 0) {
        throw LocalLoyaltyException('El monto no puede ser negativo');
      }
    } else {
      final r = (rewardDescription ?? '').trim();
      if (r.isEmpty) throw LocalLoyaltyException('Describe la regalía');
      rewardDescription = r;
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final token = _newPublicToken();
    final row = StoredCoupon(
      id: _nextCouponId++,
      franchiseeId: franchiseeId,
      locationNote: locationNote?.trim().isEmpty == true ? null : locationNote?.trim(),
      invoiceNumber: inv,
      kind: kind,
      discountPercent: kind == 'discount' ? discountPercent : null,
      discountAmount: kind == 'discount' ? discountAmount : null,
      rewardDescription: kind == 'reward' ? rewardDescription : null,
      publicToken: token,
      status: 'active',
      createdAtIso: now,
    );
    _coupons = [..._coupons, row];
    await _persistBlob();
    notifyListeners();
    return row.toOwnerView(fr.name);
  }

  CouponClientView? resolveToken(String token) {
    final t = token.trim();
    if (t.isEmpty) return null;
    try {
      final c = _coupons.firstWhere((x) => x.publicToken == t);
      final fr = _franchiseById(c.franchiseeId);
      if (fr == null) return null;
      return c.toClientView(fr.name, fr.code);
    } catch (_) {
      return null;
    }
  }

  Future<CouponClientView> redeemToken(String token) async {
    final t = token.trim();
    final idx = _coupons.indexWhere((x) => x.publicToken == t);
    if (idx < 0) throw LocalLoyaltyException('Cupón no encontrado');
    final c = _coupons[idx];
    if (c.status != 'active') {
      throw LocalLoyaltyException('Cupón no disponible (estado: ${c.status})');
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final updated = c.copyWith(status: 'redeemed', redeemedAtIso: now);
    _coupons = [..._coupons]..[idx] = updated;
    await _persistBlob();
    notifyListeners();
    final fr = _franchiseById(updated.franchiseeId);
    if (fr == null) throw LocalLoyaltyException('Franquicia no encontrada');
    return updated.toClientView(fr.name, fr.code);
  }

  void setActiveRole(AppRole? role) {
    if (role == AppRole.owner && _activeRole != AppRole.owner) {
      _ownerSessionActive = false;
    }
    _activeRole = role;
    _notifyNextFrame();
  }

  Future<void> setOwnerAccessPassword(String password) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kOwnerPasswordHash, _hashPassword(password));
    _ownerPasswordIsSet = true;
    _ownerSessionActive = false;
    _notifyNextFrame();
  }

  Future<bool> tryOwnerLogin(String password) async {
    final p = await SharedPreferences.getInstance();
    final h = p.getString(_kOwnerPasswordHash);
    if (h == null || h.isEmpty) return false;
    if (h != _hashPassword(password)) return false;
    _ownerSessionActive = true;
    _notifyNextFrame();
    return true;
  }

  Future<bool> verifyOwnerPassword(String password) async {
    final p = await SharedPreferences.getInstance();
    final h = p.getString(_kOwnerPasswordHash);
    if (h == null || h.isEmpty) return false;
    return h == _hashPassword(password);
  }

  void ownerLogout() {
    _ownerSessionActive = false;
    _notifyNextFrame();
  }

  Future<void> clearOwnerAccessPassword() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kOwnerPasswordHash);
    _ownerPasswordIsSet = false;
    _ownerSessionActive = false;
    _notifyNextFrame();
  }

  Future<void> setOwnerFranchisee(int? id, [String name = '']) async {
    if (id == null) {
      _ownerFranchiseeId = null;
      _ownerFranchiseeName = '';
      final p = await SharedPreferences.getInstance();
      await p.remove(_kOwnerFranchiseeId);
      await p.remove(_kOwnerFranchiseeName);
    } else {
      _ownerFranchiseeId = id;
      _ownerFranchiseeName = name;
      final p = await SharedPreferences.getInstance();
      await p.setInt(_kOwnerFranchiseeId, id);
      await p.setString(_kOwnerFranchiseeName, name);
    }
    notifyListeners();
  }

  Future<void> setClientPreferredFranchisee(int? id, [String name = '']) async {
    _clientFranchiseeId = id;
    _clientFranchiseeName = name;
    final p = await SharedPreferences.getInstance();
    if (id == null) {
      await p.remove(_kClientFranchiseeId);
      await p.remove(_kClientFranchiseeName);
    } else {
      await p.setInt(_kClientFranchiseeId, id);
      await p.setString(_kClientFranchiseeName, name);
    }
    notifyListeners();
  }
}
