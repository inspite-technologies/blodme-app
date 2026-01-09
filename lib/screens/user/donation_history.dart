import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'package:intl/intl.dart';
import '../../utils/app_styles.dart';

// Models
class Donation {
  final String id;
  final DateTime date;
  final String location;
  final String recipient;
  final String status;
  final String bloodType;
  final String quantity;

  Donation({
    required this.id,
    required this.date,
    required this.location,
    required this.recipient,
    required this.status,
    required this.bloodType,
    required this.quantity,
  });

  factory Donation.fromJson(Map<String, dynamic> json, {String? fallbackBloodType}) {
    final request = json['requestId'] ?? {};
    return Donation(
      id: json['_id'] ?? '',
      date: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      location: request['hospitalName'] ?? 'Unknown Location',
      recipient: request['hospitalName'] ?? 'Unknown Recipient',
      status: json['status'] ?? 'pending',
      bloodType: request['bloodType'] ?? fallbackBloodType ?? 'N/A',
      quantity: '${request['units'] ?? 1} Unit(s)',
    );
  }
}

class StatusHelper {
  static String getDisplayName(String status) {
    if (status.toLowerCase() == 'completed' || status.toLowerCase() == 'accepted') return 'Completed';
    return 'Pending';
  }
  
  static Color getColor(String status) {
    if (status.toLowerCase() == 'completed' || status.toLowerCase() == 'accepted') return AppColors.success;
    return AppColors.warning;
  }
}

// Main Screen
class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({super.key});

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
  List<Donation> _donations = [];
  bool _isLoading = true;
  String? _error;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userBloodType = authProvider.user?.bloodType;
      // Only fetch completed donations
      final result = await authProvider.apiService.getDonationHistory();
      
      if (mounted) {
        setState(() {
          _totalCount = result['count'] ?? 0;
          final List data = result['data'] ?? [];
          _donations = data.map((item) => Donation.fromJson(item, fallbackBloodType: userBloodType)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching history: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isLargeScreen = size.width >= 600;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _buildAppBar(isSmallScreen),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isLargeScreen ? 800 : double.infinity,
                    ),
                    child: Column(
                      children: [
                        _StatisticsCard(
                          totalDonations: _totalCount,
                          isSmallScreen: isSmallScreen,
                        ),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _fetchHistory,
                            child: _DonationsList(
                              donations: _donations,
                              isSmallScreen: isSmallScreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isSmallScreen) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primary,
      title: Text(
        'Donation History',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isSmallScreen ? 18 : 22,
        ),
      ),
      centerTitle: true,
    );
  }
}

// Statistics Card Widget
class _StatisticsCard extends StatelessWidget {
  final int totalDonations;
  final bool isSmallScreen;

  const _StatisticsCard({
    required this.totalDonations,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
            Color(0xFFFF6B6B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          // Main content
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 20.0 : 28.0,
              vertical: isSmallScreen ? 24.0 : 32.0,
            ),
            child: Row(
              children: [
                // Icon section
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 14 : 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: AppColors.primary,
                    size: isSmallScreen ? 28 : 36,
                  ),
                ),
                SizedBox(width: isSmallScreen ? 16 : 20),
                // Stats section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Completed Donations',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: isSmallScreen ? 13 : 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            totalDonations.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isSmallScreen ? 42 : 52,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              'times',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                 fontSize: isSmallScreen ? 14 : 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Lives saved indicator
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 10 : 12,
                          vertical: isSmallScreen ? 4 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.people,
                              color: Colors.white,
                              size: isSmallScreen ? 14 : 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${totalDonations * 3} lives saved',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isSmallScreen ? 11 : 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

// Donations List Widget
class _DonationsList extends StatelessWidget {
  final List<Donation> donations;
  final bool isSmallScreen;

  const _DonationsList({
    required this.donations,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    if (donations.isEmpty) {
      return _EmptyState(isSmallScreen: isSmallScreen);
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12.0 : 16.0,
      ),
      itemCount: donations.length,
      itemBuilder: (context, index) {
        return _DonationCard(
          donation: donations[index],
          isSmallScreen: isSmallScreen,
        );
      },
    );
  }
}

// Empty State Widget
class _EmptyState extends StatelessWidget {
  final bool isSmallScreen;

  const _EmptyState({required this.isSmallScreen});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: isSmallScreen ? 56 : 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: isSmallScreen ? 12 : 16.0),
          Text(
            'No donations found',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// Donation Card Widget
class _DonationCard extends StatelessWidget {
  final Donation donation;
  final bool isSmallScreen;

  const _DonationCard({
    required this.donation,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        bottom: isSmallScreen ? 12.0 : 16.0,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(
          isSmallScreen ? 12.0 : 16.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _StatusBanner(
            status: donation.status,
            bloodType: donation.bloodType,
            isSmallScreen: isSmallScreen,
          ),
          _DonationDetails(
            donation: donation,
            isSmallScreen: isSmallScreen,
          ),
        ],
      ),
    );
  }
}

// Status Banner Widget
class _StatusBanner extends StatelessWidget {
  final String status;
  final String bloodType;
  final bool isSmallScreen;

  const _StatusBanner({
    required this.status,
    required this.bloodType,
    required this.isSmallScreen,
  });

  bool get _isCompleted => StatusHelper.getDisplayName(status) == 'Completed';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12.0 : 16.0,
        vertical: isSmallScreen ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(
            isSmallScreen ? 12.0 : 16.0,
          ),
          topRight: Radius.circular(
            isSmallScreen ? 12.0 : 16.0,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: isSmallScreen ? 18 : 20,
          ),
          SizedBox(width: isSmallScreen ? 6 : 8.0),
          Text(
            'Completed',
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
              fontSize: isSmallScreen ? 12 : 14,
            ),
          ),
          const Spacer(),
          _BloodTypeBadge(
            bloodType: bloodType,
            isSmallScreen: isSmallScreen,
          ),
        ],
      ),
    );
  }
}

// Blood Type Badge Widget
class _BloodTypeBadge extends StatelessWidget {
  final String bloodType;
  final bool isSmallScreen;

  const _BloodTypeBadge({
    required this.bloodType,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 10 : 12,
        vertical: isSmallScreen ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        bloodType,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: isSmallScreen ? 11 : 12,
        ),
      ),
    );
  }
}

// Donation Details Widget
class _DonationDetails extends StatelessWidget {
  final Donation donation;
  final bool isSmallScreen;

  const _DonationDetails({
    required this.donation,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(
        isSmallScreen ? 12.0 : 16.0,
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.calendar_today,
            label: 'Date',
            value: _formatDate(donation.date),
            isSmallScreen: isSmallScreen,
          ),
          SizedBox(height: isSmallScreen ? 10 : 12),
          _DetailRow(
            icon: Icons.location_on,
            label: 'Location',
            value: donation.location,
            isSmallScreen: isSmallScreen,
          ),
          SizedBox(height: isSmallScreen ? 10 : 12),
          _DetailRow(
            icon: Icons.local_hospital,
            label: 'Recipient',
            value: donation.recipient,
            isSmallScreen: isSmallScreen,
          ),
          SizedBox(height: isSmallScreen ? 10 : 12),
          _DetailRow(
            icon: Icons.water_drop,
            label: 'Quantity',
            value: donation.quantity,
            isSmallScreen: isSmallScreen,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}

// Detail Row Widget
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isSmallScreen;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: isSmallScreen ? 18 : 20,
          color: AppColors.textMedium,
        ),
        SizedBox(width: isSmallScreen ? 10 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isSmallScreen ? 11 : 12,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: isSmallScreen ? 13 : 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}