//purana woking code
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:test_app/provider/auth_provider.dart';
import 'package:test_app/provider/category_provider.dart';
import 'package:test_app/provider/test_series_provider.dart';
import 'package:test_app/provider/test_provider.dart';
import 'package:test_app/provider/progress_provider.dart';
import 'package:test_app/screens/login_screen.dart';
import 'package:test_app/screens/home_screen.dart';
import 'package:test_app/screens/progress_page.dart';
import 'package:test_app/screens/signup_screen.dart';
import 'package:test_app/screens/verify_email_screen.dart';
import 'package:test_app/screens/test_series_screen.dart';
import 'package:test_app/screens/category_screen.dart';
import 'package:test_app/screens/test_screen.dart';
import 'package:test_app/widgets/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://eqnnneocoqzobdvyghma.supabase.co",
    anonKey:
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxbm5uZW9jb3F6b2JkdnlnaG1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4OTE4OTAsImV4cCI6MjA2ODQ2Nzg5MH0.l7_A_3TtNtbSsdQeL88tFnS9GC_UrUKqoA_0smf4NgQ",
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TestSeriesProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => TestProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
      ],
      child: MaterialApp(
        title: 'Test Series App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const AuthCheckScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/home': (context) => const HomeScreen(),
          '/progress': (context) => ProgressPage(),
          '/verify-email': (context) {
            final email =
            ModalRoute.of(context)!.settings.arguments as String?;
            return VerifyEmailScreen(email: email ?? '');
          },
          '/test-series': (context) => const TestSeriesScreen(),
          '/category': (context) {
            final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return CategoryScreen(categoryId: args['categoryId']);
          },
          '/test': (context) {
            final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return TestScreen(topicId: args['topicId']);
          },
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen>
    with WidgetsBindingObserver {
  bool _isChecking = true;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAuthAndNavigate();

    // Listen for auth state changes including email confirmation
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
          (data) async {
        final AuthChangeEvent event = data.event;
        final user = data.session?.user;
        if (user != null) {
          final isVerified = user.emailConfirmedAt != null;
          if (event == AuthChangeEvent.signedIn && isVerified && mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAuthStatus();
    }
  }

  Future<void> _checkAuthStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuth();

    final user = authProvider.user;
    if (user != null) {
      final isVerified = user.emailConfirmedAt != null;
      if (isVerified && mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      } else if (!isVerified && mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/verify-email',
          arguments: user.email,
        );
      }
    } else if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> _checkAuthAndNavigate() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuth();

    await Future.delayed(const Duration(seconds: 1));

    final user = authProvider.user;
    if (user != null) {
      final isVerified = user.emailConfirmedAt != null;
      if (isVerified && mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      } else if (!isVerified && mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/verify-email',
          arguments: user.email,
        );
      }
    } else if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }

    if (mounted) {
      setState(() {
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isChecking
          ? const SplashScreen()
          : const SizedBox.shrink(),
    );
  }
}

















// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/provider/category_provider.dart';
// import 'package:test_app/provider/test_series_provider.dart';
// import 'package:test_app/provider/test_provider.dart';
// import 'package:test_app/provider/progress_provider.dart'; // Add this import
// import 'package:test_app/screens/login_screen.dart';
// import 'package:test_app/screens/home_screen.dart';
// import 'package:test_app/screens/progress_page.dart'; // Make sure this import exists
// import 'package:test_app/screens/signup_screen.dart';
// import 'package:test_app/screens/verify_email_screen.dart';
// import 'package:test_app/screens/test_series_screen.dart';
// import 'package:test_app/screens/category_screen.dart';
// import 'package:test_app/screens/test_screen.dart';
// import 'package:test_app/widgets/splash_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Supabase.initialize(
//     url: "https://eqnnneocoqzobdvyghma.supabase.co",
//     anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxbm5uZW9jb3F6b2JkdnlnaG1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4OTE4OTAsImV4cCI6MjA2ODQ2Nzg5MH0.l7_A_3TtNtbSsdQeL88tFnS9GC_UrUKqoA_0smf4NgQ",
//   );g
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(create: (_) => TestSeriesProvider()),
//         ChangeNotifierProvider(create: (_) => CategoryProvider()),
//         ChangeNotifierProvider(create: (_) => TestProvider()),
//         ChangeNotifierProvider(create: (_) => ProgressProvider()), // Add this line
   //       ],
//       child: MaterialApp(
//
//         title: 'Test Series App',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           visualDensity: VisualDensity.adaptivePlatformDensity,
//           useMaterial3: true,
//         ),
//         home: const AuthCheckScreen(),
//         routes: {
//           '/login': (context) => const LoginScreen(),
//           '/signup': (context) => const SignupScreen(),
//           '/home': (context) => const HomeScreen(),
//           '/progress': (context) =>  ProgressPage(), // Add this route
//           '/verify-email': (context) {
//             final email = ModalRoute.of(context)!.settings.arguments as String?;
//             return VerifyEmailScreen(email: email ?? '');
//           },
//           '/test-series': (context) => const TestSeriesScreen(),
//           '/category': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return CategoryScreen(categoryId: args['categoryId']);
//           },
//           '/test': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return TestScreen(topicId: args['topicId']);
//           },
//         },
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
//
// class AuthCheckScreen extends StatefulWidget {
//   const AuthCheckScreen({super.key});
//
//   @override
//   State<AuthCheckScreen> createState() => _AuthCheckScreenState();
// }
//
// class _AuthCheckScreenState extends State<AuthCheckScreen> with WidgetsBindingObserver {
//   bool _isChecking = true;
//   late final StreamSubscription<AuthState> _authSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _checkAuthAndNavigate();
//
//     // Listen for auth state changes including email confirmation
//     _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
//       final AuthChangeEvent event = data.event;
//       if (event == AuthChangeEvent.signedIn && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       } else if (event == AuthChangeEvent.userUpdated && mounted) {
//         // Handle email verification
//         _checkAuthStatus();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _authSubscription.cancel();
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       _checkAuthStatus();
//     }
//   }
//
//   Future<void> _checkAuthStatus() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//       if (isVerified && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       }
//     }
//   }
//
//   Future<void> _checkAuthAndNavigate() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     // Add a slight delay for splash screen visibility (optional)
//     await Future.delayed(const Duration(seconds: 1));
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//
//       if (isVerified) {
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         if (mounted) {
//           Navigator.pushReplacementNamed(
//             context,
//             '/verify-email',
//             arguments: authProvider.user!.email,
//           );
//         }
//       }
//     } else {
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/login');
//       }
//     }
//
//     if (mounted) {
//       setState(() {
//         _isChecking = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isChecking
//           ? const SplashScreen() // Show splash screen during auth check
//           : const SizedBox.shrink(), // Hide when done
//     );
//   }
// }




















// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/provider/category_provider.dart';
// import 'package:test_app/provider/test_series_provider.dart';
// import 'package:test_app/provider/test_provider.dart';
// import 'package:test_app/screens/login_screen.dart';
// import 'package:test_app/screens/home_screen.dart';
// import 'package:test_app/screens/signup_screen.dart';
// import 'package:test_app/screens/verify_email_screen.dart';
// import 'package:test_app/screens/test_series_screen.dart';
// import 'package:test_app/screens/category_screen.dart';
// import 'package:test_app/screens/test_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Supabase.initialize(
//     url: "https://eqnnneocoqzobdvyghma.supabase.co",
//     anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxbm5uZW9jb3F6b2JkdnlnaG1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4OTE4OTAsImV4cCI6MjA2ODQ2Nzg5MH0.l7_A_3TtNtbSsdQeL88tFnS9GC_UrUKqoA_0smf4NgQ",
//   );
//
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(create: (_) => TestSeriesProvider()),
//         ChangeNotifierProvider(create: (_) => CategoryProvider()),
//         ChangeNotifierProvider(create: (_) => TestProvider()),
//       ],
//       child: MaterialApp(
//         title: 'Test Series App',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           visualDensity: VisualDensity.adaptivePlatformDensity,
//           useMaterial3: true,
//         ),
//         home: const AuthCheckScreen(),
//         routes: {
//           '/login': (context) => const LoginScreen(),
//           '/signup': (context) => const SignupScreen(),
//           '/home': (context) => const HomeScreen(),
//           '/verify-email': (context) {
//             final email = ModalRoute.of(context)!.settings.arguments as String?;
//             return VerifyEmailScreen(email: email ?? '');
//           },
//           '/test-series': (context) => const TestSeriesScreen(),
//           '/category': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return CategoryScreen(categoryId: args['categoryId']);
//           },
//           '/test': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return TestScreen(topicId: args['topicId']);
//           },
//         },
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
//
// class AuthCheckScreen extends StatefulWidget {
//   const AuthCheckScreen({super.key});
//
//   @override
//   State<AuthCheckScreen> createState() => _AuthCheckScreenState();
// }
//
// class _AuthCheckScreenState extends State<AuthCheckScreen> with WidgetsBindingObserver {
//   bool _isChecking = true;
//   late final StreamSubscription<AuthState> _authSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _checkAuthAndNavigate();
//
//     // Listen for auth state changes including email confirmation
//     _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
//       final AuthChangeEvent event = data.event;
//       if (event == AuthChangeEvent.signedIn && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       } else if (event == AuthChangeEvent.userUpdated && mounted) {
//         // Handle email verification
//         _checkAuthStatus();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _authSubscription.cancel();
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       _checkAuthStatus();
//     }
//   }
//
//   Future<void> _checkAuthStatus() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//       if (isVerified && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       }
//     }
//   }
//
//   Future<void> _checkAuthAndNavigate() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     await Future.delayed(const Duration(milliseconds: 500));
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//
//       if (isVerified) {
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         if (mounted) {
//           Navigator.pushReplacementNamed(
//             context,
//             '/verify-email',
//             arguments: authProvider.user!.email,
//           );
//         }
//       }
//     } else {
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/login');
//       }
//     }
//
//     if (mounted) {
//       setState(() {
//         _isChecking = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isChecking) {
//       return const Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Checking authentication...'),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
// }
//
//
//
//



















// this wotking 1

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/provider/category_provider.dart';
// import 'package:test_app/provider/test_series_provider.dart';
// import 'package:test_app/provider/test_provider.dart';
//import 'package:test_app/screens/login_screen.dart';
// import 'package:test_app/screens/home_screen.dart';
// import 'package:test_app/screens/signup_screen.dart';
// import 'package:test_app/screens/verify_email_screen.dart';
// import 'package:test_app/screens/test_series_screen.dart';
// import 'package:test_app/screens/category_screen.dart';
// import 'package:test_app/screens/test_screen.dart';
//
//
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Supabase.initialize(
//     url: "https://eqnnneocoqzobdvyghma.supabase.co",
//     anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxbm5uZW9jb3F6b2JkdnlnaG1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4OTE4OTAsImV4cCI6MjA2ODQ2Nzg5MH0.l7_A_3TtNtbSsdQeL88tFnS9GC_UrUKqoA_0smf4NgQ",
//   );
//
//   runApp(const MyApp());
// }
//
//
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(create: (_) => TestSeriesProvider()),
//         ChangeNotifierProvider(create: (_) => CategoryProvider()),
//         ChangeNotifierProvider(create: (_) => TestProvider()),
//       ],
//       child: MaterialApp(
//         title: 'Test Series App',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           visualDensity: VisualDensity.adaptivePlatformDensity,
//           useMaterial3: true,
//         ),
//         home: const AuthCheckScreen(),
//         routes: {
//           '/login': (context) => const LoginScreen(),
//           '/signup': (context) => const SignupScreen(),
//           '/home': (context) => const HomeScreen(),
//           '/verify-email': (context) {
//             final email = ModalRoute.of(context)!.settings.arguments as String?;
//             return VerifyEmailScreen(email: email ?? '');
//           },
//           '/test-series': (context) => const TestSeriesScreen(),
//           '/category': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return CategoryScreen(categoryId: args['categoryId']);
//           },
//           '/test': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return TestScreen(topicId: args['topicId']);
//           },
//         },
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
//
// class AuthCheckScreen extends StatefulWidget {
//   const AuthCheckScreen({super.key});
//
//   @override
//   State<AuthCheckScreen> createState() => _AuthCheckScreenState();
// }
//
// class _AuthCheckScreenState extends State<AuthCheckScreen> with WidgetsBindingObserver {
//   bool _isChecking = true;
//   late final StreamSubscription<AuthState> _authSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _checkAuthAndNavigate();
//
//     // Listen for auth state changes including email confirmation
//     _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
//       final AuthChangeEvent event = data.event;
//       if (event == AuthChangeEvent.signedIn && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       } else if (event == AuthChangeEvent.userUpdated && mounted) {
//         // Handle email verification
//         _checkAuthStatus();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _authSubscription.cancel();
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       _checkAuthStatus();
//     }
//   }
//
//   Future<void> _checkAuthStatus() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//       if (isVerified && mounted) {
//         // Navigator.pushReplacementNamed(context, '/home');
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>HomeScreen()));
//       }
//     }
//   }
//
//   Future<void> _checkAuthAndNavigate() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     await Future.delayed(const Duration(milliseconds: 500));
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//
//       if (isVerified) {
//         if (mounted) {
//           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>HomeScreen()));
//         }
//       } else {
//         if (mounted) {
//           Navigator.pushReplacementNamed(
//             context,
//             '/verify-email',
//             arguments: authProvider.user!.email,
//           );
//         }
//       }
//     } else {
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/login');
//       }
//     }
//
//     if (mounted) {
//       setState(() {
//         _isChecking = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isChecking) {
//       return const Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Checking authentication...'),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
// }
















//import 'package:flutter/material.dart';
//import 'package:provider/provider.dart';
//import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:test_app/provider/auth_provider.dart';
// import 'package:test_app/provider/category_provider.dart';
// import 'package:test_app/provider/test_series_provider.dart';
// import 'package:test_app/provider/test_provider.dart';
// import 'package:test_app/screens/VerifyEmailScreen.dart';
// import 'package:test_app/screens/login_screen.dart';
// import 'package:test_app/screens/home_screen.dart';
// import 'package:test_app/screens/signup_screen.dart';
// import 'package:test_app/screens/test_series_screen.dart';
// import 'package:test_app/screens/category_screen.dart';
// import 'package:test_app/screens/test_screen.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Supabase.initialize(
//     url: "https://eqnnneocoqzobdvyghma.supabase.co",
//     anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVxbm5uZW9jb3F6b2JkdnlnaG1hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4OTE4OTAsImV4cCI6MjA2ODQ2Nzg5MH0.l7_A_3TtNtbSsdQeL88tFnS9GC_UrUKqoA_0smf4NgQ",
//   );
//
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(create: (_) => TestSeriesProvider()),
//         ChangeNotifierProvider(create: (_) => CategoryProvider()),
//         ChangeNotifierProvider(create: (_) => TestProvider()),
//       ],
//       child: MaterialApp(
//         title: 'Test Series App',
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//           visualDensity: VisualDensity.adaptivePlatformDensity,
//           useMaterial3: true,
//         ),
//         home: const AuthCheckScreen(),
//         routes: {
//           '/login': (context) => const LoginScreen(),
//           '/signup': (context) => const SignupScreen(),
//           '/home': (context) => const HomeScreen(),
//           '/verify-email': (context) {
//             final email = ModalRoute.of(context)!.settings.arguments as String?;
//             return VerifyEmailScreen(email: email ?? '');
//           },
//           '/test-series': (context) => const TestSeriesScreen(),
//           '/category': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return CategoryScreen(categoryId: args['categoryId']);
//           },
//           '/test': (context) {
//             final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
//             return TestScreen(topicId: args['topicId']);
//           },
//         },
//         debugShowCheckedModeBanner: false,
//       ),
//     );
//   }
// }
//
// class AuthCheckScreen extends StatefulWidget {
//   const AuthCheckScreen({super.key});
//
//   @override
//   State<AuthCheckScreen> createState() => _AuthCheckScreenState();
// }
//
// class _AuthCheckScreenState extends State<AuthCheckScreen> with WidgetsBindingObserver {
//   bool _isChecking = true;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _checkAuthAndNavigate();
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     // Handle app coming to foreground (e.g., from email app)
//     if (state == AppLifecycleState.resumed) {
//       _checkAuthStatus();
//     }
//   }
//
//   Future<void> _checkAuthStatus() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     if (authProvider.user != null) {
//       final isVerified = await authProvider.checkEmailVerification();
//       if (isVerified && mounted) {
//         Navigator.pushReplacementNamed(context, '/home');
//       }
//     }
//   }
//
//   Future<void> _checkAuthAndNavigate() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     await authProvider.checkAuth();
//
//     // Wait a bit to ensure auth state is stable
//     await Future.delayed(const Duration(milliseconds: 500));
//
//     if (authProvider.user != null) {
//       // Check if email is verified
//       final isVerified = await authProvider.checkEmailVerification();
//
//       if (isVerified) {
//         // Email verified, go to home
//         if (mounted) {
//           Navigator.pushReplacementNamed(context, '/home');
//         }
//       } else {
//         // User exists but not verified - go to verify email screen
//         if (mounted) {
//           Navigator.pushReplacementNamed(
//               context,
//               '/verify-email',
//               arguments: authProvider.user!.email
//           );
//         }
//       }
//     } else {
//       // No user, go to login
//       if (mounted) {
//         Navigator.pushReplacementNamed(context, '/login');
//       }
//     }
//
//     if (mounted) {
//       setState(() {
//         _isChecking = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isChecking) {
//       return const Scaffold(
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(height: 16),
//               Text('Checking authentication...'),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return const SizedBox.shrink();
//   }
// }