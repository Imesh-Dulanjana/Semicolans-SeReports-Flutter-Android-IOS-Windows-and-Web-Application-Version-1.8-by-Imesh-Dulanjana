// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_string_interpolations, avoid_print, unnecessary_import

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_interceptor/http/intercepted_http.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:sereports/constants.dart';
import 'package:sereports/repository/auth_repo.dart';
import 'package:sereports/utils/interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Custom exception for API errors.
class ApiException implements Exception {
  ApiException(this.errorMessage);
  String errorMessage;

  @override
  String toString() => errorMessage;
}

// ─────────────────────────────────────────────────────────────────────────────
// LoginResult
// Returned by [Api.loginCompany] instead of a bare int so that specific
// error messages can be surfaced in the UI without any magic status-code
// mapping in multiple places.
// ─────────────────────────────────────────────────────────────────────────────

/// Outcome of a login attempt.
///
/// On success  → [success] is true, [token] carries the raw Bearer value.
/// On failure  → [success] is false, [errorMessage] contains the message to
///               show the user.
class LoginResult {
  final bool success;
  final String? token;
  final String? errorMessage;

  const LoginResult({
    required this.success,
    this.token,
    this.errorMessage,
  });

  /// Convenience constructor for successful logins.
  const LoginResult.ok(String token)
      : success = true,
        token = token,
        errorMessage = null;

  /// Convenience constructor for failed logins.
  const LoginResult.fail(String message)
      : success = false,
        token = null,
        errorMessage = message;
}

/// Central API utility class.
/// All HTTP calls to the backend go through this class.
/// Authenticated requests use [SeReportInterceptor] to attach the JWT header.
class Api {
  // ---------------------------------------------------------------------------
  // Endpoint Definitions
  // ---------------------------------------------------------------------------

  static String companyName = "${baseUrl}user/get-user-details";

  /// Returns the full user-account row (all chk* columns) for the
  /// currently-authenticated user.  The backend must return the row as a JSON
  /// object under the key "data".
  static String userPermissions = "${baseUrl}user/get-user-permissions";

  // Supplier endpoints
  static String getSupplierNameList =
      "${baseUrl}suppliers/get-all-suppliers-name-list";
  static String getSupplierDetails = "${baseUrl}suppliers/supplier-details";
  static String getCreditorDetailsList =
      "${baseUrl}suppliers-creditor/get-creditor-details-list";
  static String getSupplierPayableList = "${baseUrl}suppliers/payable-details";

  // Customer endpoints
  static String getCustomerDetails =
      "${baseUrl}customers/get-customers-details";
  static String getCustomerDebitors = "${baseUrl}customers/get-debtor-details";
  static String getCustomerRecivables =
      "${baseUrl}receivables/receivable-details";

  // Bank endpoints
  static String getBankNameList = "${baseUrl}bank-details/get-all-bank-names";
  static String getBankDetails = "${baseUrl}bank-details/get-all-bank-details";
  static String getBankTransactions =
      "${baseUrl}banking/bank-transaction-details";
  static String getBankDetailsWithSummary =
      "${baseUrl}banks/bank-details-with-summary";
  static String getBankTransactionDetails =
      "${baseUrl}banks/bank-transaction-details";
  static String getChequeTransactionDetails =
      "${baseUrl}banks/cheque-transaction-details";

  // Sales endpoints
  static String getSalesSummary = "${baseUrl}sales-summary/summary-details";
  static String getSalesDetails = "${baseUrl}sales/sales-details";

  // Purchase endpoints
  static String getPurchaseSummary =
      "${baseUrl}purchase-summary/summary-details";
  static String getPurchaseDetails = "${baseUrl}purchases/purchase-details";

  // Income / Expenses
  static String getIncomeExpensesDetails = "${baseUrl}income-expenses/details";

  // Dashboard
  static String dashboardSummary = "${baseUrl}dashboards/summary";

  // Product & Category
  static String getCategoryNameList =
      "${baseUrl}categories/get-all-category-name-list";
  static String getSubCategoryNameList =
      "${baseUrl}sub-categories/get-all-sub-category-name-list";
  static String getProductAll = "${baseUrl}products/get-all-product";

  // Invoice
  static String lookupItemByBarcode = "${baseUrl}invoice/item-lookup";
  static String createInvoice = "${baseUrl}invoice/create";
  static String calculatePrice = "${baseUrl}invoice/calculate-price";
  static String checkPriceLink = "${baseUrl}invoice/check-price-link";
  static String lastInvPriceByCustomer =
      "${baseUrl}invoice/last-inv-price-by-customer";
  static String lastInvPriceByItem = "${baseUrl}invoice/last-inv-price-by-item";

  // Query parameter keys
  static String searchText = "searchText";
  static String categoryId = "categoryId";

  // ---------------------------------------------------------------------------
  // GET Request
  // Uses [SeReportInterceptor] to automatically attach the Bearer JWT token.
  // ---------------------------------------------------------------------------
  static Future<Map<String, dynamic>> get({
    required final String url,
    required final Map<String, dynamic> parameter,
  }) async {
    try {
      final interceptedHttp = InterceptedHttp.build(interceptors: [
        SeReportInterceptor(),
      ]);
      print(url);
      print(parameter);
      final response =
          await interceptedHttp.get(url.toUri(), params: parameter);

      if (response.statusCode == 200) {
        final responseMap = jsonDecode(response.body);
        print(responseMap);
        return Map<String, dynamic>.from(responseMap);
      } else if (response.statusCode == 404) {
        return Future.error(
          "Error while fetching.",
          StackTrace.fromString("${response.body}"),
        );
      } else {
        return Future.error(
          "Error while fetching. Try again!",
          StackTrace.fromString("${response.body}"),
        );
      }
    } on SocketException {
      return Future.error('No Internet connection 😑');
    } on FormatException {
      return Future.error('Bad response format 👎');
    } on Exception {
      return Future.error('Unexpected error 😢');
    } catch (e, stackTrace) {
      print("Error occurred: $e");
      print("StackTrace: $stackTrace");
      return Future.error('Unexpected error 😢');
    }
  }

  // ---------------------------------------------------------------------------
  // POST Request
  // Uses [SeReportInterceptor] to automatically attach the Bearer JWT token.
  // ---------------------------------------------------------------------------
  static Future<Map<String, dynamic>> post({
    required final String url,
    required final Map<String, dynamic> body,
  }) async {
    try {
      final interceptedHttp = InterceptedHttp.build(interceptors: [
        SeReportInterceptor(),
      ]);
      print(url);
      print(body);
      final response = await interceptedHttp.post(
        url.toUri(),
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseMap = jsonDecode(response.body);
        print(responseMap);
        return Map<String, dynamic>.from(responseMap);
      } else if (response.statusCode == 404) {
        return Future.error(
          "Error while fetching.",
          StackTrace.fromString("${response.body}"),
        );
      } else {
        return Future.error(
          "Error while fetching. Try again!",
          StackTrace.fromString("${response.body}"),
        );
      }
    } on SocketException {
      return Future.error('No Internet connection 😑');
    } on FormatException {
      return Future.error('Bad response format 👎');
    } on Exception {
      return Future.error('Unexpected error 😢');
    } catch (e, stackTrace) {
      print("Error occurred: $e");
      print("StackTrace: $stackTrace");
      return Future.error('Unexpected error 😢');
    }
  }

  // ---------------------------------------------------------------------------
  // Login
  //
  // Does NOT use the interceptor because the JWT does not exist yet at the time
  // of login.  Returns a [LoginResult] instead of a bare int so that specific,
  // user-friendly error messages can be surfaced without magic number mapping
  // across multiple files.
  //
  // Expected backend HTTP status codes:
  //   200  → credentials valid, SeReportsLogin granted, subscription active.
  //           JWT is in the "Authorization: Bearer <token>" response header.
  //   401  → username / password / pin combination is wrong.
  //   403  → credentials are valid but the user has no SeReportsLogin access.
  //   402  → credentials valid, SeReportsLogin granted, but the subscription
  //           (ExpiryDate in tbl_CompanyDetails) has expired.
  //   Any other non-200 code is treated as a generic login failure.
  //
  // The backend is expected to return a JSON body with a "message" key on
  // failure, e.g. {"message": "Invalid credentials"}.  When that key is absent
  // or the body is unparseable, a sensible default is used.
  // ---------------------------------------------------------------------------
  static Future<LoginResult> loginCompany(
      String username, String password, String pinnumber) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    AuthRepo authRepo = AuthRepo(preferences);

    try {
      final response = await http.post(
        Uri.parse('$loginUrl'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(<String, Object>{
          "username": username.trim(),
          "password": password.trim(),
          "pinnumber": pinnumber.trim(),
        }),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200) {
        // ── Success path ──────────────────────────────────────────────────
        final String authorization =
            response.headers['authorization'].toString();
        final String token = authorization.split("Bearer ").last.trim();
        await authRepo.saveToken(token);
        return LoginResult.ok(token);
      }

      // ── Failure path: parse the body for a server-supplied message ────────
      String serverMessage = _extractMessage(response.body);

      switch (response.statusCode) {
        case 401:
          // Invalid username, password or pin number.
          return LoginResult.fail(
            serverMessage.isNotEmpty
                ? serverMessage
                : 'Invalid username, password or pin number.',
          );

        case 403:
          // Valid credentials but no SeReportsLogin access.
          return LoginResult.fail(
            serverMessage.isNotEmpty
                ? serverMessage
                : 'You do not have access for SeReports.',
          );

        case 402:
          // Subscription expired (ExpiryDate < today in tbl_CompanyDetails).
          return LoginResult.fail(
            serverMessage.isNotEmpty
                ? serverMessage
                : 'Your SeReports Subscription has expired.',
          );

        default:
          return LoginResult.fail(
            serverMessage.isNotEmpty
                ? serverMessage
                : 'Login failed. Please try again.',
          );
      }
    } on SocketException {
      return const LoginResult.fail(
          'No internet connection. Please check your network.');
    } on FormatException {
      return const LoginResult.fail('Unexpected response from server.');
    } catch (e) {
      print('loginCompany error: $e');
      return LoginResult.fail('Login failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Get User Permissions
  //
  // Called immediately after a successful login to retrieve the full
  // tbl_UserAccounts row for the authenticated user.  The JWT (already saved
  // to SharedPreferences by loginCompany) is attached automatically by
  // [SeReportInterceptor].
  //
  // The backend must return a JSON object under the "data" key that contains
  // all chk* columns plus the user identity fields.
  // ---------------------------------------------------------------------------
  static Future<Map<String, dynamic>> getUserPermissions() async {
    return await Api.get(url: Api.userPermissions, parameter: {});
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  /// Tries to extract a "message" or "error" string from a JSON response body.
  /// Returns an empty string if parsing fails or neither key exists.
  static String _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        return (decoded['message'] ?? decoded['error'] ?? '').toString().trim();
      }
    } catch (_) {}
    return '';
  }

  // ---------------------------------------------------------------------------
  // Dev/Test helper — remove or keep commented for production
  // ---------------------------------------------------------------------------
  static test() async {
    final response =
        await http.get("http://192.168.1.15:8081/api/v1/test".toUri());
    print(response.body);
  }
}
