// ignore_for_file: use_super_parameters, library_private_types_in_public_api, unused_local_variable, avoid_unnecessary_containers, avoid_print, unused_field, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:sereports/constants.dart';
import 'package:sereports/repository/auth_repo.dart';
import 'package:sereports/screen/dashboard/dashbaord.dart';
import 'package:sereports/utils/user_session.dart';
import 'package:sereports/widget/snackbar.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Login screen for SeReports.
/// Accepts username, password, and pin number.
///
/// Validation flow (enforced server-side):
///   1. Check username + password + pinnumber in tbl_UserAccounts.
///   2. Check SeReportsLogin == 1 in tbl_UserAccounts.
///   3. Check ExpiryDate in tbl_CompanyDetails (matched by pinnumber).
///
/// Each failure returns a specific, user-friendly error message.
/// On full success the JWT is saved, permissions are fetched, and the user
/// is navigated to the Dashboard.
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Text controllers for the three input fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _pinnumberController = TextEditingController();

  // UI state
  bool _isLoading = false;

  // Password / pin visibility toggles
  bool _showPassword = false;
  bool _showPinnumber = false;

  // Per-field validation error messages (null = no error)
  String? _emailError;
  String? _passwordError;
  String? _pinnumberError;

  @override
  void initState() {
    super.initState();
    // If a valid token already exists, skip login and go straight to Dashboard.
    _checkExistingLogin();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _pinnumberController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Client-side field validation
  // Checks that all three fields are non-empty before hitting the server.
  // Returns true only when all fields pass.
  // ---------------------------------------------------------------------------
  bool _validateFields() {
    setState(() {
      _emailError =
          _emailController.text.trim().isEmpty ? 'Username is required' : null;
      _passwordError =
          _passwordController.text.isEmpty ? 'Password is required' : null;
      _pinnumberError = _pinnumberController.text.trim().isEmpty
          ? 'Pin number is required'
          : null;
    });

    return _emailError == null &&
        _passwordError == null &&
        _pinnumberError == null;
  }

  // ---------------------------------------------------------------------------
  // Login
  //
  // 1. Validates that all fields are filled in (client-side).
  // 2. Calls [AuthRepo.login] which:
  //      a. Sends credentials to the backend.
  //      b. If HTTP 200 is returned, saves the JWT and fetches user permissions.
  //      c. Returns a [LoginResult] with a specific [errorMessage] on failure.
  // 3. Shows the exact server error message to the user.
  // 4. On success navigates to the Dashboard.
  // ---------------------------------------------------------------------------
  Future<void> _login() async {
    if (!_validateFields()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();

      final String username = _emailController.text.trim();
      final String password = _passwordController.text;
      final String pinnumber = _pinnumberController.text.trim();

      // The backend validates:
      //   • username + password + pinnumber (HTTP 401 on mismatch)
      //   • SeReportsLogin access          (HTTP 403 when column is empty)
      //   • ExpiryDate vs today            (HTTP 402 when expired)
      final result =
          await AuthRepo(preferences).login(username, password, pinnumber);

      if (result.success) {
        showSuccessSnackBar(context, 'Login successful!');
        _navigateToDashboard();
      } else {
        // Show the exact message returned by the server so the user gets a
        // clear, actionable explanation for every failure scenario:
        //   • "Invalid username, password or pin number."
        //   • "You do not have access for SeReports."
        //   • "Your SeReports Subscription has expired."
        showErrorSnackBar(
          context,
          result.errorMessage ?? 'Login failed. Please try again.',
        );
      }
    } catch (e) {
      showErrorSnackBar(context, 'Login failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Checks for an existing valid JWT and cached permissions.
  /// Redirects to Dashboard if both are present.
  Future<void> _checkExistingLogin() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final isLoggedIn = await AuthRepo(preferences).isLoggedIn();
    if (isLoggedIn) {
      // Restore the permissions that were cached on the previous login.
      await UserSession.instance.loadFromPrefs();
      if (mounted) {
        _navigateToDashboard();
      }
    }
  }

  /// Replaces the current route with the DashboardScreen.
  void _navigateToDashboard() {
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DashbaordScreen()));
  }

  // ---------------------------------------------------------------------------
  // Reusable text field builder
  // Renders a styled TextField with optional error display and suffix icon.
  // ---------------------------------------------------------------------------
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    Widget? suffixIcon,
  }) {
    final bool hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radiusValue),
            border: Border.all(
              color: hasError ? Colors.red.shade400 : const Color(0xFFDDE1E7),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: grayColorForHintText, fontSize: 14),
              prefixIcon: Icon(
                icon,
                size: 20,
                color:
                    hasError ? Colors.red.shade400 : const Color(0xFF9AA0A6),
              ),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
        // Show inline error message with icon when validation fails
        if (hasError) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 13, color: Colors.red.shade400),
              const SizedBox(width: 4),
              Text(
                errorText,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.red.shade400,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Builds the eye icon button used to toggle password/pin visibility.
  Widget _buildEyeToggle({
    required bool isVisible,
    required VoidCallback onToggle,
  }) {
    return IconButton(
      onPressed: onToggle,
      icon: Icon(
        isVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        size: 20,
        color: const Color(0xFF9AA0A6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      splashRadius: 18,
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // --- Header / Logo ---
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      child: Image.asset(
                        'assets/icon/logo.png',
                        height: 150,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Welcome to SeReports',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Please Login!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),

                // --- Form Fields ---
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username field
                    _buildTextField(
                      controller: _emailController,
                      hint: 'User Name',
                      icon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.text,
                      errorText: _emailError,
                    ),

                    const SizedBox(height: 16),

                    // Password field with visibility toggle
                    _buildTextField(
                      controller: _passwordController,
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: !_showPassword,
                      errorText: _passwordError,
                      suffixIcon: _buildEyeToggle(
                        isVisible: _showPassword,
                        onToggle: () =>
                            setState(() => _showPassword = !_showPassword),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Pin Number field with visibility toggle.
                    // The pin number is a 3rd factor provided by the administrator.
                    // It is sent to the backend alongside username and password.
                    _buildTextField(
                      controller: _pinnumberController,
                      hint: 'Pin Number',
                      icon: Icons.pin_outlined,
                      obscure: !_showPinnumber,
                      errorText: _pinnumberError,
                      suffixIcon: _buildEyeToggle(
                        isVisible: _showPinnumber,
                        onToggle: () =>
                            setState(() => _showPinnumber = !_showPinnumber),
                      ),
                    ),

                    // Helper text shown when pin field has no error
                    if (_pinnumberError == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5, left: 4),
                        child: Text(
                          'Enter the pin number provided by your administrator.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),

                    const SizedBox(height: 28),

                    // --- Login Button ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kButtonColor,
                          elevation: 2,
                          shadowColor: kButtonColor.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(radiusValue),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              )
                            : const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
