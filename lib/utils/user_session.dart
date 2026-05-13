// ignore_for_file: avoid_print

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:sereports/model/user_permissions.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global singleton that holds the currently-logged-in user's permissions.
///
/// Usage (read):
///   UserSession.instance.permissions?.chkSalaryPayment
///
/// Usage (guard a feature):
///   if (!UserSession.instance.can('chkSalaryPayment')) {
///     showErrorSnackBar(context, "You don't have access for this option.");
///     return;
///   }
///
/// The session is populated by [AuthRepo.login] immediately after a successful
/// credential check and is cleared on logout.
class UserSession {
  UserSession._();
  static final UserSession instance = UserSession._();

  // ── Storage key ───────────────────────────────────────────────────────────
  static const String _permissionsKey = 'user_permissions_json';

  // ── In-memory cache ───────────────────────────────────────────────────────
  UserPermissions? _permissions;

  /// The full permissions object for the logged-in user.
  /// Null when no user is currently authenticated.
  UserPermissions? get permissions => _permissions;

  // ── Persistence ───────────────────────────────────────────────────────────

  /// Saves [perms] to memory and to SharedPreferences so the session survives
  /// app restarts (within the JWT validity window).
  Future<void> savePermissions(UserPermissions perms) async {
    _permissions = perms;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_permissionsKey, jsonEncode(perms.toJson()));
    } catch (e) {
      print('UserSession.savePermissions error: $e');
    }
  }

  /// Loads permissions that were previously persisted in SharedPreferences.
  /// Call this once at app startup (e.g. in [main] or [SplashScreen]) so that
  /// the session is available before any screen checks permissions.
  Future<void> loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_permissionsKey);
      if (raw != null && raw.isNotEmpty) {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _permissions = UserPermissions.fromJson(json);
      }
    } catch (e) {
      print('UserSession.loadFromPrefs error: $e');
      _permissions = null;
    }
  }

  /// Clears permissions from memory and from SharedPreferences.
  /// Call this on logout.
  Future<void> clear() async {
    _permissions = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_permissionsKey);
    } catch (e) {
      print('UserSession.clear error: $e');
    }
  }

  // ── Permission check ──────────────────────────────────────────────────────

  /// Returns true if the current user has access to the feature identified by
  /// [permissionKey].  The key must match the exact field name on
  /// [UserPermissions] (case-sensitive, same spelling as the DB column).
  ///
  /// Returns false if no user is loaded or the field is not found.
  ///
  /// Example:
  ///   UserSession.instance.can('chkSalaryPayment')
  bool can(String permissionKey) {
    if (_permissions == null) return false;
    final map = _permissions!.toJson();
    final value = map[permissionKey];
    if (value == null) return false;
    if (value is bool) return value;
    return false;
  }

  // ── Convenience guard ────────────────────────────────────────────────────

  /// Call this at the top of any feature handler.
  /// If the user lacks access, shows a snackbar and returns false so the
  /// caller can bail out early.
  ///
  /// Example:
  ///   if (!UserSession.instance.guard(context, 'chkSalaryPayment')) return;
  bool guard(BuildContext context, String permissionKey,
      {String? customMessage}) {
    if (can(permissionKey)) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          customMessage ?? "You don't have access for this option.",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
    return false;
  }

  // ── Identity helpers ──────────────────────────────────────────────────────

  String get displayName =>
      _permissions?.cName ?? _permissions?.userName ?? 'User';

  String get userCode => _permissions?.userCode ?? '';

  String get pinnumber => _permissions?.pinnumber ?? '';

  bool get isLoggedIn => _permissions != null;
}
