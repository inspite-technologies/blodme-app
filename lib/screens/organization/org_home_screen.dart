import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import 'org_profile_screen.dart';
import '../../utils/app_styles.dart';
import '../../route/app_routers.dart';

// Main Home Screen
class OrganizationHomeScreen extends StatefulWidget {
  final String? donorId;
  final String? requestId;
  final Map<String, dynamic>? donorData;

  const OrganizationHomeScreen({
    super.key,
    this.donorId,
    this.requestId,
    this.donorData,
  });

  @override
  State<OrganizationHomeScreen> createState() => _OrganizationHomeScreenState();
}

class _OrganizationHomeScreenState extends State<OrganizationHomeScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _orgData;
  bool _isLoading = true;
  int _donorCount = 0;

  @override
  void initState() {
    super.initState();
    
    // Ensure user data is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user == null) {
        print('OrganizationHomeScreen: User is null, checking auth status...');
        authProvider.checkAuthStatus();
      }
      _loadOrganizationData();
    });
  }

  Future<void> _loadOrganizationData() async {
    try {
      setState(() => _isLoading = true);
      
      final response = await _apiService.getOrganizationProfile();
      
      if (mounted) {
        setState(() {
          _orgData = response['organization'];
          // Extract donor count from the response
          // Check multiple possible field names from backend
          _donorCount = _orgData?['totalUsers'] ??      // From /all-organizations endpoint
                        _orgData?['totalDonors'] ??      // Common field name
                        _orgData?['donorCount'] ??        // Alternative field name
                        _orgData?['donors']?.length ?? 0; // Fallback to array length
          _isLoading = false;
          
          print('OrganizationHomeScreen: Loaded org data');
          print('OrganizationHomeScreen: Donor count: $_donorCount');
        });
      }
    } catch (e) {
      print('OrganizationHomeScreen: Error loading org data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Connect'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_2_outlined),
            onPressed: () {
              // Navigate to profile
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrganizationProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadOrganizationData,
              child: ListView(
                padding: EdgeInsets.all(width * 0.04),
                children: [
                  
                  // Welcome Section
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      final orgName = authProvider.user?.name ?? 'Organization';
                      return _buildWelcomeSection(context, orgName, width, height);
                    },
                  ),
                  SizedBox(height: height * 0.03),
                  
                  // Statistics Section
                  _buildStatisticsSection(context, width, height),
                  SizedBox(height: height * 0.03),
                ],
              ),
            ),
          ),
          // Quick Actions - Fixed at bottom above safe area
          SafeArea(
            top: false,
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.all(width * 0.04),
              child: _buildQuickActionsSection(context, width, height),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context, String orgName, double width, double height) {
    return Container(
      decoration: AppCardStyles.info(width),
      padding: AppSizing.paddingCard(width),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
            ),
            child: Icon(
              Icons.bloodtype,
              color: AppColors.white,
              size: AppSizing.iconLarge(width),
            ),
          ),
          SizedBox(width: width * 0.04),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back, $orgName!',
                  style: AppTextStyles.h3(context).copyWith(
                    color: AppColors.primaryDark,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'Manage your blood donation operations',
                  style: AppTextStyles.body2(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, double width, double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: width * 0.055,
              ),
        ),
        SizedBox(height: height * 0.015),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.person_add,
                title: 'Add Donor',
                color: const Color(0xFFD32F2F),
                onTap: () => Navigator.pushNamed(context, adddonarRoute),
                width: width,
                height: height,
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.people,
                title: 'Donors List',
                color: const Color(0xFF1976D2),
                onTap: () => Navigator.pushNamed(context, orgDonorsListRoute),
                width: width,
                height: height,
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.015),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.share,
                title: 'Share Join Link',
                color: const Color(0xFF43A047),
                onTap: () => _shareJoinLink(context),
                width: width,
                height: height,
              ),
            ),
            SizedBox(width: width * 0.03),
            // Empty space for symmetry, or add another action card later
            Expanded(child: Container()),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required double width,
    required double height,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(width * 0.04),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.04),
        child: Padding(
          padding: EdgeInsets.all(width * 0.05),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.03),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: width * 0.07,
                ),
              ),
              SizedBox(height: height * 0.015),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: width * 0.04,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareJoinLink(BuildContext context) async {
  try {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    final orgId = authProvider.user!.id.toString();

    if (orgId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid organization ID')),
      );
      return;
    }

    // Encode for safety
    final encodedOrgId = Uri.encodeComponent(orgId);

    // Deep link (App)
    final deepLink = 'bloodme://register?org_id=$encodedOrgId';

    // Web fallback (API)
    final joinLink =
        await authProvider.apiService.getOrganizationJoinLink(orgId);

    if (joinLink.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to generate join link')),
      );
      return;
    }

    await Share.share(
      '''
Join our Blood Donation Network 🩸

📱 App Link (recommended):
$deepLink

🌐 Web Link:
$joinLink
''',
      subject: 'Join BloodMe',
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Something went wrong. Please try again.')),
    );
  }
}


  Widget _buildStatisticsSection(BuildContext context, double width, double height) {
    return Container(
      padding: AppSizing.paddingAll(width),
      decoration: AppCardStyles.gradient(width),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            icon: Icons.people,
            count: _isLoading ? '...' : _donorCount.toString(),
            label: 'Total Donors',
            width: width,
          ),
          Container(
            width: 1,
            height: height * 0.06,
            color: AppColors.white.withOpacity(0.3),
          ),
          _buildStatItem(
            context,
            icon: Icons.water_drop,
            count: '0',
            label: 'Total Donations',
            width: width,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String count,
    required String label,
    required double width,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.white, size: AppSizing.iconLarge(width)),
        SizedBox(height: width * 0.02),
        Text(
          count,
          style: AppTextStyles.h1(context).copyWith(
            color: AppColors.white,
          ),
        ),
        SizedBox(height: width * 0.01),
        Text(
          label,
          style: AppTextStyles.body2(context).copyWith(
            color: AppColors.white.withOpacity(0.9),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}