import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/app_styles.dart';
import '../../widgets/info_card.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/custom_dialogs.dart';

class OrganizationProfileScreen extends StatefulWidget {
  const OrganizationProfileScreen({super.key});

  @override
  State<OrganizationProfileScreen> createState() => _OrganizationProfileScreenState();
}

class _OrganizationProfileScreenState extends State<OrganizationProfileScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _orgData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrganizationProfile();
  }

  Future<void> _loadOrganizationProfile() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await _apiService.getOrganizationProfile();
      
      setState(() {
        _orgData = response['organization'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleEditProfile() async {
    final orgNameController = TextEditingController(text: _orgData!['orgName'] ?? _orgData!['name'] ?? '');
    final licenseNoController = TextEditingController(text: _orgData!['licenseNo'] ?? '');
    final contactPersonController = TextEditingController(text: _orgData!['contactPerson'] ?? '');
    final emailController = TextEditingController(text: _orgData!['email'] ?? '');
    final phoneController = TextEditingController(text: _orgData!['phone'] ?? _orgData!['phoneNumber'] ?? '');
    final addressController = TextEditingController(text: _orgData!['address'] ?? '');
    final cityController = TextEditingController(text: _orgData!['city'] ?? '');
    final stateController = TextEditingController(text: _orgData!['state'] ?? '');
    final pincodeController = TextEditingController(text: _orgData!['pincode']?.toString() ?? '');
    
    const List<String> orgTypes = ['Hospital', 'Blood Bank', 'NGO', 'Medical College'];
    String? selectedOrgType = _orgData!['organizationType'];
    if (selectedOrgType != null && !orgTypes.contains(selectedOrgType)) {
      selectedOrgType = null; // Reset if not in list to avoid crash
    }

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (builderContext, setStateDialog) {
          return AlertDialog(
            title: const Text('Edit Profile'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: orgNameController,
                      decoration: const InputDecoration(
                        labelText: 'Organization Name',
                        prefixIcon: Icon(Icons.apartment),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedOrgType,
                      decoration: const InputDecoration(
                        labelText: 'Organization Type',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: orgTypes.map((String type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setStateDialog(() {
                          selectedOrgType = newValue;
                        });
                      },
                      validator: (value) => value == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: licenseNoController,
                      decoration: const InputDecoration(
                        labelText: 'License Number',
                        prefixIcon: Icon(Icons.badge),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: contactPersonController,
                      decoration: const InputDecoration(
                        labelText: 'Contact Person',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: 'Address',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: cityController,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: stateController,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        prefixIcon: Icon(Icons.map),
                      ),
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: pincodeController,
                      decoration: const InputDecoration(
                        labelText: 'Pincode',
                        prefixIcon: Icon(Icons.pin_drop),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final updateData = {
                      'orgName': orgNameController.text.trim(),
                      'organizationType': selectedOrgType,
                      'licenseNo': licenseNoController.text.trim(),
                      'contactPerson': contactPersonController.text.trim(),
                      'email': emailController.text.trim(),
                      'phone': phoneController.text.trim(),
                      'address': addressController.text.trim(),
                      'city': cityController.text.trim(),
                      'state': stateController.text.trim(),
                      'pincode': int.tryParse(pincodeController.text.trim()) ?? 0,
                    };
                    Navigator.pop(dialogContext, updateData);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save'),
              ),
            ],
          );
        }
      ),
    );

    if (result != null) {
      try {
        setState(() => _isLoading = true);
        
        // Use AuthProvider to update organization profile
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final success = await authProvider.updateOrganizationProfile(result);
        
        if (mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: AppColors.success,
            ),
          );
          // Reload the profile from the API to ensure fresh data
          await _loadOrganizationProfile();
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(authProvider.error ?? 'Failed to update profile'),
              backgroundColor: AppColors.error,
            ),
          );
          setState(() => _isLoading = false);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }

    orgNameController.dispose();
    licenseNoController.dispose();
    contactPersonController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Organization Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_errorMessage!),
              SizedBox(height: height * 0.02),
              ElevatedButton(
                onPressed: _loadOrganizationProfile,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_orgData == null) {
      return const Scaffold(body: Center(child: Text('No organization data available')));
    }

    final orgName = _orgData!['orgName'] ?? _orgData!['name'] ?? 'Organization';
    final orgType = _orgData!['organizationType'] ?? _orgData!['type'] ?? 'N/A';
    final licenseNo = _orgData!['licenseNo'] ?? 'N/A';
    final contactPerson = _orgData!['contactPerson'] ?? 'N/A';
    final email = _orgData!['email'] ?? 'N/A';
    final phone = _orgData!['phone'] ?? _orgData!['phoneNumber'] ?? 'N/A';
    final address = _orgData!['address'] ?? '';
    final city = _orgData!['city'] ?? '';
    final state = _orgData!['state'] ?? '';
    final pincode = _orgData!['pincode']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // Custom App Bar with Profile Header
          ProfileHeader(
            name: orgName,
            bloodType: orgType, // Using orgType as subtitle
          ),

          // Profile Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Organization Information Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Organization Information',
                        style: AppTextStyles.h3(context),
                      ),
                      TextButton.icon(
                        onPressed: _handleEditProfile,
                        icon: Icon(Icons.edit, size: width * 0.045),
                        label: Text(
                          'Edit',
                          style: TextStyle(fontSize: width * 0.035),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.015),

                  InfoCard(
                    icon: Icons.apartment,
                    label: 'Organization Name',
                    value: orgName,
                  ),

                  InfoCard(
                    icon: Icons.category,
                    label: 'Organization Type',
                    value: orgType,
                  ),

                  InfoCard(
                    icon: Icons.badge,
                    label: 'License Number',
                    value: licenseNo,
                  ),

                  InfoCard(
                    icon: Icons.person,
                    label: 'Contact Person',
                    value: contactPerson,
                  ),

                  SizedBox(height: height * 0.025),

                  // Contact Information Section
                  Text(
                    'Contact Information',
                    style: AppTextStyles.h3(context),
                  ),
                  SizedBox(height: height * 0.015),

                  InfoCard(
                    icon: Icons.email,
                    label: 'Email',
                    value: email,
                  ),

                  InfoCard(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: phone,
                  ),

                  SizedBox(height: height * 0.025),

                  // Address Information Section
                  Text(
                    'Address',
                    style: AppTextStyles.h3(context),
                  ),
                  SizedBox(height: height * 0.015),

                  InfoCard(
                    icon: Icons.location_on,
                    label: 'Address',
                    value: address,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: InfoCard(
                          icon: Icons.location_city,
                          label: 'City',
                          value: city,
                        ),
                      ),
                      SizedBox(width: width * 0.03),
                      Expanded(
                        child: InfoCard(
                          icon: Icons.map,
                          label: 'State',
                          value: state,
                        ),
                      ),
                    ],
                  ),

                  InfoCard(
                    icon: Icons.pin_drop,
                    label: 'Pincode',
                    value: pincode,
                  ),

                  SizedBox(height: height * 0.03),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        CustomDialogs.showLogoutDialog(
                          context,
                          onLogout: authProvider.logout,
                        );
                      },
                      icon: Icon(Icons.logout, size: width * 0.05),
                      label: Text(
                        'Logout',
                        style: TextStyle(fontSize: width * 0.04),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: EdgeInsets.symmetric(vertical: height * 0.018),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(width * 0.03),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
