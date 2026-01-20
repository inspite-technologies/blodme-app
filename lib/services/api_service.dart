import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'storage_service.dart';
import '../main.dart';

class ApiService {
  // Update this with your actual API base URL
  //static const String baseUrl = 'http://bloodme.in/api';
  static const String baseUrl = 'http://192.168.1.16:3000';
  final Logger _logger = Logger();
  String? _token;

  // Constructor - automatically load token from storage
  ApiService() {
    _initToken();
  }

  // Initialize token from storage
  Future<void> _initToken() async {
    _token = StorageService.getToken();
    if (_token != null) {
      _logger.i('ApiService: Token loaded from storage on init');
    }
  }

  void setToken(String token) {
    _token = token;
    _logger.i('ApiService: Token set in memory');
  }

  void clearToken() {
    _token = null;
    _logger.i('ApiService: Token cleared from memory');
  }

  // Headers for Blood Request endpoints (req.headers.token)
  Future<Map<String, String>> _getHeaders() async {
    _logger.d('_getHeaders: Called (Blood Request format)');
    _logger.d(
        '_getHeaders: Current _token: ${_token != null ? "EXISTS" : "NULL"}');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Always try to load token if it's null
    if (_token == null) {
      _logger.d('_getHeaders: Token is null, loading from storage...');
      final storedToken = StorageService.getToken();

      if (storedToken != null && storedToken.isNotEmpty) {
        _token = storedToken;
        _logger.i('_getHeaders: Token loaded from storage successfully');
      } else {
        _logger.w('_getHeaders: WARNING - No token in storage!');
      }
    }

    // Add token header for blood request endpoints
    if (_token != null && _token!.isNotEmpty) {
      headers['token'] = _token!;
      _logger.d('_getHeaders: Token header added (custom format)');
      _logger.d('_getHeaders: Token value: ${_token!.substring(0, 20)}...');
    } else {
      _logger.e('_getHeaders: ERROR - No token to add to headers!');
    }

    return headers;
  }

  // Headers for User endpoints (token format - same as blood request)
  Future<Map<String, String>> _getUserHeaders() async {
    _logger.d('_getUserHeaders: Called (Custom token format)');
    _logger.d(
        '_getUserHeaders: Current _token: ${_token != null ? "EXISTS" : "NULL"}');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Always try to load token if it's null
    if (_token == null) {
      _logger.d('_getUserHeaders: Token is null, loading from storage...');
      final storedToken = StorageService.getToken();

      if (storedToken != null && storedToken.isNotEmpty) {
        _token = storedToken;
        _logger.i('_getUserHeaders: Token loaded from storage successfully');
      } else {
        _logger.w('_getUserHeaders: WARNING - No token in storage!');
      }
    }

    // Add token header (same format as blood request endpoints)
    if (_token != null && _token!.isNotEmpty) {
      headers['token'] = _token!;
      _logger.d('_getUserHeaders: Token header added (custom format)');
      _logger.d('_getUserHeaders: Token value: ${_token!.substring(0, 20)}...');
    } else {
      _logger.e('_getUserHeaders: ERROR - No token to add to headers!');
    }

    return headers;
  }

  dynamic _processResponse(http.Response response) {
    final responseBody = response.body;
    dynamic responseData;

    try {
      responseData = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      // If response is not JSON (e.g. HTML error page), use body as message
      responseData = {'message': responseBody};
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else if (response.statusCode == 401) {
      // Token expired or invalid - clear and redirect
      _logger.w(
          'ApiService: 401 Unauthorized - Clearing token and redirecting to login');
      clearToken();
      StorageService.clearAuthData();

      // Redirect to login (schedule after current frame to avoid navigation during build)
      Future.microtask(() {
        navigatorKey.currentState
            ?.pushNamedAndRemoveUntil('/login', (route) => false);
      });

      throw Exception('Unauthorized: Please login again');
    } else {
      final message = responseData is Map
          ? (responseData['message'] ??
              responseData['msg'] ??
              responseData['error'] ??
              'Request failed')
          : 'Request failed';
      throw Exception(message);
    }
  }

  // ==================== AUTH ====================

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final url = Uri.parse('$baseUrl/user');

      _logger.i('REGISTRATION REQUEST to: $url');
      _logger.d('Register Data: ${jsonEncode(userData)}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 20));

      _logger.i('Register Response Status: ${response.statusCode}');
      _logger.d('Register Response Body: ${response.body}');

      final responseData = _processResponse(response);

      // Registration sends OTP - no token returned
      return {
        'success': true,
        'message': responseData['message'] ?? 'OTP sent to your email',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      _logger.e('Registration Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> registerOrganization(
      Map<String, dynamic> orgData) async {
    try {
      final url = Uri.parse('$baseUrl/organization');

      _logger.i('ORG REGISTRATION REQUEST to: $url');
      _logger.d('Org Register Data: ${jsonEncode(orgData)}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(orgData),
          )
          .timeout(const Duration(seconds: 20));

      _logger.i('Org Register Response Status: ${response.statusCode}');
      _logger.d('Org Register Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message':
            responseData['message'] ?? 'Organization registered successfully',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      _logger.e('Org Registration Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp(
      String email, String otp, String? fcmToken) async {
    try {
      final url = Uri.parse('$baseUrl/user/verify');
      final body = {
        'email': email,
        'otp': otp,
        if (fcmToken != null) 'fcmToken': fcmToken,
      };

      _logger.i('OTP VERIFICATION REQUEST to: $url');
      _logger.d('Request Body: ${jsonEncode(body)}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      _logger.i('OTP Verification Response Status: ${response.statusCode}');
      _logger.d('OTP Verification Response Body: ${response.body}');

      final responseData = _processResponse(response);

      // OTP verification - sets otp=null, isVerified=true, fcmToken saved
      // No token returned
      return {
        'success': true,
        'message': responseData['message'] ?? 'Verification successful',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      _logger.e('OTP Verification Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password,
      {String? fcmToken}) async {
    try {
      final url = Uri.parse('$baseUrl/user/login');
      final body = {
        'email': email,
        'password': password,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
      };

      _logger.i('LOGIN REQUEST to: $url');
      _logger.d('Request Body: ${jsonEncode(body)}');
      _logger.d('FCM Token included: ${fcmToken != null}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      _logger.i('Login Response Status: ${response.statusCode}');
      _logger.d('Login Response Body: ${response.body}');

      final responseData = _processResponse(response);

      _logger.i('Token received: ${responseData['token'] != null}');
      _logger.i('User data received: ${responseData['user'] != null}');

      // Login returns JWT token after checking isVerified=true and validating credentials
      return {
        'token': responseData['token'],
        'user': responseData['user'] ?? responseData['data'],
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      _logger.e('Login Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> loginOrganization(String email, String password,
      {String? fcmToken}) async {
    try {
      final url = Uri.parse('$baseUrl/organization/login');
      final body = {
        'email': email,
        'password': password,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcmToken': fcmToken,
      };

      _logger.i('ORGANIZATION LOGIN REQUEST to: $url');
      _logger.d('Request Body: ${jsonEncode(body)}');
      _logger.d('FCM Token included: ${fcmToken != null}');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      _logger.i('Org Login Response Status: ${response.statusCode}');
      _logger.d('Org Login Response Body: ${response.body}');

      final responseData = _processResponse(response);

      _logger.i('Token received: ${responseData['token'] != null}');
      _logger.i('Org data received: ${responseData['data'] != null}');

      // Organization login returns JWT token and organization data
      return {
        'token': responseData['token'],
        'user':
            responseData['data'], // Backend returns org data in 'data' field
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      _logger.e('Org Login Error: $e');
      rethrow;
    }
  }

  String? _getUserIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      var payload = parts[1];
      // Add padding if needed
      switch (payload.length % 4) {
        case 0:
          break;
        case 2:
          payload += '==';
          break;
        case 3:
          payload += '=';
          break;
        default:
          return null;
      }

      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> data = jsonDecode(decoded);
      return data['id'] ?? data['userId'] ?? data['_id'];
    } catch (e) {
      print('ApiService: Error decoding token: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      // Ensure token is loaded
      _token ??= StorageService.getToken();

      if (_token == null) throw Exception('No token available');

      final userId = _getUserIdFromToken(_token!);
      if (userId == null)
        throw Exception('Invalid token: Could not extract user ID');

      final url = Uri.parse('$baseUrl/user/$userId');
      print('ApiService: Get Current User Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Current User Response Status: ${response.statusCode}');
      print('ApiService: Get Current User Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('╔════════════════════════════════════════╗');
      print('║     USER DATA FROM BACKEND             ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Full response data: $responseData');
      print('ApiService: User field: ${responseData['user']}');
      print('ApiService: Data field: ${responseData['data']}');

      // Backend returns nested structure: {data: {user: {...}, totalDonations, lastDonation}}
      // Backend returns nested structure: {data: {user: {...}, totalDonations, lastDonation}}
      var userData = responseData['user']; // Try direct 'user' field first

      // Try to find stats at top level first
      int totalDonations = responseData['totalDonations'] ?? 0;
      String? lastDonation = responseData['lastDonation']?.toString();

      if (userData == null && responseData['data'] != null) {
        // If not found, try nested data.user
        if (responseData['data'] is Map) {
          userData = responseData['data']['user'];

          // If stats weren't at top level, try data level
          if (totalDonations == 0) {
            totalDonations = responseData['data']['totalDonations'] ?? 0;
          }
          if (lastDonation == null) {
            lastDonation = responseData['data']['lastDonation']?.toString();
          }
        } else {
          userData = responseData['data'];
        }
      }

      userData ??= responseData['data']; // Fallback to just 'data'
      userData ??= responseData; // Last resort: entire response

      // Add donation stats to userData so User.fromJson can parse them
      if (userData is Map<String, dynamic>) {
        // Check what's inside userData first
        final userDonations =
            userData['totalDonations'] ?? userData['donationCount'];
        final userLastDonation = userData['lastDonation'];

        print(
            'ApiService: Stats inside user object - Donations: $userDonations, Last: $userLastDonation');
        print(
            'ApiService: Stats from top/data level - Donations: $totalDonations, Last: $lastDonation');

        // LOGIC CHANGE: Prefer the value inside user object if it exists
        // Only use the top-level/data-level values if missing from user object

        if (userDonations == null && totalDonations > 0) {
          print(
              'ApiService: Using top-level donations count ($totalDonations)');
          userData['totalDonations'] = totalDonations;
        } else if (userDonations != null) {
          print(
              'ApiService: Keeping user object donations count ($userDonations)');
          // Ensure it's set in the key expected by User.fromJson if it was under a different key
          userData['totalDonations'] = userDonations;
        }

        if (userLastDonation == null && lastDonation != null) {
          print('ApiService: Using top-level last donation ($lastDonation)');
          userData['lastDonation'] = lastDonation;
        }
      }

      print('ApiService: Final user data to parse: $userData');
      print('╚════════════════════════════════════════╝');

      return {
        'user': userData,
        // Return these just in case, but they are now merged into user
        'totalDonations': userData['totalDonations'] ?? totalDonations,
        'lastDonation': userData['lastDonation'] ?? lastDonation,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Error in getCurrentUser: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getOrganizationProfile() async {
    try {
      final url = Uri.parse('$baseUrl/organization/profile');
      print('ApiService: Get Organization Profile Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Organization Profile Response Status: ${response.statusCode}');
      print(
          'ApiService: Get Organization Profile Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('╔════════════════════════════════════════╗');
      print('║   ORGANIZATION PROFILE FROM BACKEND    ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Full response data: $responseData');

      var orgData = responseData['data'] ?? responseData;

      // Handle nested organization object from backend structure:
      // { data: { organization: { ... }, totalUsers: ... } }
      if (orgData is Map && orgData.containsKey('organization')) {
        orgData = orgData['organization'];
      }

      print('ApiService: Extracted org data: $orgData');
      print('╚════════════════════════════════════════╝');

      return {
        'organization': orgData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Error in getOrganizationProfile: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateOrganizationProfile(
      Map<String, dynamic> profileData) async {
    try {
      final url = Uri.parse('$baseUrl/organization/profile');
      print('╔════════════════════════════════════════╗');
      print('║   UPDATE ORGANIZATION PROFILE          ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Update Organization Profile Request to: $url');
      print('ApiService: Update data: ${jsonEncode(profileData)}');

      final response = await http
          .put(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode(profileData),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Update Organization Profile Response Status: ${response.statusCode}');
      print(
          'ApiService: Update Organization Profile Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Organization profile updated successfully');
      print('╚════════════════════════════════════════╝');

      var orgData = responseData['data'] ?? responseData;

      // Handle nested organization object if present
      if (orgData is Map && orgData.containsKey('organization')) {
        orgData = orgData['organization'];
      }

      print('ApiService: Extracted org data: $orgData');
      return {
        'organization': orgData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Error in updateOrganizationProfile: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addUser(Map<String, dynamic> userData) async {
    try {
      final url = Uri.parse('$baseUrl/organization/add-user');
      print('╔════════════════════════════════════════╗');
      print('║   ADD USER (ORG)                       ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Add User Request to: $url');
      print('ApiService: User Data: ${jsonEncode(userData)}');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 20));

      print('ApiService: Add User Response Status: ${response.statusCode}');
      print('ApiService: Add User Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message': responseData['message'] ?? 'User added successfully',
        'user': responseData['data'] ?? responseData['user'],
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Add User Error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getOrganizationDonors() async {
    try {
      final url = Uri.parse('$baseUrl/organization');
      print('ApiService: Get Organization Donors Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Organization Donors Response Status: ${response.statusCode}');
      print(
          'ApiService: Get Organization Donors Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Response data type: ${responseData.runtimeType}');
      print('ApiService: Response data: $responseData');

      // Handle different response formats
      if (responseData is List) {
        print(
            'ApiService: Response is a List with ${responseData.length} items');
        return responseData.cast<Map<String, dynamic>>();
      } else if (responseData is Map) {
        print('ApiService: Response is a Map, keys: ${responseData.keys}');
        final List data = responseData['data'] ?? responseData['users'] ?? [];
        print('ApiService: Extracted list with ${data.length} items');
        return data.cast<Map<String, dynamic>>();
      }
      print('ApiService: Response format not recognized, returning empty list');
      return [];
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Get Organization Donors Error: $e');
      rethrow;
    }
  }

  Future<void> deleteOrganizationDonor(String userId) async {
    try {
      final url = Uri.parse('$baseUrl/organization/delete-user/$userId');
      print('ApiService: Delete Donor Request to: $url');

      final response = await http
          .delete(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Delete Donor Response Status: ${response.statusCode}');

      _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Delete Donor Error: $e');
      rethrow;
    }
  }

  Future<void> updateOrganizationDonor(
      String userId, Map<String, dynamic> userData) async {
    try {
      final url = Uri.parse('$baseUrl/organization/update-user/$userId');
      print('ApiService: Update Donor Request to: $url');
      print('ApiService: Update Data: $userData');

      final response = await http
          .put(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Update Donor Response Status: ${response.statusCode}');

      _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Update Donor Error: $e');
      rethrow;
    }
  }

  Future<String> getOrganizationJoinLink(String orgId) async {
    try {
      final url = Uri.parse('$baseUrl/organization/join-org');
      print('ApiService: Get Join Link Request to: $url');
      print('ApiService: Organization ID: $orgId');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({'orgId': orgId}),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Join Link Response Status: ${response.statusCode}');

      final responseData = _processResponse(response);

      // Return the join link from the response
      String joinLink = responseData['link'] ?? responseData['joinLink'] ?? '';

      // Fix for backend returning "undefined/..."
      if (joinLink.startsWith('undefined')) {
        joinLink = joinLink.replaceFirst(
            'undefined', 'https://bloodmeapi.onrender.com');
      } else if (!joinLink.startsWith('http')) {
        // If it's just a path, prepend the base URL
        joinLink = 'https://bloodmeapi.onrender.com$joinLink';
      }

      print('ApiService: Join Link: $joinLink');

      return joinLink;
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Get Join Link Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> joinOrganization(String orgId) async {
    try {
      final url = Uri.parse('$baseUrl/organization/join-org');
      print('ApiService: Join Organization Request to: $url');
      print('ApiService: Organization ID: $orgId');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({'orgId': orgId}),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Join Organization Response Status: ${response.statusCode}');
      print('ApiService: Join Organization Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message':
            responseData['message'] ?? 'Successfully joined organization',
        'data': responseData['data'] ?? responseData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Join Organization Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> leaveOrganization() async {
    try {
      final url = Uri.parse('$baseUrl/user/leave-org');
      print('ApiService: Leave Organization Request to: $url');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Leave Organization Response Status: ${response.statusCode}');
      print('ApiService: Leave Organization Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message': responseData['message'] ??
            responseData['msg'] ??
            'Successfully left organization',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Leave Organization Error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    print('ApiService: Logging out - clearing token');
    clearToken();
    await StorageService.clearAuthData();
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final url = Uri.parse('$baseUrl/user/forgot-password');

      print('╔════════════════════════════════════════╗');
      print('║     FORGOT PASSWORD REQUEST            ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Forgot Password Request to: $url');
      print('ApiService: Email: $email');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Forgot Password Response Status: ${response.statusCode}');
      print('ApiService: Forgot Password Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message': responseData['msg'] ??
            responseData['message'] ??
            'Reset link sent to your email',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Forgot Password Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword(
      String token, String newPassword) async {
    try {
      final url = Uri.parse('$baseUrl/user/reset-password/$token');

      print('╔════════════════════════════════════════╗');
      print('║     RESET PASSWORD REQUEST             ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Reset Password Request to: $url');
      print('ApiService: Token: ${token.substring(0, 20)}...');

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'password': newPassword}),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Reset Password Response Status: ${response.statusCode}');
      print('ApiService: Reset Password Response Body: ${response.body}');

      final responseData = _processResponse(response);

      return {
        'success': true,
        'message': responseData['msg'] ??
            responseData['message'] ??
            'Password reset successful',
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Reset Password Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDonationHistory(
      {String? status = 'completed'}) async {
    try {
      final queryParams = status != null ? '?status=$status' : '';
      final url = Uri.parse('$baseUrl/request/history$queryParams');
      print('ApiService: Get Donation History Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Donation History Response Status: ${response.statusCode}');
      print('ApiService: Get Donation History Response Body: ${response.body}');

      if (response.statusCode != 200) {
        print('ApiService: Server Error Details: ${response.body}');
        throw Exception(
            'Server Error: ${response.statusCode} - ${response.body}');
      }

      final responseData = _processResponse(response);

      return {
        'success': true,
        'count': responseData['count'] ?? 0,
        'data': responseData['data'] ?? [],
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Get Donation History Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> userData) async {
    try {
      print('╔════════════════════════════════════════╗');
      print('║   UPDATE PROFILE DEBUG - START         ║');
      print('╚════════════════════════════════════════╝');

      print(
          'ApiService: Current _token value: ${_token != null ? "EXISTS (${_token!.substring(0, 20)}...)" : "NULL"}');

      // Ensure token is loaded
      if (_token == null) {
        print('ApiService: Token is null, loading from storage...');
        _token = StorageService.getToken();
        print(
            'ApiService: After loading - Token: ${_token != null ? "FOUND" : "STILL NULL"}');
      }

      if (_token == null) {
        print('ApiService: FATAL ERROR - No token available!');
        throw Exception('No token available. Please login again.');
      }

      final url = Uri.parse('$baseUrl/user');
      print('ApiService: URL: $url');
      print('ApiService: Request body: $userData');

      final headers = await _getUserHeaders();
      print('ApiService: Request headers: $headers');

      print('═══════ SENDING HTTP REQUEST ═══════');

      final response = await http
          .put(
            url,
            headers: headers,
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 15));

      print('═══════ RESPONSE RECEIVED ═══════');
      print('ApiService: Status Code: ${response.statusCode}');
      print('ApiService: Response Headers: ${response.headers}');
      print('ApiService: Response Body: ${response.body}');
      print('╔════════════════════════════════════════╗');
      print('║   UPDATE PROFILE DEBUG - END           ║');
      print('╚════════════════════════════════════════╝');

      // Process response
      final responseData = _processResponse(response);

      return {
        'success': true,
        'user': responseData['user'] ?? responseData['data'] ?? responseData,
        'message': responseData['message'] ?? 'Profile updated successfully',
      };
    } on TimeoutException catch (_) {
      print('ApiService: REQUEST TIMEOUT');
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: EXCEPTION CAUGHT: $e');
      rethrow;
    }
  }

  // ==================== BANNERS ====================

  Future<List<Map<String, dynamic>>> getAllBanners() async {
    try {
      // Fetch only 3 banners for the carousel
      // Backend endpoint: GET /banner?limit=3
      final url = Uri.parse('$baseUrl/banner?limit=3');
      print('ApiService: Get All Banners Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get All Banners Response Status: ${response.statusCode}');
      print('ApiService: Response Body: ${response.body}');

      if (response.statusCode != 200) {
        print(
            'ApiService: Banner fetch failed with status: ${response.statusCode}');
        return []; // Return empty list on error
      }

      final responseData = _processResponse(response);
      print(
          'ApiService: Banner response data type: ${responseData.runtimeType}');

      // Backend returns: { msg: "...", data: [...], page: 1, totalPages: 1, totalItems: 3 }
      if (responseData is Map && responseData['data'] is List) {
        final List bannerList = responseData['data'];
        print('ApiService: Found ${bannerList.length} banners in data field');
        return bannerList.cast<Map<String, dynamic>>();
      } else if (responseData is List) {
        print(
            'ApiService: Response is direct list with ${responseData.length} items');
        return responseData.cast<Map<String, dynamic>>();
      }

      print('ApiService: No banners found in response');
      return [];
    } on TimeoutException catch (_) {
      print('ApiService: Banner fetch timed out');
      return []; // Return empty list on error
    } catch (e) {
      print('ApiService: Get All Banners Error: $e');
      return []; // Return empty list on error
    }
  }

  Future<Map<String, dynamic>> getBannerById(String id) async {
    try {
      final url = Uri.parse('$baseUrl/banner/$id');
      print('ApiService: Get Banner By ID Request to: $url');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Banner By ID Response Status: ${response.statusCode}');

      final responseData = _processResponse(response);

      return responseData['data'] ?? responseData['banner'] ?? responseData;
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Get Banner By ID Error: $e');
      rethrow;
    }
  }

  Future<void> changePassword(
      {required String currentPassword, required String newPassword}) async {
    try {
      final url = Uri.parse('$baseUrl/user/change-password');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({
              'currentPassword': currentPassword,
              'newPassword': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 15));

      _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Change Password Error: $e');
      rethrow;
    }
  }

  // ==================== DONOR PROFILE ====================

  /// Fetch donor profile details by donorId
  /// Used when navigating from notification to donor profile screen
  /// Note: Donors are users who respond to blood requests
  Future<Map<String, dynamic>> getDonorProfile(String donorId) async {
    try {
      // Donors are users, so we use the /user endpoint
      final url = Uri.parse('$baseUrl/user/$donorId');

      print('╔════════════════════════════════════════╗');
      print('║   GET DONOR PROFILE REQUEST            ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Get Donor (User) Profile Request to: $url');
      print('ApiService: Donor/User ID: $donorId');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Donor Profile Response Status: ${response.statusCode}');
      print('ApiService: Get Donor Profile Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Donor data type: ${responseData.runtimeType}');

      // Handle different response formats
      Map<String, dynamic> donorData;

      if (responseData is Map<String, dynamic>) {
        // Extract user/donor data from various possible structures
        donorData =
            responseData['user'] ?? responseData['data'] ?? responseData;
      } else {
        throw Exception('Unexpected response format');
      }

      print('ApiService: Donor profile fetched successfully');
      print('ApiService: Donor name: ${donorData['name']}');
      print('╚════════════════════════════════════════╝');

      return donorData;
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Get Donor Profile Error: $e');
      rethrow;
    }
  }

  /// Accept a blood request
  /// Called when organization accepts a donor's response
  Future<Map<String, dynamic>> acceptBloodRequest({
    required String requestId,
    required String donorId,
    String? remarks,
  }) async {
    try {
      // Backend uses: POST /confirm/:id
      final url = Uri.parse('$baseUrl/request/confirm/$requestId');

      print('╔════════════════════════════════════════╗');
      print('║   ACCEPT BLOOD REQUEST (CONFIRM)       ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Accept Request URL: $url');
      print('ApiService: Request ID (URL param): $requestId');
      print('ApiService: Donor ID (body): $donorId');
      print('ApiService: Remarks: $remarks');

      // VALIDATION: Check for empty donorId
      if (donorId.isEmpty) {
        print("ERROR: Donor ID is EMPTY");
        throw Exception("Donor ID cannot be empty");
      }

      // Get FCM token for headers
      String? fcmToken;
      try {
        fcmToken = await StorageService.getFcmToken();
      } catch (e) {
        print('ApiService: Could not get FCM token: $e');
      }

      // Get headers with auth token
      final headers = await _getUserHeaders();

      // Add FCM token to headers
      if (fcmToken != null) {
        headers['fcm_token'] = fcmToken;
        print('ApiService: Added FCM token to headers');
      }

      // Body only contains donorId (and optional remarks if your backend supports it)
      final body = {
        'donorId': donorId,
        if (remarks != null) 'remarks': remarks,
      };

      print('ApiService: Request body: ${jsonEncode(body)}');
      print('ApiService: Headers (auth token + fcm_token): Present');

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Accept Request Response Status: ${response.statusCode}');
      print('ApiService: Accept Request Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Blood request accepted successfully');
      print('╚════════════════════════════════════════╝');

      return {
        'success': true,
        'message': responseData['message'] ?? 'Request accepted successfully',
        'data': responseData['data'] ?? responseData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Accept Blood Request Error: $e');
      rethrow;
    }
  }

  Future<bool> checkFcmToken(String fcmToken) async {
    try {
      final url = Uri.parse('$baseUrl/check-token');
      print('ApiService: Checking FCM token at: $url');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({'fcmToken': fcmToken}),
          )
          .timeout(const Duration(seconds: 10));

      print('ApiService: Check Token Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['exists'] == true;
      }
      return false;
    } catch (e) {
      print('ApiService: Check Token Error: $e');
      return false;
    }
  }

  Future<void> registerFcmToken(String fcmToken) async {
    try {
      // Try the user update endpoint since /register-token is 404ing
      final url = Uri.parse('$baseUrl/user/fcm-token');
      print('ApiService: Registering FCM token to: $url');

      final response = await http
          .put(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({'fcmToken': fcmToken}),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Register Token Status: ${response.statusCode}');

      if (response.statusCode == 404) {
        print(
            'ApiService: Warning - FCM token registration endpoint not found. Skipping.');
        return;
      }

      _processResponse(response);
    } on TimeoutException catch (_) {
      // Don't throw for background tasks
      print('ApiService: Connection timed out registering token');
    } catch (e) {
      print('ApiService: Register Token Error: $e');
      // Don't rethrow to avoid crashing init flows
    }
  }

  Future<Map<String, dynamic>> sendFcmToken(String fcmToken) async {
    try {
      final url = Uri.parse('$baseUrl/user/verify');
      print('ApiService: Sending FCM token to: $url');
      print('ApiService: FCM Token: ${fcmToken.substring(0, 20)}...');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({
              'fcmToken': fcmToken,
            }),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Send FCM Token Response Status: ${response.statusCode}');
      print('ApiService: Response Body: ${response.body}');

      return _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Send FCM Token Error: $e');
      rethrow;
    }
  }

  // ==================== LOCATION ====================

  Future<void> sendLocation(double lat, double lng) async {
    try {
      final url = Uri.parse('$baseUrl/user');
      print('ApiService: Sending location to: $url');
      print('ApiService: Location - Lat: $lat, Lng: $lng');

      final response = await http
          .put(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode({
              'latitude': lat,
              'longitude': lng,
            }),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Location Response Status: ${response.statusCode}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to save user location');
      }

      _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Send Location Error: $e');
      rethrow;
    }
  }

  // ==================== BLOOD REQUESTS ====================

  Future<Map<String, dynamic>> createBloodRequest(
      Map<String, dynamic> requestData) async {
    try {
      print('╔════════════════════════════════════════╗');
      print('║   CREATE BLOOD REQUEST - START         ║');
      print('╚════════════════════════════════════════╝');
      final url = Uri.parse('$baseUrl/request');
      print('ApiService: Creating Blood Request to: $url');
      final headers = await _getHeaders();

      // Add FCM token to headers
      try {
        final fcmToken = await StorageService.getFcmToken();
        if (fcmToken != null) {
          headers['fcm-token'] = fcmToken;
          print('ApiService: Added FCM token to headers');
        }
      } catch (e) {
        print('ApiService: Failed to add FCM token to headers: $e');
      }

      print('ApiService: Headers: $headers');

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode(requestData),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Response Status: ${response.statusCode}');
      print('ApiService: Response Body: ${response.body}');
      print('╔════════════════════════════════════════╗');
      print('║   CREATE BLOOD REQUEST - END           ║');
      print('╚════════════════════════════════════════╝');

      return _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Create Blood Request Error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAllBloodRequests({
    String? bloodGroup,
    String? urgency,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (bloodGroup != null) queryParams['bloodGroup'] = bloodGroup;
      if (urgency != null) queryParams['priority'] = urgency;
      if (latitude != null) queryParams['lat'] = latitude.toString();
      if (longitude != null) queryParams['lng'] = longitude.toString();

      final url =
          Uri.parse('$baseUrl/request').replace(queryParameters: queryParams);
      print('ApiService: Fetching all blood requests from: $url');

      final response = await http
          .get(
            url,
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get All Requests Response Status: ${response.statusCode}');

      final responseData = _processResponse(response);
      final List data = responseData['data'] ?? responseData['requests'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      print('ApiService: Get All Blood Requests Error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMyBloodRequests() async {
    try {
      final url = Uri.parse('$baseUrl/request/history');
      print('ApiService: Fetching my blood requests from: $url');

      final response = await http
          .get(
            url,
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get My Requests Response Status: ${response.statusCode}');

      final responseData = _processResponse(response);
      final List data = responseData['data'] ?? responseData['requests'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      print('ApiService: Get My Requests Error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> rejectBloodRequest(String requestId) async {
    try {
      final url = Uri.parse('$baseUrl/request/reject');
      print('ApiService: Rejecting request: $requestId');

      final response = await http
          .post(
            url,
            headers: await _getHeaders(),
            body: jsonEncode({'requestId': requestId}),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Reject Request Response Status: ${response.statusCode}');

      return _processResponse(response);
    } catch (e) {
      print('ApiService: Reject Request Error: $e');
      rethrow;
    }
  }

  /// Mark request as donated (by Donor)
  Future<Map<String, dynamic>> markDonated(String requestId) async {
    try {
      final url = Uri.parse('$baseUrl/request/approve/$requestId');
      print('ApiService: Marking request as donated (Approve): $requestId');

      // Get FCM token
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        print('ApiService: Could not get FCM token: $e');
      }

      final headers = await _getUserHeaders();

      // IMPORTANT: backend expects fcm-token
      if (fcmToken != null) {
        headers['fcm-token'] = fcmToken;
      }

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode({'requestId': requestId}),
          )
          .timeout(const Duration(seconds: 15));

      print('ApiService: Mark Donated Response Status: ${response.statusCode}');

      return _processResponse(response);
    } catch (e) {
      print('ApiService: Mark Donated Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> confirmDonation({
    required String requestId,
    required String donorId,
  }) async {
    try {
      // Backend uses: POST /confirm/:id
      final url = Uri.parse('$baseUrl/request/confirm/$requestId');

      print('╔════════════════════════════════════════╗');
      print('║   CONFIRM DONATION REQUEST             ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Confirm Donation URL: $url');
      print('ApiService: Request ID (URL param): $requestId');
      print('ApiService: Donor ID (body): $donorId');

      // VALIDATION: Check for empty donorId
      if (donorId.isEmpty) {
        print(
            'ApiService: ERROR - Donor ID is empty! Cannot confirm donation.');
        throw Exception('Donor ID is required to confirm donation.');
      }

      // Get FCM token for headers
      String? fcmToken;
      try {
        fcmToken = await StorageService.getFcmToken();
      } catch (e) {
        print('ApiService: Could not get FCM token: $e');
      }

      // Get headers with auth token
      final headers = await _getUserHeaders();

      // Add FCM token to headers
      if (fcmToken != null) {
        headers['fcm_token'] = fcmToken;
        print('ApiService: Added FCM token to headers');
      }

      // Body only contains donorId - requestId is in URL params
      final body = {
        'donorId': donorId,
      };

      print('ApiService: Request body: ${jsonEncode(body)}');

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Confirm Donation Response Status: ${response.statusCode}');
      print('ApiService: Confirm Donation Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Donation confirmed successfully');
      print('╚════════════════════════════════════════╝');

      return {
        'success': true,
        'message': responseData['message'] ?? 'Donation confirmed successfully',
        'data': responseData['data'] ?? responseData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Confirm Donation Error: $e');
      rethrow;
    }
  }

  /// Reject donation claim (by Receiver)
  /// Backend: POST /request/reject
  /// - requestId: passed in body
  /// - donorId: passed in body
  /// - token: passed in headers (custom 'token' header)
  /// - fcm_token: passed in headers
  Future<Map<String, dynamic>> rejectDonation({
    required String requestId,
    required String donorId,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/request/reject');

      print('╔════════════════════════════════════════╗');
      print('║   REJECT DONATION CLAIM                ║');
      print('╚════════════════════════════════════════╝');
      print('ApiService: Reject Donation URL: $url');
      print('ApiService: Request ID (body): $requestId');
      print('ApiService: Donor ID (body): $donorId');

      // Get FCM token for headers
      String? fcmToken;
      try {
        fcmToken = await StorageService.getFcmToken();
      } catch (e) {
        print('ApiService: Could not get FCM token: $e');
      }

      // Get headers with auth token
      final headers = await _getUserHeaders();

      // Add FCM token to headers
      if (fcmToken != null) {
        headers['fcm_token'] = fcmToken;
        print('ApiService: Added FCM token to headers');
      }

      // Body contains both requestId and donorId
      final body = {
        'requestId': requestId,
        'donorId': donorId,
      };

      print('ApiService: Request body: ${jsonEncode(body)}');

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Reject Donation Response Status: ${response.statusCode}');
      print('ApiService: Reject Donation Response Body: ${response.body}');

      final responseData = _processResponse(response);

      print('ApiService: Donation claim rejected');
      print('╚════════════════════════════════════════╝');

      return {
        'success': true,
        'message': responseData['message'] ?? 'Donation claim rejected',
        'data': responseData['data'] ?? responseData,
      };
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Reject Donation Error: $e');
      rethrow;
    }
  }

  Future<void> deleteBloodRequest(String requestId) async {
    try {
      final url = Uri.parse('$baseUrl/request/$requestId');
      print('ApiService: Deleting request: $requestId');

      final response = await http
          .delete(
            url,
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Delete Request Response Status: ${response.statusCode}');

      _processResponse(response);
    } catch (e) {
      print('ApiService: Delete Request Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> approveRequest(String requestId,
      {double? latitude, double? longitude}) async {
    try {
      // Backend uses: POST /request/approve/:id (with protect and updateFcmToken middleware)
      final url = Uri.parse('$baseUrl/request/approve/$requestId');
      print('ApiService: Approving request: $requestId');
      print('ApiService: URL: $url');

      final headers = await _getUserHeaders();

      // Build request body - include location if provided
      final Map<String, dynamic> body = {};
      if (latitude != null) body['latitude'] = latitude;
      if (longitude != null) body['longitude'] = longitude;
      print('ApiService: Approve Request Body: ${jsonEncode(body)}');

      // Add FCM token to headers
      try {
        final fcmToken = await StorageService.getFcmToken();
        if (fcmToken != null) {
          headers['fcm_token'] = fcmToken;
          print('ApiService: Added FCM token to headers for approval');
        }
      } catch (e) {
        print('ApiService: Failed to add FCM token to headers: $e');
      }

      final response = await http
          .post(
            url,
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Approve Request Response Status: ${response.statusCode}');
      print('ApiService: Approve Request Response Body: ${response.body}');

      return _processResponse(response);
    } on TimeoutException catch (_) {
      throw Exception(
          'Connection timed out. Please check your internet connection.');
    } catch (e) {
      print('ApiService: Approve Request Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getRequestDetails(String requestId) async {
    try {
      final url = Uri.parse('$baseUrl/request/$requestId');
      print('ApiService: Getting request details for: $requestId');

      final response = await http
          .get(
            url,
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Request Details Response Status: ${response.statusCode}');

      final responseData = _processResponse(response);
      return responseData['data'] ?? responseData['request'] ?? responseData;
    } catch (e) {
      print('ApiService: Get Request Details Error: $e');
      rethrow;
    }
  }

  /// Fetch list of donors who have responded to a request
  Future<List<Map<String, dynamic>>> getRequestDonors(String requestId) async {
    try {
      // Backend route: /request/:id/donors (based on getDonorsList)
      final url = Uri.parse('$baseUrl/request/$requestId/donors');
      print('ApiService: Getting request donors for: $requestId');
      print('ApiService: Donors URL: $url');

      final response = await http
          .get(
            url,
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      print(
          'ApiService: Get Request Donors Response Status: ${response.statusCode}');
      print('ApiService: Get Request Donors Response Body: ${response.body}');

      final responseData = _processResponse(response);
      final List data = responseData['data'] ?? responseData['donors'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      print('ApiService: Get Request Donors Error: $e');
      return [];
    }
  }

  // ==================== OLD ENDPOINTS (Keep for compatibility) ====================

  Future<List<Map<String, dynamic>>> getBloodRequests(
      {String? bloodType,
      String? urgency,
      double? latitude,
      double? longitude,
      double? radius}) async {
    try {
      final queryParams = <String, String>{};
      if (bloodType != null) queryParams['bloodType'] = bloodType;
      if (urgency != null) queryParams['urgency'] = urgency;
      if (latitude != null) queryParams['latitude'] = latitude.toString();
      if (longitude != null) queryParams['longitude'] = longitude.toString();
      if (radius != null) queryParams['radius'] = radius.toString();

      final url = Uri.parse('$baseUrl/blood-requests')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      final responseData = _processResponse(response);
      final List data = responseData['data'] ?? responseData['requests'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      print('ApiService: Get Blood Requests Error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMyRequests() async {
    try {
      final url = Uri.parse('$baseUrl/blood-requests/my-requests');

      final response = await http
          .get(
            url,
            headers: await _getUserHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      final responseData = _processResponse(response);
      final List data = responseData['data'] ?? responseData['requests'] ?? [];
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      print('ApiService: Get My Requests Error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> postBloodRequest(
      Map<String, dynamic> request) async {
    try {
      final url = Uri.parse('$baseUrl/blood-requests');

      final response = await http
          .post(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode(request),
          )
          .timeout(const Duration(seconds: 15));

      return _processResponse(response);
    } catch (e) {
      print('ApiService: Post Blood Request Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateBloodRequest(
      String id, Map<String, dynamic> request) async {
    try {
      final url = Uri.parse('$baseUrl/blood-requests/$id');

      final response = await http
          .put(
            url,
            headers: await _getUserHeaders(),
            body: jsonEncode(request),
          )
          .timeout(const Duration(seconds: 15));

      return _processResponse(response);
    } catch (e) {
      print('ApiService: Update Blood Request Error: $e');
      rethrow;
    }
  }
}
