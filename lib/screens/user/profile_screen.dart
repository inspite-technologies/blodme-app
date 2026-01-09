import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_styles.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/info_card.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/custom_dialogs.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;
          
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return CustomScrollView(
            slivers: [
              // Custom App Bar with Profile Header
              ProfileHeader(
                name: user.name,
                bloodType: user.bloodType,
              ),

              // Profile Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(width * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats Cards
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.favorite,
                              label: 'Donations',
                              value: '${user.totalDonations}',
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: width * 0.03),
                          Expanded(
                            child: StatCard(
                              icon: Icons.calendar_today,
                              label: 'Last Donation',
                              value: user.lastDonationText ?? (user.lastDonationDate != null
                                  ? '${DateTime.now().difference(user.lastDonationDate!).inDays}d ago'
                                  : 'Never'),
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: height * 0.025),

                      // Personal Information Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Personal Information',
                            style: AppTextStyles.h3(context),
                          ),
                          TextButton.icon(
                            onPressed: () => _showEditProfileDialog(context, authProvider),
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
                        icon: Icons.person,
                        label: 'Full Name',
                        value: user.name,
                      ),

                      InfoCard(
                        icon: Icons.email,
                        label: 'Email',
                        value: user.email,
                      ),

                      InfoCard(
                        icon: Icons.phone,
                        label: 'Phone',
                        value: user.phone,
                      ),

                      InfoCard(
                        icon: Icons.bloodtype,
                        label: 'Blood Group',
                        value: user.bloodType,
                      ),

                      InfoCard(
                        icon: Icons.cake,
                        label: 'Date of Birth',
                        value: user.dateOfBirth != null
                            ? '${user.dateOfBirth!.day}/${user.dateOfBirth!.month}/${user.dateOfBirth!.year} (Age: ${user.age ?? "N/A"})'
                            : 'Not set',
                      ),

                      InfoCard(
                        icon: Icons.height,
                        label: 'Height',
                        value: user.height != null ? '${user.height} cm' : 'Not set',
                      ),

                      InfoCard(
                        icon: Icons.monitor_weight,
                        label: 'Weight',
                        value: user.weight != null ? '${user.weight} kg' : 'Not set',
                      ),

                      SizedBox(height: height * 0.015),

                      if (user.hasOrganization) ...[
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => CustomDialogs.showLeaveOrgDialog(
                              context,
                              onLeave: authProvider.leaveOrganization,
                              error: authProvider.error,
                            ),
                            icon: Icon(Icons.exit_to_app, size: width * 0.05),
                            label: Text(
                              'Leave Organization',
                              style: TextStyle(fontSize: width * 0.04),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.warning,
                              side: const BorderSide(color: AppColors.warning),
                              padding: EdgeInsets.symmetric(vertical: height * 0.018),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(width * 0.03),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.015),
                      ],

                      // Settings Section
                      SizedBox(height: height * 0.025),
                      Text(
                        'Settings & Info',
                        style: AppTextStyles.h3(context),
                      ),
                      SizedBox(height: height * 0.015),

                      // About Us
                      _buildSettingsTile(
                        context: context,
                        icon: Icons.info_outline,
                        title: 'About Us',
                        subtitle: 'Learn more about our mission',
                        onTap: () => _showAboutUsDialog(context, width, height),
                        width: width,
                        height: height,
                      ),

                      // Privacy Policy
                      _buildSettingsTile(
                        context: context,
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy terms',
                        onTap: () => _showPrivacyPolicyDialog(context, width, height),
                        width: width,
                        height: height,
                      ),

                      // Rate Us
                      _buildSettingsTile(
                        context: context,
                        icon: Icons.star_outline,
                        title: 'Rate Us',
                        subtitle: 'Share your feedback',
                        onTap: () => _showRateUsDialog(context, width, height),
                        width: width,
                        height: height,
                      ),

                      SizedBox(height: height * 0.025),

                      // Logout Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => CustomDialogs.showLogoutDialog(
                            context,
                            onLogout: authProvider.logout,
                          ),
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
          );
        },
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.user!;
    final nameController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final phoneController = TextEditingController(text: user.phone);
    final dobController = TextEditingController(
      text: user.dateOfBirth != null 
        ? '${user.dateOfBirth!.day}/${user.dateOfBirth!.month}/${user.dateOfBirth!.year}'
        : ''
    );
    final heightController = TextEditingController(text: user.height?.toString() ?? '');
    final weightController = TextEditingController(text: user.weight?.toString() ?? '');
    String selectedBloodType = user.bloodType;
    DateTime? selectedDOB = user.dateOfBirth;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedBloodType,
                  decoration: const InputDecoration(
                    labelText: 'Blood Type',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.bloodtype),
                  ),
                  items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedBloodType = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dobController,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDOB ?? DateTime(2000),
                      firstDate: DateTime(1920),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDOB = picked;
                        dobController.text = '${picked.day}/${picked.month}/${picked.year}';
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: heightController,
                  decoration: const InputDecoration(
                    labelText: 'Height (cm)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.height),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: weightController,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monitor_weight),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: authProvider.isLoading 
                  ? null 
                  : () async {
                final updateData = {
                  'name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'phoneNumber': phoneController.text.trim(),
                  'bloodType': selectedBloodType,
                  'dateOfBirth': selectedDOB?.toIso8601String(),
                  'height': heightController.text.isNotEmpty ? double.tryParse(heightController.text) : null,
                  'weight': weightController.text.isNotEmpty ? double.tryParse(weightController.text) : null,
                };

                final success = await authProvider.updateProfile(updateData);
                
                if (!dialogContext.mounted) return;
                if (success) {
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } else {
                  if (authProvider.isAuthenticated) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(authProvider.error ?? 'Failed to update profile'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: authProvider.isLoading 
                  ? const SizedBox(
                      width: 20, 
                      height: 20, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    )
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  // Settings Tile Builder
  static Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required double width,
    required double height,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: height * 0.01),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(width * 0.03),
      ),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(width * 0.025),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(width * 0.02),
          ),
          child: Icon(icon, color: AppColors.primary, size: width * 0.06),
        ),
        title: Text(
          title,
          style: AppTextStyles.body1(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.caption(context).copyWith(color: AppColors.textLight),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: width * 0.04, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  // About Us Dialog
  static void _showAboutUsDialog(BuildContext context, double width, double height) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.bloodtype, color: AppColors.primary, size: width * 0.08),
            SizedBox(width: width * 0.03),
            const Text('About BloodMe'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Saving Lives, One Donation at a Time',
                style: TextStyle(
                  fontSize: width * 0.042,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: height * 0.02),
              Text(
                'BloodMe is a revolutionary blood donation platform that connects donors with those in need. Our mission is to make blood donation accessible, efficient, and life-saving.',
                style: TextStyle(fontSize: width * 0.038),
              ),
              SizedBox(height: height * 0.02),
              Text(
                'Our Vision',
                style: TextStyle(
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: height * 0.01),
              Text(
                '• Connect donors and recipients instantly\n'
                '• Create a community of lifesavers\n'
                '• Make blood donation transparent and trustworthy\n'
                '• Save lives through technology',
                style: TextStyle(fontSize: width * 0.036),
              ),
              SizedBox(height: height * 0.02),
              Center(
                child: Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: width * 0.032,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Privacy Policy Dialog
  static void _showPrivacyPolicyDialog(BuildContext context, double width, double height) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.privacy_tip, color: AppColors.primary, size: width * 0.08),
            SizedBox(width: width * 0.03),
            const Text('Privacy Policy'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your Privacy Matters',
                style: TextStyle(
                  fontSize: width * 0.042,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: height * 0.02),
              _buildPrivacySection(
                'Data Collection',
                'We collect only essential information:\n• Name and contact details\n• Blood type and health information\n• Location (for matching donors)',
                width,
                height,
              ),
              _buildPrivacySection(
                'How We Use Your Data',
                '• To connect you with blood requests\n• To verify donations\n• To send important notifications\n• To improve our services',
                width,
                height,
              ),
              _buildPrivacySection(
                'Your Rights',
                '• View your data anytime\n• Request data deletion\n• Opt-out of notifications\n• Control your privacy settings',
                width,
                height,
              ),
              SizedBox(height: height * 0.015),
              Text(
                'We never sell your data to third parties. Your information is secure and encrypted.',
                style: TextStyle(
                  fontSize: width * 0.034,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I Understand'),
          ),
        ],
      ),
    );
  }

  static Widget _buildPrivacySection(String title, String content, double width, double height) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.015),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.04,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: height * 0.008),
          Text(
            content,
            style: TextStyle(fontSize: width * 0.036),
          ),
        ],
      ),
    );
  }

  // Rate Us Dialog
  static void _showRateUsDialog(BuildContext context, double width, double height) {
    int rating = 0;
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.star, color: Colors.amber, size: width * 0.08),
              SizedBox(width: width * 0.03),
              const Text('Rate Our App'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'How would you rate your experience?',
                  style: TextStyle(fontSize: width * 0.04),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: height * 0.02),
                // Star Rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: width * 0.1,
                      ),
                      onPressed: () {
                        setState(() => rating = index + 1);
                      },
                    );
                  }),
                ),
                SizedBox(height: height * 0.02),
                TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Share your feedback (optional)',
                    hintStyle: TextStyle(fontSize: width * 0.035),
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: height * 0.015),
                Text(
                  'Your feedback helps us improve!',
                  style: TextStyle(
                    fontSize: width * 0.032,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
            ElevatedButton(
              onPressed: rating > 0
                  ? () {
                      // Here you would send the rating to your backend
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: const [
                              Icon(Icons.check_circle, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Thank you for your feedback!'),
                            ],
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
