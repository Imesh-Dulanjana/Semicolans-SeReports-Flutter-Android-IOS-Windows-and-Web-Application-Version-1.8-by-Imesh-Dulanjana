// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:sereports/model/user_permissions.dart';
import 'package:sereports/screen/auth_screen/login.dart';
import 'package:sereports/utils/api.dart';
import 'package:sereports/utils/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles all authentication-related operations:
/// - Login with username, password, and pin number
/// - Multi-step server-side validation (credentials → SeReportsLogin → ExpiryDate)
/// - Post-login permission fetching and local caching
/// - JWT token storage and expiry checks
/// - Logout and session redirect
class AuthRepo {
  final SharedPreferences _preferences;

  // Global navigator key used for context-free navigation (e.g. token expiry redirect)
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  AuthRepo(this._preferences);

  // SharedPreferences keys for token storage
  final String _tokenKey = 'jwt_token';
  final String _expiryKey = 'jwt_expiry';

  // ---------------------------------------------------------------------------
  // Login
  //
  // Full validation flow (all enforced by the backend):
  //   1. Check username + password + pinnumber against tbl_UserAccounts.
  //      → HTTP 401 on mismatch.
  //   2. Check SeReportsLogin == 1 in tbl_UserAccounts.
  //      → HTTP 403 when the column is empty/not 1.
  //   3. Check ExpiryDate in tbl_CompanyDetails (matched by pinnumber).
  //      → HTTP 402 when ExpiryDate < today.
  //   4. All checks pass → HTTP 200 + JWT in Authorization header.
  //
  // On HTTP 200:
  //   - The JWT is saved to SharedPreferences.
  //   - User permissions are fetched from the backend and stored in
  //     [UserSession] so every screen can check them without another round-trip.
  //
  // Returns a [LoginResult] whose [errorMessage] is always set on failure,
  // ready to be shown directly to the user.
  // ---------------------------------------------------------------------------
  Future<LoginResult> login(
      String username, String password, String pinnumber) async {
    try {
      // Step 1-3 happen server-side; the result tells us exactly what failed.
      final result = await Api.loginCompany(username, password, pinnumber);

      if (result.success) {
        // Step 4 – fetch and cache the user's permission flags.
        await _fetchAndCachePermissions();
      }

      return result;
    } catch (e) {
      print('AuthRepo.login error: $e');
      return LoginResult.fail('Login failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Permission Fetching
  // Calls the backend immediately after a successful login to retrieve all
  // chk* columns from tbl_UserAccounts and stores them in [UserSession].
  // A failure here is non-fatal – the user is still logged in but permissions
  // will default to false (deny-all) until a retry succeeds.
  // ---------------------------------------------------------------------------
  Future<void> _fetchAndCachePermissions() async {
    try {
      final response = await Api.getUserPermissions();

      // The backend wraps the user row under a "data" key.
      final dynamic raw = response['data'];
      if (raw == null) {
        print('AuthRepo: no "data" field in permissions response');
        return;
      }

      final Map<String, dynamic> userMap =
          raw is Map<String, dynamic> ? raw : Map<String, dynamic>.from(raw);

      final perms = UserPermissions.fromJson(userMap);
      await UserSession.instance.savePermissions(perms);
      print('AuthRepo: permissions cached for ${perms.userName}');
    } catch (e) {
      // Non-fatal – log and continue.  The UI defaults to deny-all.
      print('AuthRepo._fetchAndCachePermissions error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Token Management
  // ---------------------------------------------------------------------------

  /// Saves the JWT token with an expiry date (default: 1 day).
  Future<void> saveToken(String token, {int expiryDays = 1}) async {
    await _preferences.setString(_tokenKey, token);
    final expiry =
        DateTime.now().add(Duration(days: expiryDays)).millisecondsSinceEpoch;
    await _preferences.setInt(_expiryKey, expiry);
  }

  /// Returns the saved token if it exists and has not expired.
  /// Returns null and clears storage if the token is expired.
  Future<String?> getToken() async {
    final token = _preferences.getString(_tokenKey);
    final expiry = _preferences.getInt(_expiryKey);

    if (token == null || expiry == null) {
      return null;
    }

    // Check expiry
    if (DateTime.now().millisecondsSinceEpoch > expiry) {
      await logout();
      return null;
    }

    return token;
  }

  /// Clears the stored token, expiry, and all cached permissions.
  Future<void> logout() async {
    await _preferences.remove(_tokenKey);
    await _preferences.remove(_expiryKey);
    await UserSession.instance.clear();
  }

  /// Returns true if a valid, non-expired token exists in storage.
  Future<bool> isLoggedIn() async {
    return await getToken() != null;
  }

  // ---------------------------------------------------------------------------
  // Navigation Helper
  // ---------------------------------------------------------------------------

  /// Clears the navigation stack and redirects to the LoginScreen.
  /// Used when a token expires mid-session.
  void redirectToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}
