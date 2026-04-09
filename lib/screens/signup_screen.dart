import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _enrollmentController = TextEditingController();

  String _selectedYear = '';
  String _selectedBranch = '';
  bool _isLoading = false;
  String? _error;

  final List<String> _years = [
    'First Year',
    'Second Year',
    'Third Year',
    'Fourth Year'
  ];

  final List<String> _branches = [
    'Computer Science',
    'Information Technology',
    'Electronics and Communication',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electrical Engineering'
  ];

  bool _validateEnrollmentNumber(String enrollment) {
    if (enrollment.length != 12) return false;

    final chars = enrollment.split('');
    final pos5and6AreChars = RegExp(r'[A-Za-z]').hasMatch(chars[4]) &&
        RegExp(r'[A-Za-z]').hasMatch(chars[5]);

    bool restAreNumbers = true;
    for (int i = 0; i < chars.length; i++) {
      if (i == 4 || i == 5) continue;
      if (!RegExp(r'[0-9]').hasMatch(chars[i])) {
        restAreNumbers = false;
        break;
      }
    }

    return pos5and6AreChars && restAreNumbers;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.signUp(
      _emailController.text,
      _passwordController.text,
      _fullNameController.text,
      _enrollmentController.text.toUpperCase(),
      _selectedYear,
      _selectedBranch,
    );

    if (result['error'] != null) {
      setState(() {
        _error = result['error'];
        _isLoading = false;
      });
    } else {
      // Navigate to verify email screen
      Navigator.pushReplacementNamed(
        context,
        '/verify-email',
        arguments: _emailController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue[800]!,
                    Colors.indigo[900]!,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.book, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Swami Vivekanand College',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Join TestPrep Hub',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Create your account to start your journey towards academic excellence with our expert test preparation resources.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Signup Form
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),
                    if (_error != null) const SizedBox(height: 16),

                    TextFormField(
                      controller: _fullNameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.blue[600]!,
                            width: 2,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _enrollmentController,
                      decoration: InputDecoration(
                        labelText: 'Enrollment Number',
                        hintText: 'Enter 12-digit enrollment (chars at 5th,6th pos)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.blue[600]!,
                            width: 2,
                          ),
                        ),
                      ),
                      maxLength: 12,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your enrollment number';
                        }
                        if (!_validateEnrollmentNumber(value)) {
                          return 'Enrollment number must be 12 digits with characters at 5th and 6th positions';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Year and Branch dropdowns in a column to avoid overflow
                    Column(
                      children: [
                        DropdownButtonFormField<String>(
                          value: _selectedYear.isNotEmpty ? _selectedYear : null,
                          decoration: InputDecoration(
                            labelText: 'Year',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.blue[600]!,
                                width: 2,
                              ),
                            ),
                          ),
                          items: _years.map((String year) {
                            return DropdownMenuItem<String>(
                              value: year,
                              child: Text(year),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedYear = newValue!;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select your year';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedBranch.isNotEmpty ? _selectedBranch : null,
                          decoration: InputDecoration(
                            labelText: 'Branch',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.blue[600]!,
                                width: 2,
                              ),
                            ),
                          ),
                          items: _branches.map((String branch) {
                            return DropdownMenuItem<String>(
                              value: branch,
                              child: Text(branch),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedBranch = newValue!;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select your branch';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.blue[600]!,
                            width: 2,
                          ),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.blue[600]!,
                            width: 2,
                          ),
                        ),
                      ),
                      obscureText: true,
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
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[600],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          shadowColor: Colors.blue.withOpacity(0.4),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                            strokeWidth: 2,
                          ),
                        )
                            : const Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: Text(
                        'Already have an account? Sign in',
                        style: TextStyle(
                          color: Colors.blue[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _enrollmentController.dispose();
    super.dispose();
  }
}















// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'VerifyEmailScreen.dart';
//
//
// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }
//
// class _SignupScreenState extends State<SignupScreen> {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _fullNameController = TextEditingController();
//   final _enrollmentController = TextEditingController();
//
//   String _selectedYear = '';
//   String _selectedBranch = '';
//   String? _errorMessage;
//   bool _isLoading = false;
//
//   // ✅ Enrollment number validation method add करें
//   bool _validateEnrollmentNumber(String enrollment) {
//     enrollment = enrollment.trim();
//     if (enrollment.length != 12) return false;
//
//     // Check positions 5 and 6 are characters (index 4 and 5 in 0-based)
//     if (!RegExp(r'[A-Za-z]').hasMatch(enrollment[4]) ||
//         !RegExp(r'[A-Za-z]').hasMatch(enrollment[5])) {
//       return false;
//     }
//
//     // Check rest are numbers
//     for (int i = 0; i < enrollment.length; i++) {
//       if (i == 4 || i == 5) continue; // Skip positions 5,6 as they should be chars
//       if (!RegExp(r'[0-9]').hasMatch(enrollment[i])) {
//         return false;
//       }
//     }
//
//     return true;
//   }
//
//   Future<void> _signUp() async {
//     // Reset previous states
//     setState(() {
//       _errorMessage = null;
//     });
//
//     // Validation
//     if (_fullNameController.text.isEmpty ||
//         _emailController.text.isEmpty ||
//         _passwordController.text.isEmpty ||
//         _enrollmentController.text.isEmpty ||
//         _selectedYear.isEmpty ||
//         _selectedBranch.isEmpty) {
//       setState(() {
//         _errorMessage = 'Please fill all fields';
//       });
//       return;
//     }
//
//     if (_passwordController.text.length < 6) {
//       setState(() {
//         _errorMessage = 'Password must be at least 6 characters';
//       });
//       return;
//     }
//
//     if (!_validateEnrollmentNumber(_enrollmentController.text)) {
//       setState(() {
//         _errorMessage =
//         'Enrollment number must be 12 digits with characters at 5th and 6th positions';
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoading = true;
//     });
//
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     authProvider.clearError();
//
//     try {
//       final error = await authProvider.signUp(
//         email: _emailController.text,
//         password: _passwordController.text,
//         fullName: _fullNameController.text,
//         enrollmentNumber: _enrollmentController.text,
//         year: _selectedYear,
//         branch: _selectedBranch,
//       );
//
//       if (error != null) {
//         setState(() {
//           _errorMessage = error;
//         });
//       } else {
//         // SUCCESS - navigate to verification screen
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => VerifyEmailScreen(
//               email: _emailController.text,
//             ),
//           ),
//         );
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'An unexpected error occurred';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Create Account'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           children: [
//             const Icon(
//               Icons.person_add_rounded,
//               size: 64,
//               color: Colors.blue,
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Create Account',
//               style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Start your test preparation journey',
//               style: TextStyle(color: Colors.grey),
//             ),
//             const SizedBox(height: 24),
//
//             if (_errorMessage != null)
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 margin: const EdgeInsets.only(bottom: 16),
//                 decoration: BoxDecoration(
//                   color: Colors.red[50],
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.red),
//                 ),
//                 child: Text(
//                   _errorMessage!,
//                   style: const TextStyle(color: Colors.red),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//
//             TextField(
//               controller: _fullNameController,
//               decoration: const InputDecoration(
//                 labelText: 'Full Name',
//                 border: OutlineInputBorder(),
//                 hintText: 'Enter your full name',
//                 prefixIcon: Icon(Icons.person),
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             TextField(
//               controller: _enrollmentController,
//               decoration: const InputDecoration(
//                 labelText: 'Enrollment Number',
//                 border: OutlineInputBorder(),
//                 hintText: 'e.g., 1234AB567890',
//                 prefixIcon: Icon(Icons.numbers),
//               ),
//               maxLength: 12,
//               onChanged: (value) {
//                 setState(() {
//                   _enrollmentController.text = value.toUpperCase();
//                   _enrollmentController.selection = TextSelection.fromPosition(
//                     TextPosition(offset: _enrollmentController.text.length),
//                   );
//                 });
//               },
//             ),
//             const SizedBox(height: 16),
//
//             Row(
//               children: [
//                 Expanded(
//                   child: DropdownButtonFormField<String>(
//                     value: _selectedYear.isEmpty ? null : _selectedYear,
//                     decoration: const InputDecoration(
//                       labelText: 'Year',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.calendar_today),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: 'First Year', child: Text('First Year')),
//                       DropdownMenuItem(value: 'Second Year', child: Text('Second Year')),
//                       DropdownMenuItem(value: 'Third Year', child: Text('Third Year')),
//                       DropdownMenuItem(value: 'Fourth Year', child: Text('Fourth Year')),
//                     ],
//                     onChanged: (value) {
//                       setState(() => _selectedYear = value!);
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//
//                 Expanded(
//                   child: DropdownButtonFormField<String>(
//                     value: _selectedBranch.isEmpty ? null : _selectedBranch,
//                     decoration: const InputDecoration(
//                       labelText: 'Branch',
//                       border: OutlineInputBorder(),
//                       prefixIcon: Icon(Icons.school),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: 'Computer Science', child: Text('Computer Science')),
//                       DropdownMenuItem(value: 'Information Technology', child: Text('Information Technology')),
//                       DropdownMenuItem(value: 'Electronics and Communication', child: Text('Electronics and Communication')),
//                       DropdownMenuItem(value: 'Mechanical Engineering', child: Text('Mechanical Engineering')),
//                       DropdownMenuItem(value: 'Civil Engineering', child: Text('Civil Engineering')),
//                       DropdownMenuItem(value: 'Electrical Engineering', child: Text('Electrical Engineering')),
//                     ],
//                     onChanged: (value) {
//                       setState(() => _selectedBranch = value!);
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//
//             TextField(
//               controller: _emailController,
//               decoration: const InputDecoration(
//                 labelText: 'Email',
//                 border: OutlineInputBorder(),
//                 hintText: 'Enter your email',
//                 prefixIcon: Icon(Icons.email),
//               ),
//               keyboardType: TextInputType.emailAddress,
//             ),
//             const SizedBox(height: 16),
//
//             TextField(
//               controller: _passwordController,
//               decoration: const InputDecoration(
//                 labelText: 'Password',
//                 border: OutlineInputBorder(),
//                 hintText: 'Create a password (min 6 characters)',
//                 prefixIcon: Icon(Icons.lock),
//               ),
//               obscureText: true,
//             ),
//             const SizedBox(height: 24),
//
//             SizedBox(
//               width: double.infinity,
//               height: 50,
//               child: _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : ElevatedButton(
//                 onPressed: _signUp,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blue,
//                   foregroundColor: Colors.white,
//                 ),
//                 child: const Text('Create Account'),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text('Already have an account? Sign in'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _fullNameController.dispose();
//     _enrollmentController.dispose();
//     super.dispose();
//   }
// }