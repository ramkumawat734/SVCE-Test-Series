// screens/profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../provider/auth_provider.dart';
import '../provider/UserData.dart';
import '../widgets/custom_loading_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _enrollmentController = TextEditingController();
  String? _selectedBranch;
  String? _selectedYear;
  bool _isEditing = false;
  bool _isLoading = true;
  File? _selectedImage;
  String? _avatarUrl;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<String> _branches = [
    'Computer Science (CSE)',
    'Electronics (ECE)',
    'Mechanical (ME)',
    'Civil (CE)',
    'Electrical (EE)',
    'Information Technology (IT)',
    'Chemical (CH)',
  ];

  final List<String> _years = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year'
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _enrollmentController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    Map<String, dynamic>? profileData;

    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      profileData = await UserData.getUserData();
    } else {
      profileData = await authProvider.getUserProfile();
    }

    if (mounted && profileData != null) {
      setState(() {
        _nameController.text =
            profileData!['name'] ?? profileData['full_name'] ?? '';
        _emailController.text = profileData['email'] ?? '';
        _enrollmentController.text =
            profileData['enrollmentNumber'] ?? profileData['enrollment_number'] ?? '';
        _selectedBranch = _branches.contains(profileData['branch'])
            ? profileData['branch']
            : _branches[0];
        _selectedYear = _years.contains(profileData['year'])
            ? profileData['year']
            : _years[0];
        _avatarUrl = profileData['avatarUrl'] ?? profileData['avatar_url'];
      });

      // Pre-cache image for faster loading next time
      if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
        _precacheImage(_avatarUrl!);
      }
    }

    setState(() => _isLoading = false);
  }

  void _precacheImage(String imageUrl) {
    try {
      precacheImage(NetworkImage(imageUrl), context);
    } catch (e) {
      print('Image precaching error: $e');
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() => _selectedImage = File(pickedImage.path));
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    String? newAvatarUrl = _avatarUrl;
    if (_selectedImage != null) {
      newAvatarUrl = await authProvider.uploadImage(_selectedImage!);
    }

    final result = await authProvider.updateProfile({
      'full_name': _nameController.text,
      'email': _emailController.text,
      'enrollment_number': _enrollmentController.text,
      'branch': _selectedBranch,
      'year': _selectedYear,
      'avatar_url': newAvatarUrl,
    });

    await UserData.saveUserData(
      name: _nameController.text,
      email: _emailController.text,
      enrollmentNumber: _enrollmentController.text,
      branch: _selectedBranch!,
      year: _selectedYear!,
      avatarUrl: newAvatarUrl,
    );

    if (mounted) {
      setState(() {
        _avatarUrl = newAvatarUrl;
        _isEditing = false;
        _selectedImage = null;
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Profile updated successfully',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.blue[700],
        actions: [
          if (!_isEditing) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final authProvider =
                Provider.of<AuthProvider>(context, listen: false);
                await authProvider.signOut();
                SystemNavigator.pop();
              },
            ),
          ],
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() => _isEditing = false);
                _loadProfileData();
              },
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const CustomLoadingWidget(message: 'Loading...')
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 120,
                          height: 120,
                          child: _selectedImage != null
                              ? Image.file(
                            _selectedImage!,
                            fit: BoxFit.cover,
                          )
                              : _avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? CachedNetworkImage(
                            imageUrl: _avatarUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.blue[700],
                              child: const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                          )
                              : Container(
                            color: Colors.blue[700],
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (_isEditing)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue[700],
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt,
                                color: Colors.white, size: 20),
                            onPressed: _pickImage,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                      _nameController, 'Full Name', Icons.person, _isEditing),
                  const SizedBox(height: 12),
                  _buildTextField(
                      _emailController, 'Email', Icons.email, false),
                  const SizedBox(height: 12),
                  _buildTextField(_enrollmentController,
                      'Enrollment Number', Icons.numbers, _isEditing),
                  const SizedBox(height: 12),
                  _buildDropdown('Branch', _selectedBranch, _branches,
                          (val) => _selectedBranch = val),
                  const SizedBox(height: 12),
                  _buildDropdown('Year', _selectedYear, _years,
                          (val) => _selectedYear = val),
                  const SizedBox(height: 24),
                  if (_isEditing)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Save Changes',
                            style: TextStyle(fontSize: 16)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon, bool enabled) {
    return TextFormField(
      controller: controller,
      readOnly: !enabled,
      validator: (value) =>
      value == null || value.isEmpty ? 'Enter $label' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue[700]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.8),
      ),
    );
  }

  Widget _buildDropdown(
      String label, String? value, List<String> items, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(Icons.school, color: Colors.blue[700]),
        filled: true,
        fillColor: Colors.white.withOpacity(0.8),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: _isEditing ? onChanged : null,
      validator:
      _isEditing ? (val) => val == null ? 'Select $label' : null : null,
    );
  }
}

















// screens/profile_screen.dart
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:provider/provider.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import '../provider/auth_provider.dart';
// import '../provider/UserData.dart';
// import '../widgets/custom_loading_widget.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _enrollmentController = TextEditingController();
//   String? _selectedBranch;
//   String? _selectedYear;
//   bool _isEditing = false;
//   bool _isLoading = true;
//   File? _selectedImage;
//   String? _avatarUrl;
//
//   late AnimationController _fadeController;
//   late Animation<double> _fadeAnimation;
//
//   final List<String> _branches = [
//     'Computer Science (CSE)',
//     'Electronics (ECE)',
//     'Mechanical (ME)',
//     'Civil (CE)',
//     'Electrical (EE)',
//     'Information Technology (IT)',
//     'Chemical (CH)',
//   ];
//
//   final List<String> _years = [
//     'First Year',
//     'Second Year',
//     'Third Year',
//     'Fourth Year'
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _fadeController = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 300));
//     _fadeAnimation =
//         CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
//     _fadeController.forward();
//     _loadProfileData();
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _enrollmentController.dispose();
//     _fadeController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadProfileData() async {
//     setState(() => _isLoading = true);
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     Map<String, dynamic>? profileData;
//
//     final connectivityResult = await Connectivity().checkConnectivity();
//     if (connectivityResult == ConnectivityResult.none) {
//       profileData = await UserData.getUserData();
//     } else {
//       profileData = await authProvider.getUserProfile();
//     }
//
//     if (mounted && profileData != null) {
//       setState(() {
//         _nameController.text =
//             profileData!['name'] ?? profileData['full_name'] ?? '';
//         _emailController.text = profileData['email'] ?? '';
//         _enrollmentController.text =
//             profileData['enrollmentNumber'] ?? profileData['enrollment_number'] ?? '';
//
//         _selectedBranch = _branches.contains(profileData['branch'])
//             ? profileData['branch']
//             : _branches[0];
//
//         _selectedYear = _years.contains(profileData['year'])
//             ? profileData['year']
//             : _years[0];
//
//         _avatarUrl = profileData['avatarUrl'] ?? profileData['avatar_url'];
//       });
//     }
//
//     setState(() => _isLoading = false);
//   }
//
//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final pickedImage = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedImage != null) {
//       setState(() => _selectedImage = File(pickedImage.path));
//     }
//   }
//
//   Future<void> _updateProfile() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     String? newAvatarUrl = _avatarUrl;
//     if (_selectedImage != null) {
//       newAvatarUrl = await authProvider.uploadImage(_selectedImage!);
//     }
//
//     final result = await authProvider.updateProfile({
//       'full_name': _nameController.text,
//       'email': _emailController.text,
//       'enrollment_number': _enrollmentController.text,
//       'branch': _selectedBranch,
//       'year': _selectedYear,
//       'avatar_url': newAvatarUrl,
//     });
//
//     // Save locally
//     await UserData.saveUserData(
//       name: _nameController.text,
//       email: _emailController.text,
//       enrollmentNumber: _enrollmentController.text,
//       branch: _selectedBranch!,
//       year: _selectedYear!,
//       avatarUrl: newAvatarUrl,
//     );
//
//     if (mounted) {
//       setState(() {
//         _avatarUrl = newAvatarUrl;
//         _isEditing = false; // ✅ Edit mode close after saving
//         _selectedImage = null;
//       });
//     }
//
//     // Show success snackbar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: const Text(
//           'Profile updated successfully',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Colors.green[600],
//         behavior: SnackBarBehavior.floating,
//         margin: const EdgeInsets.all(12),
//         duration: const Duration(seconds: 2),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//
//     setState(() => _isLoading = false);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text('Profile'),
//         backgroundColor: Colors.blue[700],
//         actions: [
//           if (!_isEditing) ...[
//             IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: () => setState(() => _isEditing = true),
//             ),
//             IconButton(
//               icon: const Icon(Icons.logout),
//               onPressed: () async {
//                 final authProvider =
//                 Provider.of<AuthProvider>(context, listen: false);
//                 await authProvider.signOut(); // Firebase / Auth sign out
//                 SystemNavigator.pop(); // App close
//               },
//             ),
//           ],
//           if (_isEditing)
//             IconButton(
//               icon: const Icon(Icons.close),
//               onPressed: () {
//                 setState(() => _isEditing = false);
//                 _loadProfileData();
//               },
//             ),
//         ],
//       ),
//       body: SafeArea(
//         child: _isLoading
//             ? const CustomLoadingWidget(message: 'Loading...')
//             : SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   Stack(
//                     alignment: Alignment.bottomRight,
//                     children: [
//                       ClipOval(
//                         child: SizedBox(
//                           width: 120,
//                           height: 120,
//                           child: _selectedImage != null
//                               ? Image.file(_selectedImage!,
//                               fit: BoxFit.cover)
//                               : CachedNetworkImage(
//                             imageUrl: _avatarUrl ?? '',
//                             placeholder: (context, url) =>
//                                 Container(
//                                     color: Colors.blue[700],
//                                     child: const Icon(Icons.person,
//                                         size: 60,
//                                         color: Colors.white)),
//                             errorWidget: (context, url, error) =>
//                                 Container(
//                                     color: Colors.blue[700],
//                                     child: const Icon(Icons.person,
//                                         size: 60,
//                                         color: Colors.white)),
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                       if (_isEditing)
//                         IconButton(
//                           icon: const Icon(Icons.camera_alt,
//                               color: Colors.white),
//                           onPressed: _pickImage,
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   _buildTextField(
//                       _nameController, 'Full Name', Icons.person, _isEditing),
//                   const SizedBox(height: 12),
//                   _buildTextField(_emailController, 'Email', Icons.email,
//                       false), // ❌ Always uneditable
//                   const SizedBox(height: 12),
//                   _buildTextField(_enrollmentController,
//                       'Enrollment Number', Icons.numbers, _isEditing),
//                   const SizedBox(height: 12),
//                   _buildDropdown('Branch', _selectedBranch, _branches,
//                           (val) => _selectedBranch = val),
//                   const SizedBox(height: 12),
//                   _buildDropdown('Year', _selectedYear, _years,
//                           (val) => _selectedYear = val),
//                   const SizedBox(height: 24),
//                   if (_isEditing)
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: _updateProfile,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue[700],
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12)),
//                         ),
//                         child: const Text('Save Changes',
//                             style: TextStyle(fontSize: 16)),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(TextEditingController controller, String label,
//       IconData icon, bool enabled) {
//     return TextFormField(
//       controller: controller,
//       readOnly: !enabled, // ❌ Email field में हम ऊपर से false भेज रहे हैं
//       validator: (value) =>
//       value == null || value.isEmpty ? 'Enter $label' : null,
//       decoration: InputDecoration(
//         labelText: label,
//         prefixIcon: Icon(icon, color: Colors.blue[700]),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.8),
//       ),
//     );
//   }
//
//   Widget _buildDropdown(String label, String? value, List<String> items,
//       ValueChanged<String?> onChanged) {
//     return DropdownButtonFormField<String>(
//       value: value,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         prefixIcon: Icon(Icons.school, color: Colors.blue[700]),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.8),
//       ),
//       items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//       onChanged: _isEditing ? onChanged : null,
//       validator:
//       _isEditing ? (val) => val == null ? 'Select $label' : null : null,
//     );
//   }
// }










// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/widgets/custom_loading_widget.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _enrollmentController = TextEditingController();
//   String? _selectedBranch;
//   String? _selectedYear;
//   bool _isEditing = false;
//   bool _isLoading = true;
//   late AnimationController _fadeController;
//   late Animation<double> _fadeAnimation;
//
//   // List of engineering branches
//   final List<String> _branches = [
//     'Computer Science (CSE)',
//     'Electronics (ECE)',
//     'Mechanical (ME)',
//     'Civil (CE)',
//     'Electrical (EE)',
//     'Information Technology (IT)',
//     'Chemical (CH)',
//   ];
//
//   // List of years
//   final List<String> _years = ['First Year', 'Second Year', 'Third Year', 'Fourth Year'];
//
//   @override
//   void initState() {
//     super.initState();
//     _fadeController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
//     _fadeController.forward();
//     _loadProfileData();
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _enrollmentController.dispose();
//     _fadeController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _loadProfileData() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     try {
//       final profile = await authProvider.getUserProfile();
//       if (profile != null) {
//         setState(() {
//           _nameController.text = profile['full_name'] ?? '';
//           _emailController.text = profile['email'] ?? '';
//           _enrollmentController.text = profile['enrollment_number'] ?? '';
//           _selectedBranch = profile['branch'] ?? _branches[0]; // Default to first branch
//           _selectedYear = profile['year'] ?? _years[0]; // Default to first year
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         _showSnackBar('Error loading profile: $e');
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _updateProfile() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     try {
//       final error = await authProvider.updateProfile({
//         'full_name': _nameController.text,
//         'email': _emailController.text,
//         'enrollment_number': _enrollmentController.text,
//         'branch': _selectedBranch,
//         'year': _selectedYear,
//       });
//
//       if (error != null) {
//         _showSnackBar('Error updating profile: $error');
//       } else {
//         _showSnackBar('Profile updated successfully');
//         setState(() {
//           _isEditing = false;
//         });
//       }
//     } catch (e) {
//       _showSnackBar('Error updating profile: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   void _showSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message, style: const TextStyle(color: Colors.white)),
//         backgroundColor: Colors.grey[800]!.withOpacity(0.9),
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         margin: const EdgeInsets.all(10),
//         duration: const Duration(seconds: 2),
//         dismissDirection: DismissDirection.horizontal,
//         elevation: 6,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context);
//     final userMetadata = authProvider.userMetadata;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text('Profile', style: TextStyle(color: Colors.white)),
//         backgroundColor: Colors.blue[700],
//         actions: [
//           if (!_isEditing)
//             IconButton(
//               icon: const Icon(Icons.edit, color: Colors.white),
//               onPressed: () {
//                 setState(() {
//                   _isEditing = true;
//                 });
//               },
//             ),
//           if (_isEditing)
//             IconButton(
//               icon: const Icon(Icons.close, color: Colors.white),
//               onPressed: () {
//                 setState(() {
//                   _isEditing = false;
//                 });
//                 _loadProfileData();
//               },
//             ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFBBDEFB), Color(0xFFFFFFFF)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: SafeArea(
//           child: _isLoading
//               ? const CustomLoadingWidget(message: 'Loading Profile...')
//               : SingleChildScrollView(
//             padding: const EdgeInsets.all(20.0),
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     Stack(
//                       alignment: Alignment.bottomRight,
//                       children: [
//                         CircleAvatar(
//                           radius: 60,
//                           backgroundColor: Colors.blue[700],
//                           child: const Icon(
//                             Icons.person,
//                             size: 60,
//                             color: Colors.white,
//                           ),
//                         ),
//                         if (_isEditing)
//                           IconButton(
//                             icon: const Icon(Icons.camera_alt, color: Colors.white),
//                             onPressed: () {
//                               // Add image picker logic here
//                             },
//                           ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     Container(
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [Color(0xFFFFFFFF), Color(0xFFBBDEFB)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.grey.withOpacity(0.1),
//                             blurRadius: 8,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: Column(
//                           children: [
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildTextField(
//                                       _nameController, 'Full Name', Icons.person, _isEditing,
//                                           (value) => value!.isEmpty ? 'Enter name' : null),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildTextField(
//                                       _emailController, 'Email', Icons.email, _isEditing,
//                                           (value) => value!.isEmpty ? 'Enter email' : null),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildTextField(
//                                       _enrollmentController, 'Enrollment Number', Icons.numbers,
//                                       _isEditing, (value) => value!.isEmpty ? 'Enter enrollment' : null),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: DropdownButtonFormField<String>(
//                                     value: _selectedBranch,
//                                     decoration: InputDecoration(
//                                       labelText: 'Branch',
//                                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                       prefixIcon: Icon(Icons.school, color: Colors.blue[700]),
//                                       filled: true,
//                                       fillColor: Colors.white.withOpacity(0.8),
//                                     ),
//                                     items: _branches.map((branch) {
//                                       return DropdownMenuItem<String>(
//                                         value: branch,
//                                         child: Text(branch),
//                                       );
//                                     }).toList(),
//                                     onChanged: _isEditing
//                                         ? (value) {
//                                       setState(() {
//                                         _selectedBranch = value;
//                                       });
//                                     }
//                                         : null,
//                                     validator: _isEditing
//                                         ? (value) => value == null ? 'Select a branch' : null
//                                         : null,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: DropdownButtonFormField<String>(
//                                     value: _selectedYear,
//                                     decoration: InputDecoration(
//                                       labelText: 'Year',
//                                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                       prefixIcon: Icon(Icons.calendar_today, color: Colors.blue[700]),
//                                       filled: true,
//                                       fillColor: Colors.white.withOpacity(0.8),
//                                     ),
//                                     items: _years.map((year) {
//                                       return DropdownMenuItem<String>(
//                                         value: year,
//                                         child: Text(year),
//                                       );
//                                     }).toList(),
//                                     onChanged: _isEditing
//                                         ? (value) {
//                                       setState(() {
//                                         _selectedYear = value;
//                                       });
//                                     }
//                                         : null,
//                                     validator: _isEditing
//                                         ? (value) => value == null ? 'Select a year' : null
//                                         : null,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     if (_isEditing)
//                       SizedBox(
//                         width: double.infinity,
//                         height: 50,
//                         child: ElevatedButton(
//                           onPressed: _updateProfile,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue[700],
//                             foregroundColor: Colors.white,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                           ),
//                           child: const Text('Save Changes', style: TextStyle(fontSize: 16)),
//                         ),
//                       ),
//                     const SizedBox(height: 16),
//                     SizedBox(
//                       width: double.infinity,
//                       child: OutlinedButton(
//                         onPressed: () async {
//                           await authProvider.signOut();
//                           SystemNavigator.pop();
//                         },
//                         style: OutlinedButton.styleFrom(
//                           side: BorderSide(color: Colors.blue[700]!),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         ),
//                         child: const Text('Sign Out', style: TextStyle(color: Colors.blue)),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool enabled,
//       String? Function(String?) validator) {
//     return TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         prefixIcon: Icon(icon, color: Colors.blue[700]),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.8),
//       ),
//       readOnly: !enabled,
//       validator: validator,
//     );
//   }
// }














// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/widgets/custom_loading_widget.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _enrollmentController = TextEditingController();
//   bool _isEditing = false;
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProfileData();
//   }
//
//   Future<void> _loadProfileData() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     try {
//       final profile = await authProvider.getUserProfile();
//       if (profile != null) {
//         _nameController.text = profile['full_name'] ?? '';
//         _emailController.text = profile['email'] ?? '';
//         _enrollmentController.text = profile['enrollment_number'] ?? '';
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error loading profile: $e')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _updateProfile() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//
//     try {
//       final error = await authProvider.updateProfile({
//         'full_name': _nameController.text,
//         'enrollment_number': _enrollmentController.text,
//       });
//
//       if (error != null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error updating profile: $error')),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Profile updated successfully')),
//         );
//         setState(() {
//           _isEditing = false;
//         });
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error updating profile: $e')),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context);
//     final userMetadata = authProvider.userMetadata;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Profile'),
//         actions: [
//           if (!_isEditing)
//             IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: () {
//                 setState(() {
//                   _isEditing = true;
//                 });
//               },
//             ),
//           if (_isEditing)
//             IconButton(
//               icon: const Icon(Icons.close),
//               onPressed: () {
//                 setState(() {
//                   _isEditing = false;
//                 });
//                 _loadProfileData(); // Reset changes
//               },
//             ),
//         ],
//       ),
//       body: _isLoading
//           ? const CustomLoadingWidget(message: 'Loading Test Series...')
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               const CircleAvatar(
//                 radius: 50,
//                 backgroundColor: Colors.blue,
//                 child: Icon(
//                   Icons.person,
//                   size: 50,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               TextFormField(
//                 controller: _nameController,
//                 decoration: const InputDecoration(
//                   labelText: 'Full Name',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.person),
//                 ),
//                 readOnly: !_isEditing,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter your name';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   labelText: 'Email',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.email),
//                 ),
//                 readOnly: true, // Email shouldn't be editable
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _enrollmentController,
//                 decoration: const InputDecoration(
//                   labelText: 'Enrollment Number',
//                   border: OutlineInputBorder(),
//                   prefixIcon: Icon(Icons.numbers),
//                 ),
//                 readOnly: !_isEditing,
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter enrollment number';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   const Icon(Icons.school, color: Colors.grey),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Text(
//                       userMetadata['branch'] ?? 'Not set',
//                       style: const TextStyle(fontSize: 16),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   const Icon(Icons.calendar_today, color: Colors.grey),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Text(
//                       userMetadata['year'] ?? 'Not set',
//                       style: const TextStyle(fontSize: 16),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               if (_isEditing)
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: _updateProfile,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       foregroundColor: Colors.white,
//                     ),
//                     child: const Text('Save Changes'),
//                   ),
//                 ),
//               const SizedBox(height: 16),
//               SizedBox(
//                 width: double.infinity,
//                 child: OutlinedButton(
//                   onPressed: () async {
//                     await authProvider.signOut();
//                     Navigator.pushReplacementNamed(context, '/login');
//                   },
//                   child: const Text('Sign Out'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _enrollmentController.dispose();
//     super.dispose();
//   }
// }
//
//
//
//








//
//
//
//
//
//
//
//
//
// // import 'package:flutter/foundation.dart';
// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import '../provider/auth_provider.dart';
// //
// // class ProfileScreen extends StatefulWidget {
// //   const ProfileScreen({super.key});
// //
// //   @override
// //   State<ProfileScreen> createState() => _ProfileScreenState();
// // }
// //
// // class _ProfileScreenState extends State<ProfileScreen> {
// //
// //   Map<String, dynamic>? _profile;
// //   String? _errorMessage;
// //   bool _isEditing = false;
// //   bool _isLoading = false;
// //
// //   final _fullNameController = TextEditingController();
// //   final _enrollmentController = TextEditingController();
// //   String _selectedYear = '';
// //   String _selectedBranch = '';
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchProfile();
// //   }
// //
// //   Future<void> _fetchProfile() async {
// //     try {
// //       final authProvider = Provider.of<AuthProvider>(context, listen: false);
// //
// //       if (kDebugMode) {
// //         print('Fetching profile for user: ${authProvider.user?.id}');
// //       }
// //
// //       final profile = await authProvider.getUserProfile();
// //
// //       if (profile != null) {
// //         if (kDebugMode) {
// //           print('Profile data received: $profile');
// //         }
// //         setState(() {
// //           _profile = profile;
// //           _fullNameController.text = profile['full_name'] ?? '';
// //           _enrollmentController.text = profile['enrollment_number'] ?? '';
// //           _selectedYear = profile['year'] ?? '';
// //           _selectedBranch = profile['branch'] ?? '';
// //           _errorMessage = null;
// //         });
// //       } else {
// //         setState(() {
// //           _errorMessage = 'Profile not found. Please complete your profile.';
// //         });
// //       }
// //     } catch (error) {
// //       setState(() {
// //         _errorMessage = 'Failed to load profile: $error';
// //       });
// //     }
// //   }
// //
// //   bool _validateEnrollmentNumber(String enrollment) {
// //     enrollment = enrollment.trim();
// //     if (enrollment.length != 12) return false;
// //
// //     final chars = enrollment.split('');
// //     final pos5and6AreChars = RegExp(r'[A-Za-z]').hasMatch(chars[4]) &&
// //         RegExp(r'[A-Za-z]').hasMatch(chars[5]);
// //
// //     bool restAreNumbers = true;
// //     for (int i = 0; i < chars.length; i++) {
// //       if (i == 4 || i == 5) continue;
// //       if (!RegExp(r'[0-9]').hasMatch(chars[i])) {
// //         restAreNumbers = false;
// //         break;
// //       }
// //     }
// //
// //     return pos5and6AreChars && restAreNumbers;
// //   }
// //
// //   Future<void> _updateProfile() async {
// //     if (_fullNameController.text.isEmpty ||
// //         _enrollmentController.text.isEmpty ||
// //         _selectedYear.isEmpty ||
// //         _selectedBranch.isEmpty) {
// //       setState(() {
// //         _errorMessage = 'Please fill all fields';
// //       });
// //       return;
// //     }
// //
// //     if (!_validateEnrollmentNumber(_enrollmentController.text)) {
// //       setState(() {
// //         _errorMessage =
// //         'Enrollment number must be 12 digits with characters at 5th and 6th positions';
// //       });
// //       return;
// //     }
// //
// //     setState(() {
// //       _isLoading = true;
// //     });
// //
// //     final authProvider = Provider.of<AuthProvider>(context, listen: false);
// //     try {
// //       // ✅ Corrected Supabase update without .execute()
// //       await authProvider.supabase
// //           .from('profiles')
// //           .update({
// //         'full_name': _fullNameController.text.trim(),
// //         'enrollment_number': _enrollmentController.text.trim(),
// //         'year': _selectedYear,
// //         'branch': _selectedBranch,
// //         'updated_at': DateTime.now().toIso8601String(),
// //       })
// //           .eq('user_id', authProvider.user!.id);
// //
// //       // Refresh the profile to get updated data
// //       await _fetchProfile();
// //
// //       setState(() {
// //         _isEditing = false;
// //         _isLoading = false;
// //         _errorMessage = null;
// //       });
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('Profile updated successfully!'),
// //           backgroundColor: Colors.green,
// //         ),
// //       );
// //     } catch (error) {
// //       setState(() {
// //         _errorMessage = 'Failed to update profile: $error';
// //         _isLoading = false;
// //       });
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Text('Update failed: $error'),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final authProvider = Provider.of<AuthProvider>(context);
// //     final theme = Theme.of(context);
// //     final bool showLoading = authProvider.isLoading || _isLoading ||
// //         (_profile == null && _errorMessage == null);
// //
// //     // Get user email and name from auth provider
// //     final userEmail = authProvider.user?.email ?? 'No email';
// //     final userName = authProvider.user?.userMetadata?['name'] ??
// //         _profile?['full_name'] ??
// //         'User Name';
// //
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'My Profile',
// //           style: TextStyle(fontWeight: FontWeight.w600),
// //         ),
// //         backgroundColor: theme.colorScheme.primary,
// //         foregroundColor: Colors.white,
// //         elevation: 0,
// //         centerTitle: true,
// //         actions: _isEditing ? [
// //           IconButton(
// //             icon: const Icon(Icons.close),
// //             onPressed: _isLoading ? null : () {
// //               setState(() {
// //                 _isEditing = false;
// //                 _errorMessage = null;
// //                 // Reset to original values when canceling edit
// //                 _fullNameController.text = _profile!['full_name'] ?? '';
// //                 _enrollmentController.text = _profile!['enrollment_number'] ?? '';
// //                 _selectedYear = _profile!['year'] ?? '';
// //                 _selectedBranch = _profile!['branch'] ?? '';
// //               });
// //             },
// //           )
// //         ] : null,
// //       ),
// //       body: showLoading
// //           ? const Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             CircularProgressIndicator(
// //               strokeWidth: 2.5,
// //               valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
// //             ),
// //             SizedBox(height: 16),
// //             Text(
// //               'Loading profile...',
// //               style: TextStyle(color: Colors.grey),
// //             ),
// //           ],
// //         ),
// //       )
// //           : _profile == null && _errorMessage != null
// //           ? _buildProfileNotFound()
// //           : SingleChildScrollView(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             // Profile Header with Avatar
// //             Center(
// //               child: Column(
// //                 children: [
// //                   Container(
// //                     width: 110,
// //                     height: 110,
// //                     decoration: BoxDecoration(
// //                       shape: BoxShape.circle,
// //                       border: Border.all(
// //                         color: theme.colorScheme.primary.withOpacity(0.2),
// //                         width: 3,
// //                       ),
// //                       gradient: const LinearGradient(
// //                         begin: Alignment.topCenter,
// //                         end: Alignment.bottomCenter,
// //                         colors: [Color(0xFF6FB4FF), Color(0xFF1E88E5)],
// //                       ),
// //                     ),
// //                     child: const Icon(
// //                       Icons.person,
// //                       size: 50,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 16),
// //                   Text(
// //                     userName,
// //                     style: const TextStyle(
// //                       fontSize: 22,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 4),
// //                   Text(
// //                     userEmail,
// //                     style: TextStyle(
// //                       fontSize: 14,
// //                       color: Colors.grey[600],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //
// //             if (_errorMessage != null)
// //               Container(
// //                 padding: const EdgeInsets.all(16),
// //                 margin: const EdgeInsets.only(bottom: 16),
// //                 decoration: BoxDecoration(
// //                   color: Colors.red[50],
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.red[100]!),
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     Icon(Icons.error_outline, color: Colors.red[400]),
// //                     const SizedBox(width: 12),
// //                     Expanded(
// //                       child: Text(
// //                         _errorMessage!,
// //                         style: TextStyle(color: Colors.red[700]),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //
// //             // Personal Info Card
// //             Card(
// //               elevation: 0,
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(16),
// //               ),
// //               color: Colors.white,
// //               child: Padding(
// //                 padding: const EdgeInsets.all(20.0),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         Icon(
// //                           Icons.person_outline,
// //                           color: theme.colorScheme.primary,
// //                           size: 20,
// //                         ),
// //                         const SizedBox(width: 8),
// //                         const Text(
// //                           'Personal Information',
// //                           style: TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 16),
// //                     const Divider(height: 1),
// //                     const SizedBox(height: 16),
// //
// //                     // Display user email from authentication
// //                     _buildInfoRow(
// //                       'Email',
// //                       userEmail,
// //                       Icons.email,
// //                     ),
// //                     const SizedBox(height: 16),
// //
// //                     if (!_isEditing) ...[
// //                       _buildInfoRow(
// //                         'Full Name',
// //                         _profile!['full_name'] ?? 'Not provided',
// //                         Icons.person,
// //                       ),
// //                       _buildInfoRow(
// //                         'Enrollment Number',
// //                         _profile!['enrollment_number'] ?? 'Not provided',
// //                         Icons.badge,
// //                       ),
// //                       _buildInfoRow(
// //                         'Academic Year',
// //                         _profile!['year'] ?? 'Not provided',
// //                         Icons.calendar_today,
// //                       ),
// //                       _buildInfoRow(
// //                         'Branch',
// //                         _profile!['branch'] ?? 'Not provided',
// //                         Icons.school,
// //                       ),
// //                     ] else ...[
// //                       TextField(
// //                         controller: _fullNameController,
// //                         decoration: InputDecoration(
// //                           labelText: 'Full Name',
// //                           labelStyle: TextStyle(color: Colors.grey[600]),
// //                           border: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: Colors.grey[300]!),
// //                           ),
// //                           focusedBorder: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: theme.colorScheme.primary),
// //                           ),
// //                           prefixIcon: Icon(Icons.person, color: Colors.grey[600]),
// //                           filled: true,
// //                           fillColor: Colors.grey[50],
// //                         ),
// //                       ),
// //                       const SizedBox(height: 16),
// //                       TextField(
// //                         controller: _enrollmentController,
// //                         decoration: InputDecoration(
// //                           labelText: 'Enrollment Number',
// //                           labelStyle: TextStyle(color: Colors.grey[600]),
// //                           border: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: Colors.grey[300]!),
// //                           ),
// //                           focusedBorder: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: theme.colorScheme.primary),
// //                           ),
// //                           prefixIcon: Icon(Icons.numbers, color: Colors.grey[600]),
// //                           filled: true,
// //                           fillColor: Colors.grey[50],
// //                         ),
// //                         maxLength: 12,
// //                         onChanged: (value) {
// //                           setState(() {
// //                             _enrollmentController.text = value.toUpperCase();
// //                             _enrollmentController.selection =
// //                                 TextSelection.fromPosition(
// //                                   TextPosition(
// //                                       offset: _enrollmentController.text.length),
// //                                 );
// //                           });
// //                         },
// //                       ),
// //                       const SizedBox(height: 16),
// //                       DropdownButtonFormField<String>(
// //                         value: _selectedYear.isNotEmpty ? _selectedYear : null,
// //                         decoration: InputDecoration(
// //                           labelText: 'Year',
// //                           labelStyle: TextStyle(color: Colors.grey[600]),
// //                           border: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: Colors.grey[300]!),
// //                           ),
// //                           focusedBorder: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: theme.colorScheme.primary),
// //                           ),
// //                           prefixIcon: Icon(Icons.calendar_today, color: Colors.grey[600]),
// //                           filled: true,
// //                           fillColor: Colors.grey[50],
// //                         ),
// //                         items: const [
// //                           DropdownMenuItem(
// //                               value: 'First Year', child: Text('First Year')),
// //                           DropdownMenuItem(
// //                               value: 'Second Year',
// //                               child: Text('Second Year')),
// //                           DropdownMenuItem(
// //                               value: 'Third Year', child: Text('Third Year')),
// //                           DropdownMenuItem(
// //                               value: 'Fourth Year',
// //                               child: Text('Fourth Year')),
// //                         ],
// //                         onChanged: (value) {
// //                           setState(() => _selectedYear = value!);
// //                         },
// //                       ),
// //                       const SizedBox(height: 16),
// //                       DropdownButtonFormField<String>(
// //                         value: _selectedBranch.isNotEmpty ? _selectedBranch : null,
// //                         isExpanded: true,
// //                         decoration: InputDecoration(
// //                           labelText: 'Branch',
// //                           labelStyle: TextStyle(color: Colors.grey[600]),
// //                           border: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: Colors.grey[300]!),
// //                           ),
// //                           focusedBorder: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide(color: theme.colorScheme.primary),
// //                           ),
// //                           prefixIcon: Icon(Icons.school, color: Colors.grey[600]),
// //                           filled: true,
// //                           fillColor: Colors.grey[50],
// //                         ),
// //                         items: const [
// //                           DropdownMenuItem(
// //                               value: 'Computer Science',
// //                               child: Text('Computer Science', overflow: TextOverflow.ellipsis)),
// //                           DropdownMenuItem(
// //                               value: 'Information Technology',
// //                               child: Text('Information Technology', overflow: TextOverflow.ellipsis)),
// //                           DropdownMenuItem(
// //                               value: 'Electronics and Communication',
// //                               child: Text('Electronics and Communication', overflow: TextOverflow.ellipsis)),
// //                           DropdownMenuItem(
// //                               value: 'Mechanical Engineering',
// //                               child: Text('Mechanical Engineering', overflow: TextOverflow.ellipsis)),
// //                           DropdownMenuItem(
// //                               value: 'Civil Engineering',
// //                               child: Text('Civil Engineering', overflow: TextOverflow.ellipsis)),
// //                           DropdownMenuItem(
// //                               value: 'Electrical Engineering',
// //                               child: Text('Electrical Engineering', overflow: TextOverflow.ellipsis)),
// //                         ],
// //                         onChanged: (value) {
// //                           setState(() => _selectedBranch = value!);
// //                         },
// //                       ),
// //                     ],
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //
// //             // Action Buttons
// //             if (_isEditing) ...[
// //               SizedBox(
// //                 width: double.infinity,
// //                 height: 50,
// //                 child: ElevatedButton(
// //                   onPressed: _isLoading ? null : _updateProfile,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: _isLoading ? Colors.grey : theme.colorScheme.primary,
// //                     foregroundColor: Colors.white,
// //                     padding: const EdgeInsets.symmetric(vertical: 16),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     elevation: 0,
// //                   ),
// //                   child: _isLoading
// //                       ? const SizedBox(
// //                     width: 20,
// //                     height: 20,
// //                     child: CircularProgressIndicator(
// //                       strokeWidth: 2,
// //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// //                     ),
// //                   )
// //                       : const Text(
// //                     'Save Changes',
// //                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ),
// //               const SizedBox(height: 12),
// //               SizedBox(
// //                 width: double.infinity,
// //                 height: 50,
// //                 child: OutlinedButton(
// //                   onPressed: _isLoading ? null : () {
// //                     setState(() {
// //                       _isEditing = false;
// //                       // Reset to original values when canceling edit
// //                       _fullNameController.text = _profile!['full_name'] ?? '';
// //                       _enrollmentController.text = _profile!['enrollment_number'] ?? '';
// //                       _selectedYear = _profile!['year'] ?? '';
// //                       _selectedBranch = _profile!['branch'] ?? '';
// //                     });
// //                   },
// //                   style: OutlinedButton.styleFrom(
// //                     side: BorderSide(color: Colors.grey[300]!),
// //                     padding: const EdgeInsets.symmetric(vertical: 16),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                   ),
// //                   child: Text(
// //                     'Cancel',
// //                     style: TextStyle(
// //                       color: Colors.grey[700],
// //                       fontSize: 16,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ] else ...[
// //               SizedBox(
// //                 width: double.infinity,
// //                 height: 50,
// //                 child: ElevatedButton(
// //                   onPressed: () => setState(() => _isEditing = true),
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: theme.colorScheme.primary,
// //                     foregroundColor: Colors.white,
// //                     padding: const EdgeInsets.symmetric(vertical: 16),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     elevation: 0,
// //                   ),
// //                   child: const Text(
// //                     'Edit Profile',
// //                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //             const SizedBox(height: 16),
// //
// //             SizedBox(
// //               width: double.infinity,
// //               height: 50,
// //               child: OutlinedButton(
// //                 onPressed: _isLoading ? null : () async {
// //                   await authProvider.signOut();
// //                   Navigator.pushReplacementNamed(context, '/login');
// //                 },
// //                 style: OutlinedButton.styleFrom(
// //                   side: const BorderSide(color: Colors.redAccent),
// //                   padding: const EdgeInsets.symmetric(vertical: 16),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 child: const Text(
// //                   'Sign Out',
// //                   style: TextStyle(
// //                     color: Colors.redAccent,
// //                     fontSize: 16,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInfoRow(String label, String value, IconData icon) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 12.0),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Icon(
// //             icon,
// //             size: 20,
// //             color: Colors.grey[500],
// //           ),
// //           const SizedBox(width: 12),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   label,
// //                   style: TextStyle(
// //                     fontSize: 13,
// //                     color: Colors.grey[600],
// //                     fontWeight: FontWeight.w500,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   value,
// //                   style: const TextStyle(
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.w500,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildProfileNotFound() {
// //     return Padding(
// //       padding: const EdgeInsets.all(20.0),
// //       child: Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Icon(
// //               Icons.person_add_alt_1,
// //               size: 80,
// //               color: Colors.grey[300],
// //             ),
// //             const SizedBox(height: 24),
// //             const Text(
// //               'Complete Your Profile',
// //               style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
// //             ),
// //             const SizedBox(height: 12),
// //             Text(
// //               _errorMessage ?? 'Please provide your information to continue',
// //               textAlign: TextAlign.center,
// //               style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.5),
// //             ),
// //             const SizedBox(height: 32),
// //             SizedBox(
// //               width: double.infinity,
// //               height: 50,
// //               child: ElevatedButton(
// //                 onPressed: () {
// //                   setState(() {
// //                     _isEditing = true;
// //                     _errorMessage = null;
// //                   });
// //                 },
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Theme.of(context).colorScheme.primary,
// //                   foregroundColor: Colors.white,
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 child: const Text(
// //                   'Create Profile',
// //                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     _fullNameController.dispose();
// //     _enrollmentController.dispose();
// //     super.dispose();
// //   }
// // }
// //
// //
//
//
//
//
//
//
// // orignal
//
// // import 'package:flutter/foundation.dart';
// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import '../provider/auth_provider.dart';
// //
// // class ProfileScreen extends StatefulWidget {
// //   const ProfileScreen({super.key});
// //
// //   @override
// //   State<ProfileScreen> createState() => _ProfileScreenState();
// // }
// //
// // class _ProfileScreenState extends State<ProfileScreen> {
// //   Map<String, dynamic>? _profile;
// //   String? _errorMessage;
// //   bool _isEditing = false;
// //
// //   final _fullNameController = TextEditingController();
// //   final _enrollmentController = TextEditingController();
// //   String _selectedYear = '';
// //   String _selectedBranch = '';
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchProfile();
// //   }
// //
// //   Future<void> _fetchProfile() async {
// //     try {
// //       final authProvider = Provider.of<AuthProvider>(context, listen: false);
// //
// //       if (kDebugMode) {
// //         print('Fetching profile for user: ${authProvider.user?.id}');
// //       }
// //
// //       // Add delay to ensure auth is complete
// //       await Future.delayed(const Duration(milliseconds: 100));
// //
// //       final profile = await authProvider.getUserProfile();
// //
// //       if (profile != null) {
// //         if (kDebugMode) {
// //           print('Profile data received: $profile');
// //         }
// //         setState(() {
// //           _profile = profile;
// //           _fullNameController.text = profile['full_name'] ?? '';
// //           _enrollmentController.text = profile['enrollment_number'] ?? '';
// //           _selectedYear = profile['year'] ?? '';
// //           _selectedBranch = profile['branch'] ?? '';
// //           _errorMessage = null;
// //         });
// //       } else {
// //         setState(() {
// //           _errorMessage = 'Profile not found. Please complete your profile.';
// //           if (kDebugMode) {
// //             print('Profile fetch returned null');
// //           }
// //         });
// //       }
// //     } catch (error) {
// //       setState(() {
// //         _errorMessage = 'Failed to load profile: $error';
// //         if (kDebugMode) {
// //           print('Profile fetch error: $error');
// //         }
// //       });
// //     }
// //   }
// //
// //   bool _validateEnrollmentNumber(String enrollment) {
// //     enrollment = enrollment.trim();
// //     if (enrollment.length != 12) return false;
// //
// //     final chars = enrollment.split('');
// //     final pos5and6AreChars = RegExp(r'[A-Za-z]').hasMatch(chars[4]) &&
// //         RegExp(r'[A-Za-z]').hasMatch(chars[5]);
// //
// //     bool restAreNumbers = true;
// //     for (int i = 0; i < chars.length; i++) {
// //       if (i == 4 || i == 5) continue;
// //       if (!RegExp(r'[0-9]').hasMatch(chars[i])) {
// //         restAreNumbers = false;
// //         break;
// //       }
// //     }
// //
// //     return pos5and6AreChars && restAreNumbers;
// //   }
// //
// //   Future<void> _updateProfile() async {
// //     if (_fullNameController.text.isEmpty ||
// //         _enrollmentController.text.isEmpty ||
// //         _selectedYear.isEmpty ||
// //         _selectedBranch.isEmpty) {
// //       setState(() {
// //         _errorMessage = 'Please fill all fields';
// //       });
// //       return;
// //     }
// //
// //     if (!_validateEnrollmentNumber(_enrollmentController.text)) {
// //       setState(() {
// //         _errorMessage =
// //         'Enrollment number must be 12 digits with characters at 5th and 6th positions';
// //       });
// //       return;
// //     }
// //
// //     final authProvider = Provider.of<AuthProvider>(context, listen: false);
// //     try {
// //       // ✅ Corrected supabase usage
// //       await authProvider.supabase.from('profiles').update({
// //         'full_name': _fullNameController.text.trim(),
// //         'enrollment_number': _enrollmentController.text.trim(),
// //         'year': _selectedYear,
// //         'branch': _selectedBranch,
// //         'updated_at': DateTime.now().toIso8601String(),
// //       }).eq('id', authProvider.user!.id);
// //
// //       setState(() {
// //         _isEditing = false;
// //         _errorMessage = null;
// //       });
// //
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text('Profile updated successfully!')),
// //       );
// //       await _fetchProfile();
// //     } catch (error) {
// //       setState(() {
// //         _errorMessage = 'Failed to update profile: $error';
// //       });
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final authProvider = Provider.of<AuthProvider>(context);
// //
// //     final bool showLoading = authProvider.isLoading ||
// //         (_profile == null && _errorMessage == null);
// //
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('Profile'),
// //         backgroundColor: Colors.blue,
// //         foregroundColor: Colors.white,
// //       ),
// //       body: showLoading
// //           ? const Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             CircularProgressIndicator(),
// //             SizedBox(height: 16),
// //             Text('Loading profile...'),
// //           ],
// //         ),
// //       )
// //           : _profile == null && _errorMessage != null
// //           ? _buildProfileNotFound()
// //           : SingleChildScrollView(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Center(
// //               child: CircleAvatar(
// //                 radius: 50,
// //                 backgroundColor: Colors.blue[100],
// //                 child: const Icon(Icons.person, size: 50, color: Colors.blue),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //
// //             if (_errorMessage != null)
// //               Container(
// //                 padding: const EdgeInsets.all(12),
// //                 margin: const EdgeInsets.only(bottom: 16),
// //                 decoration: BoxDecoration(
// //                   color: Colors.red[50],
// //                   borderRadius: BorderRadius.circular(8),
// //                   border: Border.all(color: Colors.red),
// //                 ),
// //                 child: Text(
// //                   _errorMessage!,
// //                   style: const TextStyle(color: Colors.red),
// //                   textAlign: TextAlign.center,
// //                 ),
// //               ),
// //
// //             Card(
// //               elevation: 4,
// //               shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(12)),
// //               child: Padding(
// //                 padding: const EdgeInsets.all(16.0),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     const Text(
// //                       'Personal Info',
// //                       style: TextStyle(
// //                           fontSize: 18, fontWeight: FontWeight.bold),
// //                     ),
// //                     const SizedBox(height: 16),
// //                     if (!_isEditing) ...[
// //                       _buildInfoRow('Name', _profile!['full_name'] ?? ''),
// //                       _buildInfoRow('Email', _profile!['email'] ?? ''),
// //                       _buildInfoRow(
// //                           'Enrollment', _profile!['enrollment_number'] ?? ''),
// //                       _buildInfoRow('Year', _profile!['year'] ?? ''),
// //                       _buildInfoRow('Branch', _profile!['branch'] ?? ''),
// //                     ] else ...[
// //                       TextField(
// //                         controller: _fullNameController,
// //                         decoration: const InputDecoration(
// //                           labelText: 'Full Name',
// //                           border: OutlineInputBorder(),
// //                           prefixIcon: Icon(Icons.person),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 16),
// //                       TextField(
// //                         controller: _enrollmentController,
// //                         decoration: const InputDecoration(
// //                           labelText: 'Enrollment Number',
// //                           border: OutlineInputBorder(),
// //                           prefixIcon: Icon(Icons.numbers),
// //                         ),
// //                         maxLength: 12,
// //                         onChanged: (value) {
// //                           setState(() {
// //                             _enrollmentController.text = value.toUpperCase();
// //                             _enrollmentController.selection =
// //                                 TextSelection.fromPosition(
// //                                   TextPosition(
// //                                       offset: _enrollmentController.text.length),
// //                                 );
// //                           });
// //                         },
// //                       ),
// //                       const SizedBox(height: 16),
// //                       DropdownButtonFormField<String>(
// //                         value: _selectedYear.isEmpty ? null : _selectedYear,
// //                         decoration: const InputDecoration(
// //                           labelText: 'Year',
// //                           border: OutlineInputBorder(),
// //                           prefixIcon: Icon(Icons.calendar_today),
// //                         ),
// //                         items: const [
// //                           DropdownMenuItem(
// //                               value: 'First Year', child: Text('First Year')),
// //                           DropdownMenuItem(
// //                               value: 'Second Year',
// //                               child: Text('Second Year')),
// //                           DropdownMenuItem(
// //                               value: 'Third Year', child: Text('Third Year')),
// //                           DropdownMenuItem(
// //                               value: 'Fourth Year',
// //                               child: Text('Fourth Year')),
// //                         ],
// //                         onChanged: (value) {
// //                           setState(() => _selectedYear = value!);
// //                         },
// //                       ),
// //                       const SizedBox(height: 16),
// //                       DropdownButtonFormField<String>(
// //                         value:
// //                         _selectedBranch.isEmpty ? null : _selectedBranch,
// //                         decoration: const InputDecoration(
// //                           labelText: 'Branch',
// //                           border: OutlineInputBorder(),
// //                           prefixIcon: Icon(Icons.school),
// //                         ),
// //                         items: const [
// //                           DropdownMenuItem(
// //                               value: 'Computer Science',
// //                               child: Text('Computer Science')),
// //                           DropdownMenuItem(
// //                               value: 'Information Technology',
// //                               child: Text('Information Technology')),
// //                           DropdownMenuItem(
// //                               value: 'Electronics and Communication',
// //                               child: Text('Electronics and Communication')),
// //                           DropdownMenuItem(
// //                               value: 'Mechanical Engineering',
// //                               child: Text('Mechanical Engineering')),
// //                           DropdownMenuItem(
// //                               value: 'Civil Engineering',
// //                               child: Text('Civil Engineering')),
// //                           DropdownMenuItem(
// //                               value: 'Electrical Engineering',
// //                               child: Text('Electrical Engineering')),
// //                         ],
// //                         onChanged: (value) {
// //                           setState(() => _selectedBranch = value!);
// //                         },
// //                       ),
// //                     ],
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //
// //             SizedBox(
// //               width: double.infinity,
// //               child: ElevatedButton(
// //                 onPressed: _isEditing
// //                     ? _updateProfile
// //                     : () => setState(() => _isEditing = true),
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.blue,
// //                   foregroundColor: Colors.white,
// //                   padding: const EdgeInsets.symmetric(vertical: 16),
// //                 ),
// //                 child: Text(_isEditing ? 'Save Changes' : 'Edit Profile'),
// //               ),
// //             ),
// //             const SizedBox(height: 16),
// //
// //             SizedBox(
// //               width: double.infinity,
// //               child: OutlinedButton(
// //                 onPressed: () async {
// //                   await authProvider.signOut();
// //                   Navigator.pushReplacementNamed(context, '/login');
// //                 },
// //                 style: OutlinedButton.styleFrom(
// //                   side: const BorderSide(color: Colors.red),
// //                   padding: const EdgeInsets.symmetric(vertical: 16),
// //                 ),
// //                 child: const Text('Sign Out',
// //                     style: TextStyle(color: Colors.red)),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildInfoRow(String label, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8.0),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
// //           Flexible(child: Text(value, textAlign: TextAlign.right)),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildProfileNotFound() {
// //     return Center(
// //       child: Column(
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           const Icon(Icons.person_add, size: 64, color: Colors.grey),
// //           const SizedBox(height: 16),
// //           const Text(
// //             'Profile Not Found',
// //             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// //           ),
// //           const SizedBox(height: 8),
// //           Text(
// //             _errorMessage ?? 'Please complete your profile information',
// //             textAlign: TextAlign.center,
// //             style: const TextStyle(color: Colors.grey),
// //           ),
// //           const SizedBox(height: 24),
// //           ElevatedButton(
// //             onPressed: () {
// //               setState(() {
// //                 _isEditing = true;
// //                 _errorMessage = null;
// //               });
// //             },
// //             child: const Text('Create Profile'),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     _fullNameController.dispose();
// //     _enrollmentController.dispose();
// //     super.dispose();
// //   }
// // }