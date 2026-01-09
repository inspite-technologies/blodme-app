import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/app_styles.dart';

class DonationConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> data; // Contains donorId, requestId, donorName, etc.

  const DonationConfirmationScreen({super.key, required this.data});

  @override
  State<DonationConfirmationScreen> createState() => _DonationConfirmationScreenState();
}

class _DonationConfirmationScreenState extends State<DonationConfirmationScreen> {
  bool _isLoading = false;

  Future<void> _handleResponse(bool confirmed) async {
    // print('╔════════════════════════════════════════╗');
    // print('║   DONATION CONFIRMATION - START        ║');
    // print('╚════════════════════════════════════════╝');
    // print('DonationConfirmation: Full notification data: ${widget.data}');
    // print('DonationConfirmation: Confirmed: $confirmed');
    
    final requestId = widget.data['requestId']?.toString();
    final donorId = widget.data['donorId']?.toString();
    
    // Extract donor info for fallback matching
    final donorName = widget.data['donorName'] ?? widget.data['name'] ?? 'this donor';
    final donorPhone = widget.data['donorPhone'] ?? widget.data['phone'];
    
    print('DonationConfirmation: requestId from notification: $requestId');
    print('DonationConfirmation: donorId from notification: $donorId');

    if (requestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Missing request information'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Donor ID might be missing from notification.
    // For confirmation, backend might not need it.
    // For rejection, backend DOES need it.
    String safeDonorId = donorId ?? '';
    print('DonationConfirmation: Initial safeDonorId: "$safeDonorId"');

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // If donorId is missing, try to fetch it from donors list
      if (safeDonorId.isEmpty) {
        print('DonationConfirmation: ⚠️ Donor ID is empty, attempting fallback fetch...');
        try {
          print('DonationConfirmation: Fetching donors list for requestId: $requestId');
          // Use the specific endpoint to get donors list
          final donorsList = await authProvider.apiService.getRequestDonors(requestId);
          
          print('DonationConfirmation: Donors list received: ${donorsList.length} items');
          
          if (donorsList.isNotEmpty) {
            // Find donor with status 'approved' (meaning they marked as donated)
            // The backend 'approveRespond' sets status to 'approved'
            var targetDonor = donorsList.firstWhere(
              (d) => d['status'] == 'approved',
              orElse: () => <String, dynamic>{},
            );
            
            // If no approved donor, try finding by name/phone if available in notification
            if (targetDonor.isEmpty && (donorName != 'this donor' || donorPhone != null)) {
               print('DonationConfirmation: No approved donor found, trying to match by details...');
               targetDonor = donorsList.firstWhere(
                (d) {
                  final dInfo = d['donorId']; // This is usually an object
                  if (dInfo is Map) {
                    return (donorName != 'this donor' && dInfo['name'] == donorName) || 
                           (donorPhone != null && dInfo['phoneNumber'] == donorPhone);
                  }
                  return false;
                },
                orElse: () => <String, dynamic>{},
              );
            }

            print('DonationConfirmation: Target donor found: ${targetDonor.isNotEmpty}');
            
            if (targetDonor.isNotEmpty) {
              // Extract donor ID
              final dId = targetDonor['donorId'];
              if (dId is Map) {
                safeDonorId = dId['_id']?.toString() ?? dId['id']?.toString() ?? '';
              } else {
                safeDonorId = dId?.toString() ?? '';
              }
              print('DonationConfirmation: ✅ Found donor ID from list: $safeDonorId');
            } else {
              print('DonationConfirmation: ❌ Could not match any donor in the list');
            }
          } else {
            print('DonationConfirmation: ❌ Donors list is empty');
          }
        } catch (e) {
          print('DonationConfirmation: ❌ Failed to fetch donor ID: $e');
        }
      } else {
        print('DonationConfirmation: ✅ Using donorId from notification');
      }

      print('DonationConfirmation: Final safeDonorId to send: "$safeDonorId"');
      
      // If we still don't have a donorId, show error and return
      if (safeDonorId.isEmpty) {
        setState(() => _isLoading = false);
        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to identify the donor. Please try again or contact support.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
        return;
      }
      
      print('DonationConfirmation: Calling ${confirmed ? "confirmDonation" : "rejectDonation"}...');

      if (confirmed) {
        // Confirm donation - increases donor's donation count and notifies donor
        await authProvider.apiService.confirmDonation(
          requestId: requestId,
          donorId: safeDonorId,
        );
// ... (rest of the file)

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Donation confirmed! The donor has been notified and their donation count has been updated.'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        // Reject donation claim - notifies donor
        await authProvider.apiService.rejectDonation(
          requestId: requestId,
          donorId: safeDonorId,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.info, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Donation claim rejected. The donor has been notified.'),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade700,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      // Navigate back to home
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (!mounted) return;
      
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    // Extract donor information from notification data
    final donorName = widget.data['donorName'] ?? widget.data['name'] ?? 'this donor';
    final donorBloodType = widget.data['donorBloodType'] ?? widget.data['bloodType'];
    final donorPhone = widget.data['donorPhone'] ?? widget.data['phone'];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Donation'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon and Header
              Container(
                padding: EdgeInsets.all(width * 0.05),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(width * 0.04),
                  border: Border.all(color: AppColors.primaryLight, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.bloodtype_rounded,
                      size: width * 0.2,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: height * 0.02),
                    Text(
                      'Donation Confirmation',
                      style: TextStyle(
                        fontSize: width * 0.05,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: height * 0.01),
                    Text(
                      'Please verify if the donation was completed',
                      style: TextStyle(
                        fontSize: width * 0.035,
                        color: AppColors.textMedium,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.03),

              // Donor Information Card
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                color: AppColors.white,
                child: Padding(
                  padding: EdgeInsets.all(width * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Donor Information',
                        style: TextStyle(
                          fontSize: width * 0.045,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Divider(height: height * 0.025, thickness: 1.5),
                      _buildInfoRow(Icons.person, 'Name', donorName, width),
                      if (donorBloodType != null)
                        _buildInfoRow(Icons.bloodtype, 'Blood Type', donorBloodType.toString(), width),
                      if (donorPhone != null)
                        _buildInfoRow(Icons.phone, 'Phone', donorPhone.toString(), width),
                    ],
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),

              // Question Container
              Container(
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  border: Border.all(color: AppColors.warning, width: 2),
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: AppColors.warning, size: width * 0.08),
                    SizedBox(width: width * 0.03),
                    Expanded(
                      child: Text(
                        'Did $donorName donate blood to you?',
                        style: TextStyle(
                          fontSize: width * 0.042,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : () => _handleResponse(false),
                      icon: Icon(Icons.close, size: width * 0.05),
                      label: Text(
                        'No',
                        style: TextStyle(fontSize: width * 0.04, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textLight,
                        foregroundColor: AppColors.white,
                        padding: EdgeInsets.symmetric(vertical: height * 0.02),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(width * 0.03),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.04),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : () => _handleResponse(true),
                      icon: _isLoading
                          ? SizedBox(
                              width: width * 0.05,
                              height: width * 0.05,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(Icons.check_circle, size: width * 0.05),
                      label: Text(
                        _isLoading ? 'Processing...' : 'Yes, Confirm',
                        style: TextStyle(fontSize: width * 0.04, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: AppColors.white,
                        padding: EdgeInsets.symmetric(vertical: height * 0.02),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(width * 0.03),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: height * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, double width) {
    return Padding(
      padding: EdgeInsets.only(bottom: width * 0.025),
      child: Row(
        children: [
          Icon(icon, size: width * 0.05, color: AppColors.primary),
          SizedBox(width: width * 0.03),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: width * 0.038,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: width * 0.038,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
