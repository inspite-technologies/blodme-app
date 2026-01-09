import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/blood_request.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_styles.dart';

class RequestDetailsScreen extends StatefulWidget {
  final String requestId;
  final String? donorId;
  final Map<String, dynamic>? requestData;

  const RequestDetailsScreen({
    super.key, 
    required this.requestId, 
    this.donorId,
    this.requestData,
  });

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  bool _isResponding = false;
  BloodRequest? _request;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // If we received pre-filled request data (e.g. from a notification), use it
    if (widget.requestData != null) {
      try {
        _request = BloodRequest.fromJson(widget.requestData!);
        // If notification payload doesn't include essential fields (e.g. patientName),
        // fall back to loading full details from the API so UI isn't blank.
        final missingPatient = (_request?.patientName ?? '').trim().isEmpty;
        if (missingPatient) {
          // Load full details from API which will replace _request
          _loadRequestDetails();
        } else {
          _isLoading = false;
        }
      } catch (e) {
        // If parsing fails, fall back to loading from API
        _loadRequestDetails();
      }
    } else {
      _loadRequestDetails();
    }
  }

  Future<void> _loadRequestDetails() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await _apiService.getRequestDetails(widget.requestId);
      
      setState(() {
        _request = BloodRequest.fromJson(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Mark request as donated (fulfilled)
  // Accept the specific donor passed to this screen
  Future<void> _acceptDonor() async {
    if (widget.donorId == null || widget.donorId!.isEmpty) return;
    
    setState(() => _isResponding = true);
    try {
      print("RequestDetailsScreen: Accepting donor ${widget.donorId} for request ${widget.requestId}");
      
      await _apiService.acceptBloodRequest(
        requestId: widget.requestId,
        donorId: widget.donorId!,
      );
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donor accepted successfully!'), 
          backgroundColor: Colors.green
        ),
      );
      
      // Refresh details to show updated status
      _loadRequestDetails();
    } catch (e) {
      print("RequestDetailsScreen: Error accepting donor: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isResponding = false);
    }
  }

  Future<void> _markDonated() async {
    if (_request == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Donation'),
        content: Text('Have you completed the blood donation for ${_request!.patientName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            child: const Text('Yes, Donated'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isResponding = true);

    try {
      await _apiService.markDonated(widget.requestId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donation marked! Waiting for confirmation from requester.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isResponding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark donated: ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Blood Request Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading request',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _loadRequestDetails,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _request == null
                    ? const Center(child: Text('No request data available'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Urgency Banner
                            _buildUrgencyBanner(),
                            const SizedBox(height: 20),

                            // Blood Request Information with Patient Name
                            _buildSectionCard(
                              title: 'Blood Request Details',
                              icon: Icons.bloodtype,
                              iconColor: Colors.red,
                              children: [
                                _buildDetailRow(
                                  icon: Icons.person,
                                  label: 'Patient Name',
                                  value: _request!.patientName,
                                ),
                                _buildDetailRow(
                                  icon: Icons.bloodtype,
                                  label: 'Blood Type Required',
                                  value: _request!.bloodType,
                                ),
                                _buildDetailRow(
                                  icon: Icons.water_drop,
                                  label: 'Units Needed',
                                  value: '${_request!.unitsNeeded} unit(s)',
                                ),
                                _buildDetailRow(
                                  icon: Icons.priority_high,
                                  label: 'Urgency Level',
                                  value: _request!.urgency.toUpperCase(),
                                ),
                                _buildDetailRow(
                                  icon: Icons.check_circle_outline,
                                  label: 'Status',
                                  value: _request!.status.toUpperCase(),
                                  valueColor: _request!.status.toLowerCase() == 'fulfilled' ? Colors.green : null,
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Hospital Information (show only if hospital looks like a hospital)
                            if (_request!.hospital.trim().isNotEmpty && _request!.hospital.trim().toLowerCase() != _request!.patientName.trim().toLowerCase())
                              _buildSectionCard(
                                title: 'Hospital Information',
                                icon: Icons.local_hospital,
                                iconColor: Colors.blue,
                                children: [
                                  _buildDetailRow(
                                    icon: Icons.local_hospital,
                                    label: 'Hospital Name',
                                    value: _request!.hospital,
                                  ),
                                  if ((_request!.hospitalAddress ?? '').isNotEmpty)
                                    _buildDetailRow(
                                      icon: Icons.map,
                                      label: 'Hospital Address',
                                      value: _request!.hospitalAddress!,
                                    ),
                                  if (_request!.distance != null)
                                    _buildDetailRow(
                                      icon: Icons.directions,
                                      label: 'Distance',
                                      value: '${_request!.distance!.toStringAsFixed(1)} km away',
                                    ),
                                ],
                              ),

                            const SizedBox(height: 16),

                            // Additional Details
                            _buildSectionCard(
                              title: 'Additional Information',
                              icon: Icons.info,
                              iconColor: Colors.orange,
                              children: [
                                _buildDetailRow(
                                  icon: Icons.access_time,
                                  label: 'Request Created',
                                  value: DateFormat('dd MMM yyyy, hh:mm a')
                                      .format(_request!.createdAt),
                                ),
                                if (_request!.neededAt != null)
                                  _buildDetailRow(
                                    icon: Icons.schedule,
                                    label: 'Needed By',
                                    value: DateFormat('dd MMM yyyy, hh:mm a')
                                        .format(_request!.neededAt!),
                                  ),
                                if (_request!.notes != null &&
                                    _request!.notes!.isNotEmpty)
                                  _buildDetailRow(
                                    icon: Icons.notes,
                                    label: 'Additional Notes',
                                    value: _request!.notes!,
                                  ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Call Requester Button (Outlined)
                            if ((_request!.contactNumber ?? '').isNotEmpty)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final phone = _request!.contactNumber!;
                                    final uri = Uri(scheme: 'tel', path: phone);
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Could not launch phone dialer')),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.phone),
                                  label: Text('Call Requester: ${_request!.contactNumber}'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.green.shade700,
                                    side: BorderSide(color: Colors.green.shade700, width: 2),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 16),

                            // Accept Donor Button (if donorId is provided)
                            if (widget.donorId != null && widget.donorId!.isNotEmpty && _request!.status.toLowerCase() != 'fulfilled')
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _isResponding ? null : _acceptDonor,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: _isResponding
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                          )
                                        : const Text('Accept This Donor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ),

                            // Mark Donated Button (Only for non-fulfilled requests)
                            if (_request!.status.toLowerCase() != 'fulfilled')
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isResponding ? null : _markDonated,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isResponding
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.check_circle_outline),
                                          SizedBox(width: 8),
                                          Text(
                                            'Donated',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _buildUrgencyBanner() {
    Color bannerColor;
    IconData bannerIcon;
    String bannerText;

    if (_request!.status.toLowerCase() == 'fulfilled') {
      bannerColor = Colors.green;
      bannerIcon = Icons.check_circle;
      bannerText = 'COMPLETED - Donation successfully finished';
    } else {
      switch (_request!.urgency.toLowerCase()) {
        case 'critical':
          bannerColor = AppColors.error;
          bannerIcon = Icons.emergency;
          bannerText = 'CRITICAL - Immediate assistance required!';
          break;
        case 'urgent':
          bannerColor = AppColors.warning;
          bannerIcon = Icons.warning;
          bannerText = 'URGENT - Quick response needed';
          break;
        default:
          bannerColor = AppColors.primary;
          bannerIcon = Icons.info;
          bannerText = 'Normal priority request';
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: bannerColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(bannerIcon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              bannerText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textLight),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}