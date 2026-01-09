// lib/providers/requests_provider.dart

import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/blood_request.dart';
import '../utils/constants.dart';

/// Blood Requests Provider
/// Manages blood request state and operations
class RequestsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State variables
  List<BloodRequest> _requests = [];
  List<BloodRequest> _myRequests = [];
  bool _isLoading = false;
  bool _isLoadingMyRequests = false;
  String? _error;

  // Getters
  List<BloodRequest> get requests => _requests;
  List<BloodRequest> get myRequests => _myRequests;
  bool get isLoading => _isLoading;
  bool get isLoadingMyRequests => _isLoadingMyRequests;
  String? get error => _error;

  // ============ FETCH ALL REQUESTS ============

  /// Fetch all blood requests
  Future<void> fetchRequests({
    String? bloodType,
    String? urgency,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getBloodRequests(
        bloodType: bloodType,
        urgency: urgency,
        latitude: latitude,
        longitude: longitude,
        radius: radius,
      );

      _requests = (response as List)
          .map((json) => BloodRequest.fromJson(json))
          .toList();

      AppConstants.log('Fetched ${_requests.length} requests', tag: 'Requests');
    } catch (e) {
      _error = e.toString();
      AppConstants.logError('Failed to fetch requests', error: e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ FETCH MY REQUESTS ============

  /// Fetch user's own blood requests
  Future<void> fetchMyRequests() async {
    try {
      _isLoadingMyRequests = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getMyRequests();

      _myRequests = (response as List)
          .map((json) => BloodRequest.fromJson(json))
          .toList();

      AppConstants.log('Fetched ${_myRequests.length} my requests', tag: 'Requests');
    } catch (e) {
      _error = e.toString();
      AppConstants.logError('Failed to fetch my requests', error: e);
    } finally {
      _isLoadingMyRequests = false;
      notifyListeners();
    }
  }

  // ============ POST NEW REQUEST ============

  /// Post new blood request
  Future<bool> postRequest(BloodRequest request) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.postBloodRequest(request.toJson());

      // Add new request to lists
      final newRequest = BloodRequest.fromJson(response['data'] ?? response);
      _requests.insert(0, newRequest);
      _myRequests.insert(0, newRequest);

      AppConstants.log('Request posted successfully', tag: 'Requests');
      return true;
    } catch (e) {
      _error = e.toString();
      AppConstants.logError('Failed to post request', error: e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ UPDATE REQUEST ============

  /// Update existing blood request
  Future<bool> updateRequest(String id, BloodRequest request) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.updateBloodRequest(id, request.toJson());

      // Update in lists
      final updatedRequest = BloodRequest.fromJson(response['data'] ?? response);
      
      final requestIndex = _requests.indexWhere((r) => r.id == id);
      if (requestIndex != -1) {
        _requests[requestIndex] = updatedRequest;
      }

      final myRequestIndex = _myRequests.indexWhere((r) => r.id == id);
      if (myRequestIndex != -1) {
        _myRequests[myRequestIndex] = updatedRequest;
      }

      AppConstants.log('Request updated successfully', tag: 'Requests');
      return true;
    } catch (e) {
      _error = e.toString();
      AppConstants.logError('Failed to update request', error: e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ DELETE REQUEST ============

  /// Delete blood request
  Future<bool> deleteRequest(String id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _apiService.deleteBloodRequest(id);

      // Remove from lists
      _requests.removeWhere((r) => r.id == id);
      _myRequests.removeWhere((r) => r.id == id);

      AppConstants.log('Request deleted successfully', tag: 'Requests');
      return true;
    } catch (e) {
      _error = e.toString();
      AppConstants.logError('Failed to delete request', error: e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============ FILTER REQUESTS ============

  /// Filter requests by blood type
  List<BloodRequest> filterByBloodType(String bloodType) {
    return _requests.where((r) => r.bloodType == bloodType).toList();
  }

  /// Filter requests by urgency
  List<BloodRequest> filterByUrgency(String urgency) {
    return _requests.where((r) => r.urgency == urgency).toList();
  }

  /// Filter requests by status
  List<BloodRequest> filterByStatus(String status) {
    return _requests.where((r) => r.status == status).toList();
  }

  /// Get active requests only
  List<BloodRequest> get activeRequests {
    return _requests.where((r) => r.status == 'active').toList();
  }

  /// Get urgent requests only
  List<BloodRequest> get urgentRequests {
    return _requests.where((r) => 
      r.urgency == 'critical' || r.urgency == 'urgent'
    ).toList();
  }

  // ============ SEARCH REQUESTS ============

  /// Search requests by keyword
  List<BloodRequest> searchRequests(String keyword) {
    final lowerKeyword = keyword.toLowerCase();
    return _requests.where((r) => 
      r.patientName.toLowerCase().contains(lowerKeyword) ||
      r.hospital.toLowerCase().contains(lowerKeyword) ||
      r.location.toLowerCase().contains(lowerKeyword)
    ).toList();
  }

  // ============ HELPER METHODS ============

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh({
    double? latitude,
    double? longitude,
  }) async {
    await Future.wait([
      fetchRequests(latitude: latitude, longitude: longitude),
      fetchMyRequests(),
    ]);
  }

  /// Get request by ID
  BloodRequest? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}