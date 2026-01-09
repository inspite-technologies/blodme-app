import 'dart:async';
import 'package:bloodme/route/app_routers.dart';
import 'package:bloodme/screens/user/blood_request_list_screen.dart';
import 'package:bloodme/screens/user/profile_screen.dart';
import 'package:bloodme/screens/user/blood_request_screen.dart';
import 'package:bloodme/screens/user/donation_history.dart';
import 'package:bloodme/services/location_service.dart';
import 'package:bloodme/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bloodme/widgets/request_card.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bloodme/screens/request_details_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/fcm_provider.dart';
import '../../utils/app_styles.dart';

class PersonHomeScreen extends StatefulWidget {
  const PersonHomeScreen({super.key});

  @override
  State<PersonHomeScreen> createState() => _PersonHomeScreenState();
}

class _PersonHomeScreenState extends State<PersonHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeDashboard(),
    const BloodRequestListScreen(),
    const DonationHistoryScreen(),
    const UserProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _sendLocationAutomatically();
    _saveFcmTokenAfterLogin();
    // Refresh user data to get latest stats
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).refreshUser();
    });
  }

  Future<void> _sendLocationAutomatically() async {
    try {
      final locationService = LocationService();
      final pos = await locationService.getUserLocation();
      
      // Send location silently to backend
      final apiService = ApiService();
      await apiService.sendLocation(pos.latitude, pos.longitude);
      
      print("PersonHomeScreen: Location auto sent! Lat: ${pos.latitude}, Lng: ${pos.longitude}");
    } catch (e) {
      print("PersonHomeScreen: Error sending location: $e");
      // Don't show error to user, just log it
    }
  }

  Future<void> _saveFcmTokenAfterLogin() async {
    try {
      final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
    await fcmProvider.init();
      print('PersonHomeScreen: FCM token saved successfully after login');
    } catch (e) {
      print('PersonHomeScreen: Error saving FCM token: $e');
      // Don't block the home screen if FCM token save fails
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavigation(theme, colorScheme),
    );
  }

  Widget _buildBottomNavigation(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMedium,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        backgroundColor: AppColors.white,
        elevation: 0, // Elevation handled by Container shadow
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bloodtype_outlined),
            activeIcon: Icon(Icons.bloodtype),
            label: "Requests",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: "History",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}


class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  List<Map<String, dynamic>> _requests = []; // Changed to List<Map>
  List<Map<String, dynamic>> _banners = [];
  bool _isLoading = true;
  bool _isBannersLoading = true;
  String? _error;
  bool _showAllRequests = false; // Track if showing all or just 4
  
  // Carousel state
  final PageController _pageController = PageController();
  int _currentBannerIndex = 0;
  Timer? _carouselTimer;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
    _fetchBanners();
    
    // Start auto-play timer
    _startCarouselTimer();
    
    // Register callback to refresh when new blood request notification arrives
    Future.microtask(() {
      final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
      fcmProvider.setOnNewBloodRequestCallback(_handleNewRequestNotification);
      print('HomeDashboard: Registered for new blood request notifications');
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    // Unregister callback to prevent memory leaks
    final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
    fcmProvider.setOnNewBloodRequestCallback(null);
    super.dispose();
  }

  void _startCarouselTimer() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_banners.isEmpty) return;
      
      if (_pageController.hasClients) {
        int nextPage = _currentBannerIndex + 1;
        if (nextPage >= _banners.length) {
          nextPage = 0;
        }
        
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _fetchBanners() async {
    try {
      print('HomeDashboard: Starting to fetch banners...');
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      List<Map<String, dynamic>> banners = await authProvider.apiService.getAllBanners();
      
      print('╔════════════════════════════════════════╗');
      print('║   BANNER FETCH RESULT                  ║');
      print('╚════════════════════════════════════════╝');
      print('HomeDashboard: Received ${banners.length} banners');
      // Check if we received any valid banners with images
      bool hasValidBanners = banners.isNotEmpty && 
                            banners.any((b) => (b['AdImageUrl'] ?? b['imageUrl'] ?? b['image'] ?? b['bannerImage'] ?? b['url'] ?? '').toString().isNotEmpty);

      if (!hasValidBanners) {
        print('HomeDashboard: No valid banners with images found. Using default banners.');
        banners = [
          {
            'AdTitle': 'Donate Blood, Save Lives',
            'AdImageUrl': 'https://img.freepik.com/free-vector/blood-donation-concept-illustration_114360-1044.jpg',
            'isActive': true,
          },
          {
            'AdTitle': 'Be a Hero Today',
            'AdImageUrl': 'https://img.freepik.com/free-vector/flat-world-blood-donor-day-background_23-2149398863.jpg',
            'isActive': true,
          },
          {
            'AdTitle': 'Join the Movement',
            'AdImageUrl': 'https://img.freepik.com/free-vector/blood-donor-day-poster_1284-12988.jpg',
            'isActive': true,
          },
        ];
      }

      if (mounted) {
        setState(() {
          _banners = banners;
          _isBannersLoading = false;
        });
        print('HomeDashboard: Banners state updated, _banners.length = ${_banners.length}');
      }
    } catch (e) {
      print("HomeDashboard: Error fetching banners: $e");
      if (mounted) {
        setState(() {
          // Use defaults on error too
          _banners = [
            {
              'AdTitle': 'Donate Blood, Save Lives',
              'AdImageUrl': 'https://img.freepik.com/free-vector/blood-donation-concept-illustration_114360-1044.jpg',
              'isActive': true,
            },
            {
              'AdTitle': 'Be a Hero Today',
              'AdImageUrl': 'https://img.freepik.com/free-vector/flat-world-blood-donor-day-background_23-2149398863.jpg',
              'isActive': true,
            }, 
             {
              'AdTitle': 'Join the Movement',
              'AdImageUrl': 'https://img.freepik.com/free-vector/blood-donor-day-poster_1284-12988.jpg',
              'isActive': true,
            },
          ];
          _isBannersLoading = false;
        });
      }
    }
  }

  /// Called when a new blood request notification is received
  void _handleNewRequestNotification() {
    print('HomeDashboard: New blood request notification received! Auto-refreshing...');
    if (mounted) {
      // Show a brief indicator that we're refreshing
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.refresh, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('New blood request! Refreshing...'),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.blue.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _fetchRequests();
    }
  }

  Future<void> _refreshData() async {
    await Future.wait([
      _fetchRequests(),
      _fetchBanners(),
    ]);
  }

  Future<void> _fetchRequests() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      print("Fetching requests...");
      
      // Also refresh user stats
      authProvider.refreshUser();

      // Try to get device location and pass lat/lng to backend (required by API)
      double? latitude;
      double? longitude;
      try {
        final pos = await LocationService().getUserLocation();
        latitude = pos.latitude;
        longitude = pos.longitude;
        print('PersonHomeScreen: Using location lat=$latitude, lng=$longitude to fetch requests');
      } catch (locErr) {
        print('PersonHomeScreen: Could not get location: $locErr');
        // Continue without location
        latitude = null;
        longitude = null;
      }

      final data = await authProvider.apiService.getAllBloodRequests(latitude: latitude, longitude: longitude);
      print("Received data: $data");
      
      if (mounted) {
        setState(() {
          // Directly use the List<Map<String, dynamic>> from API
          _requests = List<Map<String, dynamic>>.from(data);
          
          // Sort by date descending (latest first)
          _requests.sort((a, b) {
            final dateAStr = (a['createdAt'] ?? a['date'] ?? '').toString();
            final dateBStr = (b['createdAt'] ?? b['date'] ?? '').toString();
            final dateA = DateTime.tryParse(dateAStr) ?? DateTime(0);
            final dateB = DateTime.tryParse(dateBStr) ?? DateTime(0);
            return dateB.compareTo(dateA);
          });
          
          print("Requests count: ${_requests.length}");
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching requests: $e");
      if (mounted) {
        setState(() {
          _error = "Error: $e";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              SizedBox(height: height * 0.02),
              _buildBannerCarousel(context),
              SizedBox(height: height * 0.02),
              _buildQuickActions(context),
              SizedBox(height: height * 0.03),
              _buildActiveRequests(),
              SizedBox(height: height * 0.025),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    
    return Container(
      decoration: BoxDecoration(
        gradient: theme.brightness == Brightness.light
            ? LinearGradient(
                colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(width * 0.08),
          bottomRight: Radius.circular(width * 0.08),
        ),
      ),
      padding: EdgeInsets.all(width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hello,", 
                    style: AppTextStyles.body1(context).copyWith(
                      color: AppColors.white.withOpacity(0.9),
                    )
                  ),
                  SizedBox(height: height * 0.005),
                  Text(user?.name ?? "Guest",
                    style: AppTextStyles.h2(context).copyWith(
                      color: AppColors.white,
                    )
                  ),
                ],
              ),
              Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.notifications_outlined,
                        color: AppColors.white, 
                        size: AppSizing.iconLarge(width)),
                    onPressed: () {
                      Navigator.pushNamed(context, notificationRoute);
                    },
                  ),
                  Positioned(
                    right: width * 0.02,
                    top: width * 0.02,
                    child: Container(
                      width: width * 0.025,
                      height: width * 0.025,
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: height * 0.025),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildProfileStat("Blood Type", user?.bloodType ?? "-", theme, colorScheme, width),
              _buildProfileStat("Donations", "${user?.totalDonations ?? 0}", theme, colorScheme, width),
              _buildProfileStat("Last Donation", 
                user?.lastDonationText ?? (user?.lastDonationDate != null 
                  ? "${DateTime.now().difference(user!.lastDonationDate!).inDays}d ago" 
                  : "Never"), 
                theme, colorScheme, width),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String label, String value, ThemeData theme, ColorScheme colorScheme, double width) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: width * 0.03, vertical: width * 0.02),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppSizing.radiusMedium(width)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.body1(context).copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: width * 0.005),
          Text(
            label,
            style: AppTextStyles.caption(context).copyWith(
              color: AppColors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerCarousel(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    
    // Use a fixed reasonable height if screen height is not available yet
    final carouselHeight = height > 0 ? height * 0.22 : 200.0;
    
    if (_isBannersLoading) {
      return Container(
        height: carouselHeight,
        width: width,
        margin: EdgeInsets.symmetric(horizontal: width * 0.04),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(width * 0.04),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_banners.isEmpty) {
      print('_buildBannerCarousel: Banners list is empty - hiding carousel');
      return const SizedBox.shrink();
    }
    
    return Column(
      children: [
        Container(
          height: carouselHeight,
          width: width,
          margin: EdgeInsets.symmetric(horizontal: width * 0.04),
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              
              // Log banner fields for debugging
              print('Banner $index fields: ${banner.keys}');
              
              // Backend uses 'AdImageUrl' field name
              final imageUrl = (banner['AdImageUrl'] ?? 
                                banner['imageUrl'] ?? 
                                banner['image_url'] ??
                                banner['image'] ?? 
                                banner['bannerImage'] ?? 
                                banner['url'] ?? '').toString();
              
              print('Banner $index imageUrl: $imageUrl');
              
              return Container(
                margin: EdgeInsets.symmetric(horizontal: width * 0.01),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * 0.04),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(width * 0.04),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey.shade200,
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            print('Banner image load error: $error');
                            return Container(
                              color: Colors.grey.shade300,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_not_supported,
                                      size: width * 0.1, color: Colors.grey),
                                  SizedBox(height: width * 0.02),
                                  Text(
                                    'Image unavailable',
                                    style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: width * 0.03),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Icon(Icons.image,
                                size: width * 0.1, color: Colors.grey),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: width * 0.03),
        // Indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (index) {
            return Container(
              width: _currentBannerIndex == index ? width * 0.06 : width * 0.02,
              height: width * 0.02,
              margin: EdgeInsets.symmetric(horizontal: width * 0.01),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(width * 0.01),
                color: _currentBannerIndex == index
                    ? Theme.of(context).primaryColor
                    : Colors.grey.shade300,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RequestBloodScreen(),
            ),
          ).then((_) => _fetchRequests()); // Refresh on return
        },
        borderRadius: BorderRadius.circular(width * 0.05),
        child: Container(
          padding: EdgeInsets.all(width * 0.06),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade600, Colors.red.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(width * 0.05),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.03),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(width * 0.03),
                ),
                child: Icon(Icons.bloodtype, color: Colors.white, size: width * 0.08),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Request Blood",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width * 0.05,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: width * 0.01),
                    Text(
                      "Submit a blood request",
                      style: TextStyle(color: Colors.white70, fontSize: width * 0.035),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white, size: width * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveRequests() {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    
    // Show 4 requests by default, all when See All is clicked
    final displayRequests = _showAllRequests ? _requests : _requests.take(4).toList();
    final hasMore = _requests.length > 4;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Active Blood Requests",
                style: AppTextStyles.h2(context),
              ),
              if (hasMore)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _showAllRequests = !_showAllRequests;
                    });
                  },
                  child: Text(
                    _showAllRequests ? "Show Less" : "See All (${_requests.length})",
                    style: AppTextStyles.button(context).copyWith(
                      color: AppColors.primary,
                      fontSize: AppSizing.body2(width),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: width * 0.03),
          if (_isLoading)
            Center(child: Padding(
              padding: EdgeInsets.all(width * 0.05),
              child: const CircularProgressIndicator(),
            ))
          else if (_error != null)
             Center(child: Padding(
               padding: EdgeInsets.all(width * 0.05),
               child: Column(
                 children: [
                   Text(_error!, style: TextStyle(color: Colors.red, fontSize: width * 0.035)),
                   TextButton(onPressed: _fetchRequests, child: Text("Retry", style: TextStyle(fontSize: width * 0.035)))
                 ],
               ),
             ))
          else if (_requests.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(width * 0.05),
                child: Column(
                  children: [
                    Icon(Icons.bloodtype_outlined, size: width * 0.12, color: Colors.grey.shade400),
                    SizedBox(height: width * 0.03),
                    Text(
                      "No active requests nearby",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: width * 0.04),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: displayRequests.length,
              itemBuilder: (context, index) {
                final request = displayRequests[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: width * 0.03),
                  child: RequestCard(
                    request: request,
                    onCall: () => _handleCall(request),
                    onDonated: () => _handleMarkDonated(request),
                    onTap: () => _handleRespond(request), // Card-wide tap
                    onRespond: () => _handleRespond(request),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _handleRespond(Map<String, dynamic> request) async {
    // legacy handler kept for compatibility - opens request details
    final requestId = request['_id'] ?? request['id'];
    if (requestId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RequestDetailsScreen(requestId: requestId.toString(), requestData: request)),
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid request ID'), backgroundColor: Colors.red));
      return;
    }

    // Confirm donor action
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

    // Show loading
    if (!mounted) return;
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Get location for the approval
      double? lat;
      double? lng;
      try {
        final pos = await LocationService().getUserLocation();
        lat = pos.latitude;
        lng = pos.longitude;
      } catch (e) {
        print('Could not get location for donation mark: $e');
      }

      // Call markDonated (POST /approve/:id)
      // This sends notification to receiver: "Did this person donate?"
      await authProvider.apiService.markDonated(requestId.toString());

      if (!mounted) return;
      Navigator.pop(context); // hide loading

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request marked as donated! Waiting for receiver confirmation.'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Refresh list
      _fetchRequests();
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // hide loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

