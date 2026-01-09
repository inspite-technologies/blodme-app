import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../utils/app_styles.dart';

class OrgDonorsListScreen extends StatefulWidget {
  const OrgDonorsListScreen({super.key});

  @override
  State<OrgDonorsListScreen> createState() => _OrgDonorsListScreenState();
}

class _OrgDonorsListScreenState extends State<OrgDonorsListScreen> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _donors = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDonors();
  }

  Future<void> _fetchDonors() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final donors = await _apiService.getOrganizationDonors();
      setState(() {
        _donors = donors;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteDonor(String userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Donor'),
        content: const Text('Are you sure you want to delete this donor? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _apiService.deleteOrganizationDonor(userId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donor deleted successfully'), backgroundColor: Colors.green),
      );
      _fetchDonors();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _editDonor(Map<String, dynamic> donor) async {
    print('OrgDonorsListScreen: Edit donor called for ${donor['_id'] ?? donor['id']}');
    final nameController = TextEditingController(text: donor['name'] ?? '');
    final emailController = TextEditingController(text: donor['email'] ?? '');
    final phoneController = TextEditingController(text: donor['phoneNumber'] ?? '');
    final heightController = TextEditingController(text: donor['height']?.toString() ?? '');
    final weightController = TextEditingController(text: donor['weight']?.toString() ?? '');

    String? selectedBloodGroup = donor['bloodType'];
    String? selectedGender = donor['gender'];

    final formKey = GlobalKey<FormState>();
    final List<String> bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
    final List<String> genderOptions = ['Male', 'Female', 'Other'];

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Edit Donor'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person)),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone)),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedBloodGroup,
                      decoration: const InputDecoration(labelText: 'Blood Group', prefixIcon: Icon(Icons.bloodtype)),
                      items: bloodGroups.map((bg) => DropdownMenuItem(value: bg, child: Text(bg))).toList(),
                      onChanged: (v) => setStateDialog(() => selectedBloodGroup = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedGender,
                      decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.wc)),
                      items: genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                      onChanged: (v) => setStateDialog(() => selectedGender = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: heightController,
                            decoration: const InputDecoration(labelText: 'Height (cm)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: weightController,
                            decoration: const InputDecoration(labelText: 'Weight (kg)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    try {
                      final updates = {
                        'name': nameController.text.trim(),
                        'email': emailController.text.trim(),
                        'phoneNumber': phoneController.text.trim(),
                        'bloodType': selectedBloodGroup,
                        'gender': selectedGender,
                        'height': double.tryParse(heightController.text),
                        'weight': double.tryParse(weightController.text),
                      };

                      updates.removeWhere((key, value) => value == null);

                      Navigator.pop(context);
                      await _apiService.updateOrganizationDonor(donor['_id'] ?? donor['id'], updates);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Donor updated successfully'), backgroundColor: Colors.green),
                        );
                        _fetchDonors();
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString().replaceAll('Exception: ', '')}'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Donors List'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchDonors,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _donors.isEmpty
                  ? const Center(child: Text('No donors found'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _donors.length,
                      itemBuilder: (context, index) {
                        final donor = _donors[index];
                        return Card(
                          color: AppColors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header with name and action buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        donor['name'] ?? 'Unknown',
                                        style: AppTextStyles.h3(context),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          Future.delayed(
                                            const Duration(seconds: 0),
                                            () => _editDonor(donor),
                                          );
                                        } else if (value == 'delete') {
                                          _deleteDonor(donor['_id'] ?? donor['id']);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, size: 18),
                                              SizedBox(width: 12),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete, size: 18, color: Colors.red),
                                              SizedBox(width: 12),
                                              Text('Delete', style: TextStyle(color: Colors.red)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Donor details
                                _buildInfoItem(Icons.email, donor['email'] ?? 'N/A'),
                                const SizedBox(height: 6),
                                _buildInfoItem(Icons.phone, donor['phoneNumber'] ?? 'N/A'),
                                const SizedBox(height: 6),
                                _buildInfoItem(Icons.bloodtype, donor['bloodType'] ?? 'N/A'),
                                const SizedBox(height: 6),
                                if (donor['gender'] != null) ...[
                                  _buildInfoItem(Icons.wc, donor['gender'] ?? 'N/A'),
                                  const SizedBox(height: 6),
                                ],
                                if (donor['height'] != null && donor['weight'] != null) ...[
                                  _buildInfoItem(Icons.straighten, '${donor['height']} cm'),
                                  const SizedBox(height: 6),
                                  _buildInfoItem(Icons.scale, '${donor['weight']} kg'),
                                  const SizedBox(height: 6),
                                ],
                                _buildInfoItem(Icons.calendar_month, _formatDate(donor['createdAt'])),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textLight),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, y').format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
