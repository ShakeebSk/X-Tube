// // import 'package:flutter/material.dart';
// // // import 'package:frontend/pages/auth/signup_page.dart';
// // import 'package:frontend/pages/auth/login_page.dart';

// // void main() {
// //   runApp(const MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'X-Tube',
// //       debugShowCheckedModeBanner: false,
// //       theme: ThemeData.dark().copyWith(
// //         scaffoldBackgroundColor: Colors.black, // background of all screens
// //         primaryColor: Colors.white,
// //         elevatedButtonTheme: ElevatedButtonThemeData(
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: Colors.grey[900],
// //             minimumSize: Size(double.infinity, 60),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(12),
// //             ),
// //           ),
// //         ),
// //         inputDecorationTheme: InputDecorationTheme(
// //           filled: true,
// //           fillColor: Colors.grey[900], // input box color
// //           contentPadding: const EdgeInsets.all(27),
// //           enabledBorder: OutlineInputBorder(
// //             borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
// //             borderRadius: BorderRadius.all(Radius.circular(12)),
// //           ),
// //           focusedBorder: OutlineInputBorder(
// //             borderSide: const BorderSide(color: Colors.white, width: 2.5),
// //             borderRadius: BorderRadius.all(Radius.circular(12)),
// //           ),
// //           hintStyle: const TextStyle(color: Colors.grey),
// //           labelStyle: const TextStyle(color: Colors.white70),
// //         ),
// //         textTheme: const TextTheme(bodyMedium: TextStyle(color: Colors.white)),
// //       ),
// //       // home: const SignupPage(),
// //       home: LoginPage(),
// //     );
// //   }
// // }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/auth/auth_cubit.dart';
import 'package:frontend/cubits/upload_video/upload_video_cubit.dart';
// import 'package:frontend/pages/auth/login_page.dart';
import 'package:frontend/pages/auth/signup_page.dart';
import 'package:frontend/pages/home/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => UploadVideoCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
    context.read<AuthCubit>().isAuthenticated();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _toggleTheme() async {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'X-Tube',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // 🌞 LIGHT THEME
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        primaryColor: Colors.black,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.all(27),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300, width: 2),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(
              color: Color.fromARGB(255, 255, 0, 0),
              width: 2.5,
            ),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          hintStyle: const TextStyle(color: Color.fromARGB(255, 205, 202, 202)),
          labelStyle: const TextStyle(color: Colors.black87),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black),
          titleMedium: TextStyle(color: Colors.black),
        ),
      ),

      // 🌑 DARK THEME
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[900],
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[900],
          contentPadding: const EdgeInsets.all(27),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
            borderRadius: const BorderRadius.all(Radius.circular(12)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white, width: 2.5),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          hintStyle: const TextStyle(color: Colors.grey),
          labelStyle: const TextStyle(color: Colors.white70),
        ),

        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          titleMedium: TextStyle(color: Colors.white),
        ),
      ),

      // Start from Login Page
      home: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthInitial) {
            return SignupPage(
              isDarkMode: isDarkMode,
              onThemeToggle: _toggleTheme,
            );
          } else if (state is AuthLoginSuccess) {
            return HomePage();
          } else if (state is AuthError) {
            return Center(child: Text(state.error));
          }
          return SizedBox();
        },
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// // import 'package:frontend/pages/auth/login_page.dart';
// import 'package:frontend/pages/auth/signup_page.dart';
// import 'package:frontend/theme/theme_provider.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatefulWidget {
//   const MyApp({super.key});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   bool _isDarkMode = true;

//   void toggleTheme() {
//     setState(() {
//       _isDarkMode = !_isDarkMode;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'X-Tube',
//       debugShowCheckedModeBanner: false,
//       theme: _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
//       home: SignupPage(onToggleTheme: toggleTheme, isDarkMode: _isDarkMode),
//     );
//   }
// }
