import 'package:bloodme/widgets/custom_button.dart';
import 'package:bloodme/widgets/custom_textfield.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../route/app_routers.dart';
import '../../utils/app_styles.dart';

class OrganizationRegisterScreen extends StatefulWidget {
  const OrganizationRegisterScreen({super.key});

  @override
  State<OrganizationRegisterScreen> createState() => _OrganizationRegisterScreenState();
}

class _OrganizationRegisterScreenState extends State<OrganizationRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _orgNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _regIdController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final List<String> _orgTypes = const ['Hospital', 'Blood Bank', 'NGO', 'Medical College'];
  String? _selectedOrgType;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _orgNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _regIdController.dispose();
    _contactNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final userData = {
      'orgName': _orgNameController.text.trim(),
      'organizationType': _selectedOrgType,
      'licenseNo': _regIdController.text.trim(),
      'contactPerson': _contactNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': int.tryParse(_pincodeController.text.trim()) ?? 0,
      'password': _passwordController.text,
    };

    final success = await authProvider.registerOrganization(userData);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Theme.of(context).colorScheme.onPrimary),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Organization registered successfully! Please login to continue.',
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      Navigator.pushReplacementNamed(
        context, 
        loginRoute,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onError),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  authProvider.error ?? 'Registration failed. Please try again.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Theme.of(context).colorScheme.onError),
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isMediumScreen = size.width >= 360 && size.width < 600;
    final isLargeScreen = size.width >= 600;

    // Responsive padding
    final horizontalPadding = isSmallScreen ? 16.0 : (isMediumScreen ? 24.0 : 32.0);
    final verticalSpacing = isSmallScreen ? 12.0 : 16.0;
    final sectionSpacing = isSmallScreen ? 20.0 : (isMediumScreen ? 28.0 : 32.0);
    final logoSize = isSmallScreen ? 50.0 : (isMediumScreen ? 60.0 : 70.0);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isLargeScreen ? 600 : double.infinity,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16.0,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo and Title
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.apartment_outlined,
                          size: logoSize,
                          color: AppColors.white,
                        ),
                      ),
                    ),

                    SizedBox(height: isSmallScreen ? 16 : 24),

                    Text(
                      'Organization Registration',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1(context).copyWith(
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Create your organization account',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body2(context),
                    ),

                    SizedBox(height: sectionSpacing),

                    BloodMeTextField(
                      label: 'Organization Name',
                      hint: 'Enter organization name',
                      prefixIcon: Icons.apartment_outlined,
                      controller: _orgNameController,
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter organization name';
                        }
                        if (value.length < 3) {
                          return 'Name must be at least 3 characters';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.hintColor.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedOrgType,
                          hint: Text(
                            'Select organization type',
                            style: textTheme.bodyMedium?.copyWith(
                              color: theme.hintColor,
                              fontSize: isSmallScreen ? 13 : 15,
                            ),
                          ),
                          isExpanded: true,
                          icon: Icon(Icons.arrow_drop_down, color: theme.hintColor),
                          dropdownColor: theme.cardColor,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: isSmallScreen ? 13 : 15,
                          ),
                          items: _orgTypes.map((String type) {
                            return DropdownMenuItem<String>(
                              value: type,
                              child: Text(
                                type,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: isSmallScreen ? 13 : 15,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedOrgType = newValue;
                              });
                            }
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Registration/License Number',
                      hint: 'Enter registration number',
                      prefixIcon: Icons.badge_outlined,
                      controller: _regIdController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter registration number';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Contact Person Name',
                      hint: 'Enter contact person name',
                      prefixIcon: Icons.person_outline,
                      controller: _contactNameController,
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter contact person name';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Email',
                      hint: 'Enter organization email',
                      prefixIcon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter email';
                        }
                        if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Phone Number',
                      hint: 'Enter contact number',
                      prefixIcon: Icons.phone_outlined,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        if (value.length < 10) {
                          return 'Please enter a valid phone number';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Address',
                      hint: 'Enter complete address',
                      prefixIcon: Icons.location_on_outlined,
                      controller: _addressController,
                      keyboardType: TextInputType.streetAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter address';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    isSmallScreen
                        ? Column(
                            children: [
                              BloodMeTextField(
                                label: 'City',
                                hint: 'Enter city',
                                prefixIcon: Icons.location_city_outlined,
                                controller: _cityController,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Required';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: verticalSpacing),
                              BloodMeTextField(
                                label: 'State',
                                hint: 'Enter state',
                                prefixIcon: Icons.map_outlined,
                                controller: _stateController,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Required';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: BloodMeTextField(
                                  label: 'City',
                                  hint: 'Enter city',
                                  prefixIcon: Icons.location_city_outlined,
                                  controller: _cityController,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: BloodMeTextField(
                                  label: 'State',
                                  hint: 'Enter state',
                                  prefixIcon: Icons.map_outlined,
                                  controller: _stateController,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Pincode',
                      hint: 'Enter pincode',
                      prefixIcon: Icons.local_post_office_outlined,
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter pincode';
                        }
                        if (!RegExp(r'^\d{4,10}$').hasMatch(value)) {
                          return 'Enter a valid pincode';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Password',
                      hint: 'Create a password',
                      prefixIcon: Icons.lock_outlined,
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: verticalSpacing),

                    BloodMeTextField(
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outlined,
                      controller: _confirmPasswordController,
                      obscureText: !_isConfirmPasswordVisible,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isConfirmPasswordVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: sectionSpacing),

                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        return BloodMeButton(
                          text: 'Register Organization',
                          onPressed: _handleRegister,
                          isLoading: authProvider.isLoading,
                        );
                      },
                    ),

                    SizedBox(height: isSmallScreen ? 20 : 24),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Register as person instead? ',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isSmallScreen ? 13 : 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacementNamed(context, registerPersonRoute);
                          },
                          child: Text(
                            'Click Here',
                            style: AppTextStyles.button(context).copyWith(
                              color: AppColors.primary,
                              fontSize: isSmallScreen ? 13 : 14,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: isSmallScreen ? 16 : 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}