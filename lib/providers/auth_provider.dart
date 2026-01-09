import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService apiService = ApiService();
  
  User? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // ==================== REGISTER ====================
  
  Future<bool> register(Map<String, dynamic> userData) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Registering user...');
      final response = await apiService.register(userData);

      // Registration successful - OTP sent to email (no token)
      print('AuthProvider: Registration successful - OTP sent to ${userData['email']}');
      
      _setLoading(false);
      return true;
    } catch (e) {
      print('AuthProvider: Registration error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerOrganization(Map<String, dynamic> orgData) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Registering organization...');
      final response = await apiService.registerOrganization(orgData);

      print('AuthProvider: Organization registration successful');
      
      _setLoading(false);
      return true;
    } catch (e) {
      print('AuthProvider: Organization registration error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // ==================== VERIFY OTP (After Registration) ====================
  
  Future<bool> verifyOtp(String email, String otp) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Verifying OTP for $email...');
      
      // Get FCM token
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        print('AuthProvider: FCM Token obtained: ${fcmToken?.substring(0, 20)}...');
      } catch (e) {
        print('AuthProvider: Failed to get FCM token: $e');
      }
      
      // Verify OTP - Backend sets: otp = null, isVerified = true, fcmToken saved
      final response = await apiService.verifyOtp(email, otp, fcmToken);

      print('AuthProvider: OTP verified successfully');
      print('AuthProvider: User account is now verified (isVerified = true)');
      print('AuthProvider: User can now login');
      
      _setLoading(false);
      return true;
    } catch (e) {
      print('AuthProvider: OTP verification error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // ==================== LOGIN ====================
  
  Future<bool> login(String email, String password, {String? userType}) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Logging in...');
      print('AuthProvider: Backend will check isVerified = true');
      print('AuthProvider: Backend will validate email and password');
      
      // Get FCM token before login
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        print('AuthProvider: FCM Token obtained for login: ${fcmToken?.substring(0, 20)}...');
        // Save token locally immediately
        if (fcmToken != null) {
          await StorageService.saveFcmToken(fcmToken);
        }
      } catch (e) {
        print('AuthProvider: Failed to get FCM token for login: $e');
        // Continue with login even if FCM token fails
      }
      
      final response = await apiService.login(email, password, fcmToken: fcmToken);

      // Backend checks isVerified = true, validates credentials, returns JWT token
      if (response['token'] != null) {
        // Save authentication data
        await StorageService.saveToken(response['token']);
        apiService.setToken(response['token']);
        
        // Parse user data if available
        if (response['user'] != null) {
          print('AuthProvider: Raw login response user: ${response['user']}');
          print('AuthProvider: Raw organizationId in login: ${response['user']['organizationId']}');
          
          _user = User.fromJson(response['user']);
          _isAuthenticated = true;
          print('AuthProvider: User data loaded - ${_user?.name}');
          print('AuthProvider: User hasOrganization: ${_user?.hasOrganization}');
        } else {
          // If user data not in login response, fetch it
          print('AuthProvider: User data not in login response, fetching...');
          await _fetchUserProfile();
        }

        print('AuthProvider: Login successful - JWT token received');
        _setLoading(false);
        return true;
      }

      _setError('Login failed: No token received');
      _setLoading(false);
      return false;
    } catch (e) {
      print('AuthProvider: Login error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loginOrganization(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Organization logging in...');
      
      // Get FCM token before login
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        print('AuthProvider: FCM Token obtained for org login: ${fcmToken?.substring(0, 20)}...');
        // Save token locally immediately
        if (fcmToken != null) {
          await StorageService.saveFcmToken(fcmToken);
        }
      } catch (e) {
        print('AuthProvider: Failed to get FCM token for org login: $e');
        // Continue with login even if FCM token fails
      }
      
      final response = await apiService.loginOrganization(email, password, fcmToken: fcmToken);

      // Organization login returns JWT token
      if (response['token'] != null) {
        // Save authentication data
        await StorageService.saveToken(response['token']);
        apiService.setToken(response['token']);
        
        // Debug: Print the entire response
        print('════════════════════════════════════════');
        print('Organization Login Response:');
        print('Token exists: ${response['token'] != null}');
        print('User field: ${response['user']}');
        print('Data field: ${response['data']}');
        print('════════════════════════════════════════');
        
        // Parse organization data - try both 'user' and 'data' fields
        final userData = response['user'] ?? response['data'];
        
        if (userData != null) {
          _user = User.fromJson(userData);
          _isAuthenticated = true;
          print('AuthProvider: Organization data loaded');
          print('  - ID: ${_user?.id}');
          print('  - Name: ${_user?.name}');
          print('  - Email: ${_user?.email}');
          print('  - Type: ${_user?.type}');
        } else {
          print('AuthProvider: WARNING - No user/data in response, will fetch organization profile');
          try {
            final response = await apiService.getOrganizationProfile();
            final orgData = response['organization'] ?? response['data'];
            
            if (orgData != null) {
              _user = User.fromJson(orgData);
              _isAuthenticated = true;
              print('AuthProvider: Organization profile fetched - ${_user?.name}');
            } else {
              throw Exception('Failed to fetch organization profile');
            }
          } catch (e) {
            print('AuthProvider: Error fetching organization profile: $e');
            _setError('Login successful but failed to load profile');
            _setLoading(false);
            return false;
          }
        }

        print('AuthProvider: Organization login successful - JWT token received');
        _setLoading(false);
        return true;
      }

      _setError('Login failed: No token received');
      _setLoading(false);
      return false;
    } catch (e) {
      print('AuthProvider: Organization login error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // ==================== FETCH USER PROFILE (Private Helper) ====================
  
  Future<void> _fetchUserProfile() async {
    try {
      print('AuthProvider: Fetching user profile...');
      final response = await apiService.getCurrentUser();
      
      if (response['user'] != null) {
        // Debug log for organizationId
        print('AuthProvider: Raw organizationId from backend: ${response['user']['organizationId']}');
        
        _user = User.fromJson(response['user']);
        _isAuthenticated = true;
        print('AuthProvider: User profile loaded - ${_user?.name}');
        notifyListeners(); // Notify listeners when profile is updated
      }
    } catch (e) {
      print('AuthProvider: Error fetching user profile: $e');
      // Don't throw error, user is still authenticated with token
    }
  }

  Future<void> refreshUser() async {
    await _fetchUserProfile();
  }

  // ==================== CHECK AUTH STATUS ====================
  
  Future<void> checkAuthStatus() async {
    try {
      final token = StorageService.getToken();
      
      if (token == null || token.isEmpty) {
        _isAuthenticated = false;
        _user = null;
        notifyListeners();
        return;
      }

      apiService.setToken(token);
      
      // Fetch current user data
      print('AuthProvider: Fetching current user...');
      try {
        final response = await apiService.getCurrentUser();
        if (response['user'] != null) {
          _user = User.fromJson(response['user']);
          _isAuthenticated = true;
          print('AuthProvider: User loaded - ${_user?.name}');
        }
      } catch (e) {
        print('AuthProvider: Failed to fetch user profile, trying organization profile...');
        try {
          final response = await apiService.getOrganizationProfile();
          // Organization profile might return {organization: ...} or {data: ...}
          final orgData = response['organization'] ?? response['data'] ?? response['user'];
          
          if (orgData != null) {
            _user = User.fromJson(orgData);
            _isAuthenticated = true;
            print('AuthProvider: Organization loaded - ${_user?.name}');
          }
        } catch (orgError) {
          print('AuthProvider: Failed to fetch organization profile: $orgError');
          _isAuthenticated = false;
          _user = null;
        }
      }
      
      notifyListeners();
    } catch (e) {
      print('AuthProvider: Check auth status error - $e');
      _isAuthenticated = false;
      _user = null;
      notifyListeners();
    }
  }

  // ==================== UPDATE PROFILE ====================
  
  Future<bool> updateProfile(Map<String, dynamic> userData) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Updating profile...');
      final response = await apiService.updateProfile(userData);

      if (response['user'] != null) {
        _user = User.fromJson(response['user']);
        print('AuthProvider: Profile updated successfully');
        _setLoading(false);
        return true;
      }

      _setError('Failed to update profile');
      _setLoading(false);
      return false;
    } catch (e) {
      print('AuthProvider: Update profile error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateOrganizationProfile(Map<String, dynamic> profileData) async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Updating organization profile...');
      final response = await apiService.updateOrganizationProfile(profileData);

      // Parse organization data from response
      final orgData = response['organization'] ?? response['data'];
      
      if (orgData != null) {
        // Update the local user state with the new organization data
        // For organizations, we create a User object from the org data
        _user = User.fromJson(orgData);
        print('AuthProvider: Organization profile updated successfully');
        _setLoading(false);
        return true;
      }

      _setError('Failed to update organization profile');
      _setLoading(false);
      return false;
    } catch (e) {
      print('AuthProvider: Update organization profile error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> leaveOrganization() async {
    try {
      _setLoading(true);
      _setError(null);

      print('AuthProvider: Leaving organization...');
      print('AuthProvider: Current organizationId: ${_user?.organizationId}');
      
      await apiService.leaveOrganization();

      print('AuthProvider: Left organization successfully (API call)');
      
      // Refresh user profile to reflect changes
      await _fetchUserProfile();
      
      print('AuthProvider: After fetch - organizationId: ${_user?.organizationId}');
      
      // Force update local state if fetch didn't clear it (optimistic UI update)
      if (_user != null && _user!.hasOrganization) {
        print('AuthProvider: forcing local organizationId to null');
        _user = User(
          id: _user!.id,
          name: _user!.name,
          email: _user!.email,
          phone: _user!.phone,
          bloodType: _user!.bloodType,
          address: _user!.address,
          latitude: _user!.latitude,
          longitude: _user!.longitude,
          lastDonationDate: _user!.lastDonationDate,
          isEligibleToDonate: _user!.isEligibleToDonate,
          type: 'person', // Ensure type is person
          createdAt: _user!.createdAt,
          updatedAt: DateTime.now(),
          dateOfBirth: _user!.dateOfBirth,
          height: _user!.height,
          weight: _user!.weight,
          organizationId: null, // Explicitly clear
        );
      }
      
      _setLoading(false);
      return true;
    } catch (e) {
      print('AuthProvider: Leave organization error - $e');
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // ==================== LOGOUT ====================
  
  Future<void> logout() async {
    try {
      print('AuthProvider: Logging out...');
      await apiService.logout();
      
      _user = null;
      _isAuthenticated = false;
      _error = null;
      
      notifyListeners();
      print('AuthProvider: Logout successful');
    } catch (e) {
      print('AuthProvider: Logout error - $e');
    }
  }

  // ==================== HELPER METHODS ====================
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
