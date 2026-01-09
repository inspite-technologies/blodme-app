import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bloodme/providers/auth_provider.dart';
import 'package:bloodme/services/location_service.dart';
import 'package:bloodme/utils/app_styles.dart';
import 'package:bloodme/widgets/request_card.dart';
import 'package:bloodme/screens/request_details_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class BloodRequestListScreen extends StatefulWidget {
  const BloodRequestListScreen({super.key});

  @override
  State<BloodRequestListScreen> createState() => _BloodRequestListScreenState();
}

class _BloodRequestListScreenState extends State<BloodRequestListScreen> {
  List<Map<String, dynamic>> _allRequests = [];
  List<Map<String, dynamic>> _filteredRequests = [];
  bool _isLoading = true;
  String? _error;

  // Filter states
  String? _selectedBloodType;
  String? _selectedUrgency;
  String? _selectedStatus = 'active'; // Default to active requests
  
  final List<String> _bloodTypes = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];
  final List<String> _urgencies = ['critical', 'urgent', 'normal'];
  final List<String> _statuses = ['active', 'fulfilled', 'expired'];

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    try {
      if (!mounted) return;
      
      setState(() {
        _isLoading = true;
        _error = null;
      });
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Try to get device location
      double? latitude;
      double? longitude;
      try {
        final pos = await LocationService().getUserLocation();
        latitude = pos.latitude;
        longitude = pos.longitude;
        print('BloodRequestListScreen: Location obtained: $latitude, $longitude');
      } catch (locErr) {
        print('BloodRequestListScreen: Could not get location: $locErr');
      }

      print('BloodRequestListScreen: Fetching blood requests...');
      final data = await authProvider.apiService.getAllBloodRequests(latitude: latitude, longitude: longitude);
      
      print('BloodRequestListScreen: Received ${data.length} requests');
      
      if (!mounted) return;
      
      setState(() {
        _allRequests = List<Map<String, dynamic>>.from(data);
        
        // Sort by date descending (latest first)
        _allRequests.sort((a, b) {
          final dateAStr = (a['createdAt'] ?? a['date'] ?? '').toString();
          final dateBStr = (b['createdAt'] ?? b['date'] ?? '').toString();
          final dateA = DateTime.tryParse(dateAStr) ?? DateTime(0);
          final dateB = DateTime.tryParse(dateBStr) ?? DateTime(0);
          return dateB.compareTo(dateA);
        });
        
        _isLoading = false;
        _error = null;
      });
      
      _applyFilters();
    } catch (e) {
      print("BloodRequestListScreen: Error fetching requests: $e");
      if (mounted) {
        setState(() {
          _error = "Error loading requests: ${e.toString()}";
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    if (!mounted) return;
    
    setState(() {
      _filteredRequests = _allRequests.where((request) {
        // Filter by blood type
        if (_selectedBloodType != null) {
          final requestBloodType = (request['bloodType'] ?? request['blood_group'] ?? request['bloodGroup'] ?? '').toString().toUpperCase();
          if (requestBloodType != _selectedBloodType!.toUpperCase()) {
            return false;
          }
        }

        // Filter by urgency
        if (_selectedUrgency != null) {
          final requestUrgency = (request['urgency'] ?? 'normal').toString().toLowerCase();
          if (requestUrgency != _selectedUrgency!.toLowerCase()) {
            return false;
          }
        }

        // Filter by status
        if (_selectedStatus != null) {
          final requestStatus = (request['status'] ?? 'active').toString().toLowerCase();
          if (requestStatus != _selectedStatus!.toLowerCase()) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  void _resetFilters() {
    setState(() {
      _selectedBloodType = null;
      _selectedUrgency = null;
      _selectedStatus = 'active';
      _applyFilters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Blood Requests"),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedBloodType != null || _selectedUrgency != null || _selectedStatus != 'active')
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _resetFilters,
              tooltip: 'Clear Filters',
            ),
        ],
      ),
      body: Column(
        children: [
          // Filters Section
          Padding(
            padding: EdgeInsets.all(size.width * 0.04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Blood Type Filter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Blood Type",
                      style: AppTextStyles.body2(context),
                    ),
                    SizedBox(height: size.width * 0.02),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _bloodTypes.map((bloodType) {
                          final isSelected = _selectedBloodType == bloodType;
                          return Padding(
                            padding: EdgeInsets.only(right: size.width * 0.02),
                            child: FilterChip(
                              label: Text(bloodType),
                              selected: isSelected,
                              backgroundColor: Colors.grey.shade200,
                              selectedColor: AppColors.primary.withOpacity(0.7),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedBloodType = selected ? bloodType : null;
                                  _applyFilters();
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.width * 0.04),

                // Urgency Filter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Urgency",
                      style: AppTextStyles.body2(context),
                    ),
                    SizedBox(height: size.width * 0.02),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _urgencies.map((urgency) {
                          final isSelected = _selectedUrgency == urgency;
                          final urgencyColor = urgency == 'critical'
                              ? Colors.red
                              : urgency == 'urgent'
                                  ? Colors.orange
                                  : Colors.green;
                          return Padding(
                            padding: EdgeInsets.only(right: size.width * 0.02),
                            child: FilterChip(
                              label: Text(urgency.toUpperCase()),
                              selected: isSelected,
                              backgroundColor: urgencyColor.withOpacity(0.2),
                              selectedColor: urgencyColor.withOpacity(0.7),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : urgencyColor,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedUrgency = selected ? urgency : null;
                                  _applyFilters();
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.width * 0.04),

                // Status Filter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Status",
                      style: AppTextStyles.body2(context),
                    ),
                    SizedBox(height: size.width * 0.02),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _statuses.map((status) {
                          final isSelected = _selectedStatus == status;
                          return Padding(
                            padding: EdgeInsets.only(right: size.width * 0.02),
                            child: FilterChip(
                              label: Text(status.toUpperCase()),
                              selected: isSelected,
                              backgroundColor: Colors.grey.shade200,
                              selectedColor: AppColors.primary.withOpacity(0.7),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedStatus = selected ? status : null;
                                  _applyFilters();
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider
          Divider(color: Colors.grey.shade300),

          // Requests List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchRequests,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(_error!, style: const TextStyle(color: Colors.red)),
                              SizedBox(height: size.width * 0.04),
                              ElevatedButton(
                                onPressed: _fetchRequests,
                                child: const Text("Retry"),
                              ),
                            ],
                          ),
                        )
                      : _filteredRequests.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.bloodtype_outlined,
                                    size: size.width * 0.15,
                                    color: Colors.grey.shade400,
                                  ),
                                  SizedBox(height: size.width * 0.04),
                                  Text(
                                    "No requests found",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: size.width * 0.04,
                                    ),
                                  ),
                                  SizedBox(height: size.width * 0.02),
                                  Text(
                                    "Try changing your filters",
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: size.width * 0.035,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.all(size.width * 0.04),
                              itemCount: _filteredRequests.length,
                              itemBuilder: (context, index) {
                                final request = _filteredRequests[index];
                                return Padding(
                                  padding: EdgeInsets.only(bottom: size.width * 0.03),
                                  child: RequestCard(
                                    request: request,
                                    onCall: () => _handleCall(request),
                                    onDonated: () => _handleMarkDonated(request),
                                    onTap: () => _handleRespond(request),
                                    onRespond: () => _handleRespond(request),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRespond(Map<String, dynamic> request) async {
    final requestId = request['_id'] ?? request['id'];
    if (requestId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(
          requestId: requestId.toString(),
          requestData: request,
        ),
      ),
    ).then((_) => _fetchRequests());
  }

  Future<void> _handleCall(Map<String, dynamic> request) async {
    final phone = (request['phoneNumber'] ?? request['contactNumber'] ?? request['phone'] ?? '').toString();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone number available')));
      return;
    }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch phone dialer')));
    }
  }

  Future<void> _handleMarkDonated(Map<String, dynamic> request) async {
    final requestId = request['_id'] ?? request['id'];
    if (requestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid request ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Donation'),
        content: const Text(
          'Have you successfully donated blood for this request?\n\n'
          'This will notify the requester to confirm your donation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Yes, I Donated'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.apiService.markDonated(requestId.toString());

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request marked as donated! Waiting for receiver confirmation.'),
          backgroundColor: Colors.green,
        ),
      );

      _fetchRequests();
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
