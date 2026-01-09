import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../utils/app_styles.dart';

class DonorResponseScreen extends StatefulWidget {
  final Map<String, dynamic> donorData;

  const DonorResponseScreen({super.key, required this.donorData});

  @override
  State<DonorResponseScreen> createState() => _DonorResponseScreenState();
}

class _DonorResponseScreenState extends State<DonorResponseScreen> {
  final ApiService _apiService = ApiService();
  bool _isAccepting = false;

  Future<void> _acceptDonor() async {
    final requestId = widget.donorData['requestId']?.toString();
    // Robust donorId extraction
    final donorId = widget.donorData['donorId']?.toString() ?? 
                    widget.donorData['_id']?.toString() ?? 
                    widget.donorData['id']?.toString();

    print("DonorResponseScreen: Extracted requestId=$requestId, donorId=$donorId");
    print("DonorResponseScreen: Full donorData=${widget.donorData}");

    if (requestId == null || donorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing request or donor information')),
      );
      return;
    }

    setState(() => _isAccepting = true);

    try {
      await _apiService.acceptBloodRequest(
        requestId: requestId,
        donorId: donorId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donor accepted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Navigate to request details or close
      Navigator.pop(context);
      Navigator.pushNamed(
        context, 
        '/request-details',
        arguments: requestId,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAccepting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to accept donor: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Blood Request Accepted!'),
        backgroundColor: AppColors.success,
        foregroundColor: AppColors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success Message Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.success, AppColors.success.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'A donor has responded!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Someone is ready to help with your blood request',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Donor Details Card
            _buildSectionCard(
              context,
              title: 'Donor Information',
              icon: Icons.person,
              iconColor: Colors.blue,
              children: [
                _buildDetailRow(
                  icon: Icons.person_outline,
                  label: 'Name',
                  value: widget.donorData['donorName']?.toString() ?? 'N/A',
                ),
                _buildDetailRow(
                  icon: Icons.bloodtype,
                  label: 'Blood Group',
                  value: widget.donorData['donorBloodGroup']?.toString() ?? 'N/A',
                ),
                if (widget.donorData['donorPhone'] != null && widget.donorData['donorPhone'].toString().isNotEmpty)
                  _buildDetailRow(
                    icon: Icons.phone,
                    label: 'Phone Number',
                    value: widget.donorData['donorPhone'].toString(),
                    isClickable: true,
                    onTap: () {
                      // TODO: Implement call functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Call: ${widget.donorData['donorPhone']}')),
                      );
                    },
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Request Details Card
            _buildSectionCard(
              context,
              title: 'Request Details',
              icon: Icons.medical_services,
              iconColor: Colors.red,
              children: [
                _buildDetailRow(
                  icon: Icons.local_hospital,
                  label: 'Hospital',
                  value: widget.donorData['hospitalName']?.toString() ?? 'N/A',
                ),
                _buildDetailRow(
                  icon: Icons.water_drop,
                  label: 'Units Needed',
                  value: '${widget.donorData['units']?.toString() ?? 'N/A'} unit(s)',
                ),
                if (widget.donorData['notes'] != null && widget.donorData['notes'].toString().isNotEmpty)
                  _buildDetailRow(
                    icon: Icons.notes,
                    label: 'Notes',
                    value: widget.donorData['notes'].toString(),
                  ),
                _buildDetailRow(
                  icon: Icons.access_time,
                  label: 'Response Time',
                  value: DateFormat('dd-MMM-yyyy hh:mm a').format(DateTime.now()),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Action Buttons
            Column(
              children: [
                // Accept Donor Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isAccepting ? null : _acceptDonor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isAccepting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Accept Donor',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: theme.colorScheme.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to request details
                          Navigator.pop(context);
                          if (widget.donorData['requestId'] != null) {
                            Navigator.pushNamed(
                              context,
                              '/request-details',
                              arguments: widget.donorData['requestId'],
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'View Request',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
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
                  style: AppTextStyles.h3(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isClickable = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: isClickable ? onTap : null,
        borderRadius: BorderRadius.circular(8),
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
                    style: AppTextStyles.caption(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: AppTextStyles.body1(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: isClickable ? AppColors.primary : AppColors.textDark,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isClickable)
              Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
