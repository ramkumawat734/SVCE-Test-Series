// AuthProvider (already provided by you, no changes needed here)
import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Userdata.dart'; // Import UserData class

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  final cloudinary = CloudinaryPublic('dnsn9poa6', 'recycleImages', cache: false);
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final SupabaseClient _supabase = Supabase.instance.client;

  AuthProvider() {
    _getUser();
  }

  Future<void> _getUser() async {
    _user = _supabase.auth.currentUser;
    notifyListeners();
  }

  Future<void> checkAuth() async {
    _user = _supabase.auth.currentUser;
    notifyListeners();
  }

  Future<bool> checkEmailVerification() async {
    try {
      final response = await _supabase.auth.getUser();
      return response.user?.emailConfirmedAt != null;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> signUp(
      String email,
      String password,
      String fullName,
      String enrollmentNumber,
      String year,
      String branch,
      ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final profilesResponse = await _supabase
          .from('profiles')
          .select()
          .or('enrollment_number.eq.$enrollmentNumber,email.eq.$email');

      final pendingSignupsResponse = await _supabase
          .from('pending_signups')
          .select()
          .or('enrollment_number.eq.$enrollmentNumber,email.eq.$email');

      if ((profilesResponse != null && profilesResponse.isNotEmpty) ||
          (pendingSignupsResponse != null && pendingSignupsResponse.isNotEmpty)) {
        String errorMessage = 'User already exists';
        if (profilesResponse != null && profilesResponse.isNotEmpty) {
          final profile = profilesResponse[0];
          if (profile['email'] == email) errorMessage = 'Email already registered! Please login';
          else if (profile['enrollment_number'] == enrollmentNumber) errorMessage = 'Enrollment number already registered! Please login';
        } else if (pendingSignupsResponse != null && pendingSignupsResponse.isNotEmpty) {
          final pending = pendingSignupsResponse[0];
          if (pending['email'] == email) errorMessage = 'Email already registered! Please login';
          else if (pending['enrollment_number'] == enrollmentNumber) errorMessage = 'Enrollment number already registered! Please login';
        }
        throw Exception(errorMessage);
      }

      final AuthResponse res = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'enrollment_number': enrollmentNumber.toUpperCase(),
          'year': year,
          'branch': branch,
        },
        emailRedirectTo: 'io.testapp://login-callback',
      );

      if (res.user == null) throw Exception('Failed to create user');

      await _supabase
          .from('pending_signups')
          .insert({
        'user_id': res.user!.id,
        'full_name': fullName,
        'enrollment_number': enrollmentNumber.toUpperCase(),
        'year': year,
        'branch': branch,
        'email': email,
      })
          .select();

      _user = res.user;
      _isLoading = false;
      notifyListeners();
      return {'error': null};
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return {'error': _error};
    }
  }

  Future<void> handleDeepLink(Uri uri) async {
    try {
      if (uri.queryParameters.containsKey('token_hash') &&
          uri.queryParameters.containsKey('type') &&
          uri.queryParameters['type'] == 'signup') {
        await _supabase.auth.verifyOTP(
          type: OtpType.signup,
          token: uri.queryParameters['token_hash']!,
          email: uri.queryParameters['email']!,
        );
        final updatedUser = await _supabase.auth.getUser();
        _user = updatedUser.user;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final AuthResponse res = await _supabase.auth.signInWithPassword(email: email, password: password);
      _user = res.user;
      _isLoading = false;
      notifyListeners();
      return {'error': null};
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return {'error': _error};
    }
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
      _user = null;
      await UserData.clearUserData(); // Clear local data on signout
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> handleEmailConfirmation(Uri uri) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        type: OtpType.signup,
        token: uri.queryParameters['token']!,
        email: uri.queryParameters['email']!,
      );
      if (response.session != null) {
        _user = response.user;
        notifyListeners();
        final existingProfile = await _supabase
            .from('profiles')
            .select()
            .eq('user_id', _user!.id)
            .single()
            .catchError((_) => null);
        if (existingProfile == null) {
          await _supabase.from('profiles').insert({
            'user_id': _user!.id,
            'email': _user!.email,
            'full_name': _user!.userMetadata?['full_name'] ?? '',
            'enrollment_number': _user!.userMetadata?['enrollment_number'] ?? '',
            'year': _user!.userMetadata?['year'] ?? '',
            'branch': _user!.userMetadata?['branch'] ?? '',
          });
        }
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: 'io.testapp://login-callback',
      );
    } catch (e) {
      throw Exception('Failed to resend verification email: $e');
    }
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      if (_user == null) return null;

      // Check internet connectivity
      bool hasInternet = await _checkInternetConnection();
      if (!hasInternet) {
        // Return local data if offline
        final localData = await UserData.getUserData();
        print('Returning Local Data: $localData'); // Debug log
        return localData;
      }

      // Fetch from Supabase if online
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('user_id', _user!.id)
          .single();
      await UserData.saveUserData(
        name: response['full_name'] ?? '',
        email: response['email'] ?? '',
        enrollmentNumber: response['enrollment_number'] ?? '',
        branch: response['branch'] ?? '',
        year: response['year'] ?? '',
        avatarUrl: response['avatar_url'] ?? '',
      );
      print('Fetched and Saved Profile: $response'); // Debug log
      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      // Fallback to local data if Supabase fails
      final localData = await UserData.getUserData();
      print('Falling back to Local Data: $localData'); // Debug log
      return localData;
    }
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<String?> uploadImage(File imageFile) async {
    try {
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          resourceType: CloudinaryResourceType.Image,
          folder: "userItems",
        ),
      );
      print('Uploaded URL: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('Upload Error: $e');
      return 'Error: $e';
    }
  }

  Future<String?> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return 'User not logged in';

      final response = await _supabase
          .from('profiles')
          .update({
        'full_name': profileData['full_name'],
        'email': profileData['email'],
        'enrollment_number': profileData['enrollment_number'],
        'branch': profileData['branch'],
        'year': profileData['year'],
        'avatar_url': profileData['avatar_url'],
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('user_id', user.id);

      if (response.error == null) {
        await UserData.saveUserData(
          name: profileData['full_name'],
          email: profileData['email'],
          enrollmentNumber: profileData['enrollment_number'],
          branch: profileData['branch'],
          year: profileData['year'],
          avatarUrl: profileData['avatar_url'],
        );
      }
      return response.error?.message;
    } catch (e) {
      return e.toString();
    }
  }

  Map<String, dynamic> get userMetadata {
    return _user?.userMetadata ?? {};
  }
}














// import 'dart:io';
// import 'package:cloudinary_public/cloudinary_public.dart';
// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
//
//
//
// class AuthProvider with ChangeNotifier {
//   User? _user;
//   bool _isLoading = false;
//   String? _error;
//   final cloudinary = CloudinaryPublic('dnsn9poa6', 'recycleImages', cache: false);
//   User? get user => _user;
//   bool get isLoading => _isLoading;
//   String? get error => _error;
//
//   final SupabaseClient _supabase = Supabase.instance.client;
//
//   AuthProvider() {
//     _getUser();
//   }
//
//   Future<void> _getUser() async {
//     _user = _supabase.auth.currentUser;
//     notifyListeners();
//   }
//
//   Future<void> checkAuth() async {
//     _user = _supabase.auth.currentUser;
//     notifyListeners();
//   }
//
//   Future<bool> checkEmailVerification() async {
//     try {
//       final response = await _supabase.auth.getUser();
//       return response.user?.emailConfirmedAt != null;
//     } catch (e) {
//       return false;
//     }
//   }
//
//   Future<Map<String, dynamic>> signUp(
//       String email,
//       String password,
//       String fullName,
//       String enrollmentNumber,
//       String year,
//       String branch,
//       ) async {
//     try {
//       _isLoading = true;
//       _error = null;
//       notifyListeners();
//
//       final profilesResponse = await _supabase
//           .from('profiles')
//           .select()
//           .or('enrollment_number.eq.$enrollmentNumber,email.eq.$email');
//
//       final pendingSignupsResponse = await _supabase
//           .from('pending_signups')
//           .select()
//           .or('enrollment_number.eq.$enrollmentNumber,email.eq.$email');
//
//       if ((profilesResponse != null && profilesResponse.isNotEmpty) ||
//           (pendingSignupsResponse != null && pendingSignupsResponse.isNotEmpty)) {
//         String errorMessage = 'User already exists';
//         if (profilesResponse != null && profilesResponse.isNotEmpty) {
//           final profile = profilesResponse[0];
//           if (profile['email'] == email) errorMessage = 'Email already registered! Please login';
//           else if (profile['enrollment_number'] == enrollmentNumber) errorMessage = 'Enrollment number already registered! Please login';
//         } else if (pendingSignupsResponse != null && pendingSignupsResponse.isNotEmpty) {
//           final pending = pendingSignupsResponse[0];
//           if (pending['email'] == email) errorMessage = 'Email already registered! Please login';
//           else if (pending['enrollment_number'] == enrollmentNumber) errorMessage = 'Enrollment number already registered! Please login';
//         }
//         throw Exception(errorMessage);
//       }
//
//       final AuthResponse res = await _supabase.auth.signUp(
//         email: email,
//         password: password,
//         data: {
//           'full_name': fullName,
//           'enrollment_number': enrollmentNumber.toUpperCase(),
//           'year': year,
//           'branch': branch,
//         },
//         emailRedirectTo: 'io.testapp://login-callback',
//       );
//
//       if (res.user == null) throw Exception('Failed to create user');
//
//
//
//       await _supabase
//           .from('pending_signups')
//           .insert({
//         'user_id': res.user!.id,
//         'full_name': fullName,
//         'enrollment_number': enrollmentNumber.toUpperCase(),
//         'year': year,
//         'branch': branch,
//         'email': email,
//       })
//           .select();
//
//       _user = res.user;
//       _isLoading = false;
//       notifyListeners();
//       return {'error': null};
//     } catch (e) {
//       _isLoading = false;
//       _error = e.toString();
//       notifyListeners();
//       return {'error': _error};
//     }
//   }
//
//   Future<void> handleDeepLink(Uri uri) async {
//     try {
//       if (uri.queryParameters.containsKey('token_hash') &&
//           uri.queryParameters.containsKey('type') &&
//           uri.queryParameters['type'] == 'signup') {
//         await _supabase.auth.verifyOTP(
//           type: OtpType.signup,
//           token: uri.queryParameters['token_hash']!,
//           email: uri.queryParameters['email']!,
//         );
//         final updatedUser = await _supabase.auth.getUser();
//         _user = updatedUser.user;
//         notifyListeners();
//       }
//     } catch (e) {
//       _error = e.toString();
//       notifyListeners();
//     }
//   }
//
//   Future<Map<String, dynamic>> signIn(String email, String password) async {
//     try {
//       _isLoading = true;
//       _error = null;
//       notifyListeners();
//
//       final AuthResponse res = await _supabase.auth.signInWithPassword(email: email, password: password);
//       _user = res.user;
//       _isLoading = false;
//       notifyListeners();
//       return {'error': null};
//     } catch (e) {
//       _isLoading = false;
//       _error = e.toString();
//       notifyListeners();
//       return {'error': _error};
//     }
//   }
//
//   Future<void> signOut() async {
//     try {
//       await _supabase.auth.signOut();
//       _user = null;
//       notifyListeners();
//     } catch (e) {
//       _error = e.toString();
//       notifyListeners();
//     }
//   }
//
//   Future<void> handleEmailConfirmation(Uri uri) async {
//     try {
//       final response = await _supabase.auth.verifyOTP(
//         type: OtpType.signup,
//         token: uri.queryParameters['token']!,
//         email: uri.queryParameters['email']!,
//       );
//       if (response.session != null) {
//         _user = response.user;
//         notifyListeners();
//         final existingProfile = await _supabase
//             .from('profiles')
//             .select()
//             .eq('user_id', _user!.id)
//             .single()
//             .catchError((_) => null);
//         if (existingProfile == null) {
//           await _supabase.from('profiles').insert({
//             'user_id': _user!.id,
//             'email': _user!.email,
//             'full_name': _user!.userMetadata?['full_name'] ?? '',
//             'enrollment_number': _user!.userMetadata?['enrollment_number'] ?? '',
//             'year': _user!.userMetadata?['year'] ?? '',
//             'branch': _user!.userMetadata?['branch'] ?? '',
//           });
//         }
//       }
//     } catch (e) {
//       _error = e.toString();
//       notifyListeners();
//     }
//   }
//
//   Future<void> resendVerificationEmail(String email) async {
//     try {
//       await _supabase.auth.resend(
//         type: OtpType.signup,
//         email: email,
//         emailRedirectTo: 'io.testapp://login-callback',
//       );
//     } catch (e) {
//       throw Exception('Failed to resend verification email: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>?> getUserProfile() async {
//     try {
//       if (_user == null) return null;
//       final response = await _supabase
//           .from('profiles')
//           .select()
//           .eq('user_id', _user!.id)
//           .single();
//       return response;
//     } catch (e) {
//       print('Error fetching user profile: $e');
//       return null;
//     }
//   }
//
//   Future<String?> uploadImage(File imageFile) async {
//     try {
//       final response = await cloudinary.uploadFile(
//         CloudinaryFile.fromFile(
//           imageFile.path,
//           resourceType: CloudinaryResourceType.Image,
//           folder: "userItems",
//         ),
//         // Optimize for speed: Remove unnecessary options
//       );
//       print('Uploaded URL: ${response.secureUrl}');
//       return response.secureUrl;
//     } catch (e) {
//       print('Upload Error: $e');
//       return 'Error: $e';
//     }
//   }
//
//   Future<String?> updateProfile(Map<String, dynamic> profileData) async {
//     try {
//       final user = _supabase.auth.currentUser;
//       if (user == null) return 'User not logged in';
//
//       final response = await _supabase
//           .from('profiles')
//           .update({
//         'full_name': profileData['full_name'],
//         'email': profileData['email'],
//         'enrollment_number': profileData['enrollment_number'],
//         'branch': profileData['branch'],
//         'year': profileData['year'],
//         'avatar_url': profileData['avatar_url'],
//         'updated_at': DateTime.now().toIso8601String(),
//       })
//           .eq('user_id', user.id);
//
//       return response.error?.message;
//     } catch (e) {
//       return e.toString();
//     }
//   }
//
//   Map<String, dynamic> get userMetadata {
//     return _user?.userMetadata ?? {};
//   }
// }



// import 'package:flutter/foundation.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
//
// class AuthProvider with ChangeNotifier {
//   final SupabaseClient _supabase = Supabase.instance.client;
//   User? _user;
//   bool _isLoading = false;
//   String? _authError;
//
//   User? get user => _user;
//   bool get isLoading => _isLoading;
//   String? get authError => _authError;
//   SupabaseClient get supabase => _supabase;
//
//   AuthProvider() {
//     checkAuth();
//     _setupAuthStateListener();
//   }
//
//   void _setupAuthStateListener() {
//     _supabase.auth.onAuthStateChange.listen((AuthState data) async {
//       final AuthChangeEvent event = data.event;
//
//       if (event == AuthChangeEvent.signedIn) {
//         _user = data.session?.user;
//
//         // Check if email is verified after sign in
//         if (_user != null && _user!.emailConfirmedAt == null) {
//           if (kDebugMode) {
//             print('User signed in but email not verified');
//           }
//         } else {
//           if (kDebugMode) {
//             print('User signed in and email verified');
//           }
//         }
//
//         notifyListeners();
//       } else if (event == AuthChangeEvent.signedOut) {
//         _user = null;
//         notifyListeners();
//       } else if (event == AuthChangeEvent.userUpdated) {
//         // User data updated (including email verification status)
//         _user = data.session?.user;
//         notifyListeners();
//       }
//     });
//   }
//
//   Future<void> checkAuth() async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       _user = _supabase.auth.currentUser;
//
//       if (_user != null) {
//         // Get fresh user data to check verification status
//         final response = await _supabase.auth.getUser();
//         _user = response.user;
//
//         if (kDebugMode) {
//           print('Auth check: User is ${_user?.id ?? 'null'}');
//           print('Email verified: ${_user?.emailConfirmedAt != null}');
//         }
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Auth check error: $error');
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<String?> signUp({
//     required String email,
//     required String password,
//     required String fullName,
//     required String enrollmentNumber,
//     required String year,
//     required String branch,
//   }) async {
//     _isLoading = true;
//     _authError = null;
//     notifyListeners();
//
//     try {
//       if (kDebugMode) {
//         print('Starting signup process for: $email');
//       }
//
//       // Auth user create with email confirmation
//       final authResponse = await _supabase.auth.signUp(
//         email: email.trim(),
//         password: password.trim(),
//         data: {
//           'full_name': fullName.trim(),
//           'enrollment_number': enrollmentNumber.trim(),
//           'year': year,
//           'branch': branch,
//         },
//         emailRedirectTo: 'yourapp://verify-email', // Replace with your app's redirect URL
//       );
//
//       if (authResponse.user != null) {
//         if (kDebugMode) {
//           print('Auth user created successfully: ${authResponse.user!.id}');
//           print('Verification email sent');
//         }
//
//         // Profile insert
//         try {
//           await _supabase.from('profiles').insert({
//             'id': authResponse.user!.id,
//             'email': email.trim(),
//             'full_name': fullName.trim(),
//             'enrollment_number': enrollmentNumber.trim(),
//             'year': year,
//             'branch': branch,
//             'created_at': DateTime.now().toIso8601String(),
//           });
//
//           if (kDebugMode) {
//             print('Profile insert successful');
//           }
//         } catch (e) {
//           if (kDebugMode) {
//             print('Profile insert error: $e');
//           }
//           // Do not delete user if profile creation fails
//         }
//
//         return null; // Success
//       } else {
//         if (kDebugMode) {
//           print('Auth user creation failed - user is null');
//         }
//         return 'Failed to create account. Please try again.';
//       }
//     } on AuthException catch (error) {
//       if (kDebugMode) {
//         print('AuthException: ${error.message}');
//       }
//       return error.message;
//     } catch (error) {
//       if (kDebugMode) {
//         print('General error: $error');
//       }
//       return 'Signup failed. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<bool> isEmailVerified() async {
//     try {
//       if (_user == null) return false;
//
//       // Get fresh user data from Supabase
//       final response = await _supabase.auth.getUser();
//       if (response.user != null) {
//         _user = response.user;
//         final isVerified = _user?.emailConfirmedAt != null;
//
//         if (kDebugMode) {
//           print('Email verification status: $isVerified');
//           print('Email confirmed at: ${_user?.emailConfirmedAt}');
//         }
//
//         return isVerified;
//       }
//       return false;
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error checking email verification: $error');
//       }
//       return false;
//     }
//   }
//
//   Future<Map<String, dynamic>?> getUserProfile() async {
//     try {
//       if (_user == null) {
//         if (kDebugMode) {
//           print('User is null, cannot fetch profile');
//         }
//         return null;
//       }
//
//       if (kDebugMode) {
//         print('Fetching profile for user ID: ${_user!.id}');
//       }
//
//       final List<dynamic> response = await _supabase
//           .from('profiles')
//           .select()
//           .eq('id', _user!.id);
//
//       if (kDebugMode) {
//         print('Profile query response: $response');
//         print('Response length: ${response.length}');
//       }
//
//       if (response.isNotEmpty) {
//         final profileData = response[0] as Map<String, dynamic>;
//         if (kDebugMode) {
//           print('Profile data found: $profileData');
//         }
//         return profileData;
//       } else {
//         if (kDebugMode) {
//           print('No profile data found in table for user: ${_user!.id}');
//           print('Checking if table exists and has data...');
//         }
//         return null;
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error in getUserProfile: $error');
//         print('Error type: ${error.runtimeType}');
//       }
//       return null;
//     }
//   }
//
//   Future<void> resendVerificationEmail() async {
//     try {
//       final currentUser = _supabase.auth.currentUser;
//
//       if (currentUser != null) {
//         await _supabase.auth.resend(
//           type: OtpType.signup,
//           email: currentUser.email!,
//         );
//
//         if (kDebugMode) {
//           print('Verification email resent successfully');
//         }
//       } else {
//         throw Exception('No user logged in');
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error resending verification email: $error');
//       }
//       rethrow;
//     }
//   }
//
//   Future<String?> signIn(String email, String password) async {
//     _isLoading = true;
//     _authError = null;
//     notifyListeners();
//
//     try {
//       final response = await _supabase.auth.signInWithPassword(
//         email: email.trim(),
//         password: password.trim(),
//       );
//
//       if (response.user != null) {
//         _user = response.user;
//         return null; // Success
//       } else {
//         return 'Login failed. Please try again.';
//       }
//     } on AuthException catch (error) {
//       return error.message;
//     } catch (error) {
//       return 'An error occurred during login. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> signOut() async {
//     try {
//       await _supabase.auth.signOut();
//       _user = null;
//       _authError = null;
//       notifyListeners();
//     } catch (error) {
//       if (kDebugMode) {
//         print('Sign-out error: $error');
//       }
//     }
//   }
//
//   void clearError() {
//     _authError = null;
//     notifyListeners();
//   }
//
//   Future<String?> resetPassword(String email) async {
//     try {
//       await _supabase.auth.resetPasswordForEmail(
//         email.trim(),
//         redirectTo: 'yourapp://reset-password',
//       );
//       return null; // Success
//     } on AuthException catch (error) {
//       return error.message;
//     } catch (error) {
//       return 'Failed to send password reset email. Please try again.';
//     }
//   }
//
//   Future<void> refreshSession() async {
//     try {
//       final response = await _supabase.auth.refreshSession();
//       if (response.user != null) {
//         _user = response.user;
//         notifyListeners();
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error refreshing session: $error');
//       }
//     }
//   }
//
//   // New method for profile updates
//   Future<String?> updateProfile(Map<String, dynamic> updates) async {
//     try {
//       if (_user == null) return 'No user logged in';
//
//       await _supabase
//           .from('profiles')
//           .update(updates)
//           .eq('id', _user!.id);
//
//       return null; // Success
//     } catch (error) {
//       return 'Failed to update profile: $error';
//     }
//   }
// }















// import 'package:flutter/foundation.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
//
// class AuthProvider with ChangeNotifier {
//   final SupabaseClient _supabase = Supabase.instance.client;
//   User? _user;
//   bool _isLoading = false;
//   String? _authError;
//
//   User? get user => _user;
//   bool get isLoading => _isLoading;
//   String? get authError => _authError;
//   SupabaseClient get supabase => _supabase;
//
//   AuthProvider() {
//     checkAuth();
//     _setupAuthStateListener();
//   }
//
//   void _setupAuthStateListener() {
//     _supabase.auth.onAuthStateChange.listen((AuthState data) async {
//       final AuthChangeEvent event = data.event;
//
//       if (event == AuthChangeEvent.signedIn) {
//         _user = data.session?.user;
//
//         // Check if email is verified after sign in
//         if (_user != null && _user!.emailConfirmedAt == null) {
//           if (kDebugMode) {
//             print('User signed in but email not verified');
//           }
//         } else {
//           if (kDebugMode) {
//             print('User signed in and email verified');
//           }
//         }
//
//         notifyListeners();
//       } else if (event == AuthChangeEvent.signedOut) {
//         _user = null;
//         notifyListeners();
//       } else if (event == AuthChangeEvent.userUpdated) {
//         // User data updated (including email verification status)
//         _user = data.session?.user;
//         notifyListeners();
//       }
//     });
//   }
//
//   Future<void> checkAuth() async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       _user = _supabase.auth.currentUser;
//
//       if (_user != null) {
//         // Get fresh user data to check verification status
//         final response = await _supabase.auth.getUser();
//         _user = response.user;
//
//         if (kDebugMode) {
//           print('Auth check: User is ${_user?.id ?? 'null'}');
//           print('Email verified: ${_user?.emailConfirmedAt != null}');
//         }
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Auth check error: $error');
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<String?> signUp({
//     required String email,
//     required String password,
//     required String fullName,
//     required String enrollmentNumber,
//     required String year,
//     required String branch,
//   }) async {
//     _isLoading = true;
//     _authError = null;
//     notifyListeners();
//
//     try {
//       if (kDebugMode) {
//         print('Starting signup process for: $email');
//       }
//
//       // Auth user create kare with email confirmation
//       final authResponse = await _supabase.auth.signUp(
//         email: email.trim(),
//         password: password.trim(),
//         data: {
//           'full_name': fullName.trim(),
//           'enrollment_number': enrollmentNumber.trim(),
//           'year': year,
//           'branch': branch,
//         },
//         emailRedirectTo: 'yourapp://home',
//       );
//
//       if (authResponse.user != null) {
//         if (kDebugMode) {
//           print('Auth user created successfully: ${authResponse.user!.id}');
//           print('Verification email sent');
//         }
//
//         // Profile insert करें - NEW CORRECT WAY
//         try {
//           // ✅ CORRECTED: Use try-catch for error handling
//           await _supabase.from('profiles').insert({
//             'id': authResponse.user!.id,
//             'email': email.trim(),
//             'full_name': fullName.trim(),
//             'enrollment_number': enrollmentNumber.trim(),
//             'year': year,
//             'branch': branch,
//             'created_at': DateTime.now().toIso8601String(),
//           });
//
//           if (kDebugMode) {
//             print('Profile insert successful');
//           }
//         } catch (e) {
//           if (kDebugMode) {
//             print('Profile insert error: $e');
//           }
//           // We don't delete the user if profile creation fails
//         }
//
//         return null; // Success
//       } else {
//         if (kDebugMode) {
//           print('Auth user creation failed - user is null');
//         }
//         return 'Failed to create account. Please try again.';
//       }
//     } on AuthException catch (error) {
//       if (kDebugMode) {
//         print('AuthException: ${error.message}');
//       }
//       return error.message;
//     } catch (error) {
//       if (kDebugMode) {
//         print('General error: $error');
//       }
//       return 'Signup failed. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<bool> isEmailVerified() async {
//     try {
//       if (_user == null) return false;
//
//       // Get fresh user data from Supabase
//       final response = await _supabase.auth.getUser();
//       if (response.user != null) {
//         _user = response.user;
//         final isVerified = _user?.emailConfirmedAt != null;
//
//         if (kDebugMode) {
//           print('Email verification status: $isVerified');
//           print('Email confirmed at: ${_user?.emailConfirmedAt}');
//         }
//
//         return isVerified;
//       }
//       return false;
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error checking email verification: $error');
//       }
//       return false;
//     }
//   }
//
//   Future<Map<String, dynamic>?> getUserProfile() async {
//     try {
//       if (_user == null) {
//         if (kDebugMode) {
//           print('User is null, cannot fetch profile');
//         }
//         return null;
//       }
//
//       if (kDebugMode) {
//         print('Fetching profile for user ID: ${_user!.id}');
//       }
//
//       // ✅ CORRECTED: Use proper await syntax and error handling
//       final List<dynamic> response = await _supabase
//           .from('profiles')
//           .select()
//           .eq('user_id', _user!.id);
//
//       if (kDebugMode) {
//         print('Profile query response: $response');
//         print('Response length: ${response.length}');
//       }
//
//       if (response.isNotEmpty) {
//         final profileData = response[0] as Map<String, dynamic>;
//         if (kDebugMode) {
//           print('Profile data found: $profileData');
//         }
//         return profileData;
//       } else {
//         if (kDebugMode) {
//           print('No profile data found in table for user: ${_user!.id}');
//           print('Checking if table exists and has data...');
//         }
//         return null;
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error in getUserProfile: $error');
//         print('Error type: ${error.runtimeType}');
//       }
//       return null;
//     }
//   }
//
//   Future<void> resendVerificationEmail() async {
//     try {
//       final currentUser = _supabase.auth.currentUser;
//
//       if (currentUser != null) {
//         await _supabase.auth.resend(
//           type: OtpType.signup,
//           email: currentUser.email!,
//         );
//
//         if (kDebugMode) {
//           print('Verification email resent successfully');
//         }
//       } else {
//         throw Exception('No user logged in');
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error resending verification email: $error');
//       }
//       rethrow;
//     }
//   }
//
//   Future<String?> signIn(String email, String password) async {
//     _isLoading = true;
//     _authError = null;
//     notifyListeners();
//
//     try {
//       final response = await _supabase.auth.signInWithPassword(
//         email: email.trim(),
//         password: password.trim(),
//       );
//
//       if (response.user != null) {
//         _user = response.user;
//         return null; // Success
//       } else {
//         return 'Login failed. Please try again.';
//       }
//     } on AuthException catch (error) {
//       return error.message;
//     } catch (error) {
//       return 'An error occurred during login. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<void> signOut() async {
//     try {
//       await _supabase.auth.signOut();
//       _user = null;
//       _authError = null;
//       notifyListeners();
//     } catch (error) {
//       if (kDebugMode) {
//         print('Sign-out error: $error');
//       }
//     }
//   }
//
//   void clearError() {
//     _authError = null;
//     notifyListeners();
//   }
//
//   Future<String?> resetPassword(String email) async {
//     try {
//       await _supabase.auth.resetPasswordForEmail(
//         email.trim(),
//         redirectTo: 'yourapp://reset-password',
//       );
//       return null; // Success
//     } on AuthException catch (error) {
//       return error.message;
//     } catch (error) {
//       return 'Failed to send password reset email. Please try again.';
//     }
//   }
//
//   Future<void> refreshSession() async {
//     try {
//       final response = await _supabase.auth.refreshSession();
//       if (response.user != null) {
//         _user = response.user;
//         notifyListeners();
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error refreshing session: $error');
//       }
//     }
//   }
//
//   // ✅ UPDATED: New method for profile updates
//   Future<String?> updateProfile(Map<String, dynamic> updates) async {
//     try {
//       if (_user == null) return 'No user logged in';
//
//       await _supabase
//           .from('profiles')
//           .update(updates)
//           .eq('id', _user!.id);
//
//       return null; // Success
//     } catch (error) {
//       return 'Failed to update profile: $error';
//     }
//   }
// }
//






// ye vali sign flow vali hai
// import 'package:flutter/foundation.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
//
// class AuthProvider with ChangeNotifier {
//   final SupabaseClient _supabase = Supabase.instance.client;
//   User? _user;
//   bool _isLoading = false;
//   String? _authError;
//
//   User? get user => _user;
//   bool get isLoading => _isLoading;
//   String? get authError => _authError;
//
//   AuthProvider() {
//     checkAuth();
//     _setupAuthStateListener();
//   }
//
//   void _setupAuthStateListener() {
//     _supabase.auth.onAuthStateChange.listen((AuthState data) async {
//       final AuthChangeEvent event = data.event;
//
//       if (event == AuthChangeEvent.signedIn) {
//         _user = data.session?.user;
//
//         // Check if email is verified after sign in
//         if (_user != null && _user!.emailConfirmedAt == null) {
//           if (kDebugMode) {
//             print('User signed in but email not verified');
//           }
//         } else {
//           if (kDebugMode) {
//             print('User signed in and email verified');
//           }
//         }
//
//         notifyListeners();
//       } else if (event == AuthChangeEvent.signedOut) {
//         _user = null;
//         notifyListeners();
//       } else if (event == AuthChangeEvent.userUpdated) {
//         // User data updated (including email verification status)
//         _user = data.session?.user;
//         notifyListeners();
//       }
//     });
//   }
//
//   Future<void> checkAuth() async {
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       _user = _supabase.auth.currentUser;
//
//       if (_user != null) {
//         // Get fresh user data to check verification status
//         final response = await _supabase.auth.getUser();
//         _user = response.user;
//
//         if (kDebugMode) {
//           print('Auth check: User is ${_user?.id ?? 'null'}');
//           print('Email verified: ${_user?.emailConfirmedAt != null}');
//         }
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Auth check error: $error');
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<String?> signUp({
//     required String email,
//     required String password,
//     required String fullName,
//     required String enrollmentNumber,
//     required String year,
//     required String branch,
//   }) async {
//     _isLoading = true;
//     _authError = null;
//     notifyListeners();
//
//     try {
//       if (kDebugMode) {
//         print('Starting signup process for: $email');
//       }
//
//       // Auth user create करें with email confirmation
//       final authResponse = await _supabase.auth.signUp(
//         email: email.trim(),
//         password: password.trim(),
//         data: {
//           'full_name': fullName.trim(),
//           'enrollment_number': enrollmentNumber.trim(),
//           'year': year,
//           'branch': branch,
//         },
//         emailRedirectTo: 'yourapp://login-callback', // Your app's custom URL scheme
//       );
//
//       if (authResponse.user != null) {
//         if (kDebugMode) {
//           print('Auth user created successfully: ${authResponse.user!.id}');
//           print('Verification email sent');
//         }
//
//         // Profile insert करें - WITHOUT .execute()
//         try {
//           final profileResponse = await _supabase.from('profiles').insert({
//             'id': authResponse.user!.id,
//             'email': email.trim(),
//             'full_name': fullName.trim(),
//             'enrollment_number': enrollmentNumber.trim(),
//             'year': year,
//             'branch': branch,
//             'created_at': DateTime.now().toIso8601String(),
//           }); // ✅ .execute() removed
//
//           if (profileResponse.error != null) {
//             if (kDebugMode) {
//               print('Profile insert error: ${profileResponse.error}');
//             }
//             return 'Database error: Failed to save user profile';
//           }
//
//           if (kDebugMode) {
//             print('Profile insert successful');
//           }
//         } catch (e) {
//           if (kDebugMode) {
//             print('Profile insert error: $e');
//           }
//           // We don't delete the user if profile creation fails
//         }
//
//         return null; // Success
//       } else {
//         if (kDebugMode) {
//           print('Auth user creation failed - user is null');
//         }
//         return 'Failed to create account. Please try again.';
//       }
//     } on AuthException catch (error) {
//       if (kDebugMode) {
//         print('AuthException: ${error.message}');
//       }
//       return error.message;
//     } catch (error) {
//       if (kDebugMode) {
//         print('General error: $error');
//       }
//       return 'Signup failed. Please try again.';
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<bool> isEmailVerified() async {
//     try {
//       if (_user == null) return false;
//
//       // Get fresh user data from Supabase
//       final response = await _supabase.auth.getUser();
//       if (response.user != null) {
//         _user = response.user;
//         final isVerified = _user?.emailConfirmedAt != null;
//
//         if (kDebugMode) {
//           print('Email verification status: $isVerified');
//           print('Email confirmed at: ${_user?.emailConfirmedAt}');
//         }
//
//         return isVerified;
//       }
//       return false;
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error checking email verification: $error');
//       }
//       return false;
//     }
//   }
//
//   Future<void> signOut() async {
//     try {
//       await _supabase.auth.signOut();
//       _user = null;
//       _authError = null;
//       notifyListeners();
//     } catch (error) {
//       if (kDebugMode) {
//         print('Sign-out error: $error');
//       }
//     }
//   }
//
//   void clearError() {
//     _authError = null;
//     notifyListeners();
//   }
//
//
//   Future<void> resendVerificationEmail() async {
//     try {
//       final currentUser = _supabase.auth.currentUser;
//
//       if (currentUser != null) {
//         // Supabase में email verification resend करने का तरीका
//         await _supabase.auth.resend(
//           type: OtpType.signup,
//           email: currentUser.email!,
//         );
//
//         if (kDebugMode) {
//           print('Verification email resent successfully');
//         }
//       } else {
//         throw Exception('No user logged in');
//       }
//     } catch (error) {
//       if (kDebugMode) {
//         print('Error resending verification email: $error');
//       }
//       rethrow;
//     }
//   }
//
// }