// // import 'package:flutter/material.dart';
// // import 'package:frontend/pages/auth/signup_page.dart';

// // class LoginPage extends StatefulWidget {
// //   static route() => MaterialPageRoute(builder: (context) => const LoginPage());
// //   const LoginPage({super.key});

// //   @override
// //   State<LoginPage> createState() => _LoginPageState();
// // }

// // class _LoginPageState extends State<LoginPage> {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Padding(
// //         padding: const EdgeInsets.all(15.0),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           crossAxisAlignment: CrossAxisAlignment.center,
// //           children: [
// //             const Text(
// //               "Login",
// //               style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
// //             ),
// //             const SizedBox(height: 30),
// //             TextFormField(decoration: const InputDecoration(hintText: 'Email')),
// //             const SizedBox(height: 20),
// //             TextFormField(decoration: const InputDecoration(hintText: 'Password')),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: () {
// //                 // handle login
// //               },
// //               child: const Text(
// //                 "LOGIN",
// //                 style: TextStyle(fontSize: 20, color: Colors.white),
// //               ),
// //             ),
// //             const SizedBox(height: 20),
// //             GestureDetector(
// //               onTap: () {
// //                 // Navigate to signup page
// //                 Navigator.of(context).push(SignupPage.route());
// //               },
// //               child: RichText(
// //                 text: TextSpan(
// //                   text: "Don't have an account? ",
// //                   style: Theme.of(context).textTheme.titleMedium,
// //                   children: [
// //                     TextSpan(
// //                       text: "Sign Up",
// //                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/auth/auth_cubit.dart';
import 'package:frontend/pages/auth/signup_page.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/utils/utils.dart';

// Login cred =eren.yeager.46t@gmail.com pass Test@User1
class LoginPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const LoginPage({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  static route(bool isDarkMode, VoidCallback onThemeToggle) =>
      MaterialPageRoute(
        builder: (context) =>
            LoginPage(isDarkMode: isDarkMode, onThemeToggle: onThemeToggle),
      );

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();

  @override
  void dispose() {
    // nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // void login() async {
  //   if (formKey.currentState!.validate()) {
  //     try {
  //       final res = await authService.loginUser(
  //         email: emailController.text.trim(),
  //         password: passwordController.text.trim(),
  //       );
  //       showSnackBar(res, context);
  //       // Navigator.push(
  //       //   context,
  //       //   ConfirmSignupage.route(
  //       //     widget.isDarkMode,
  //       //     widget.onThemeToggle,
  //       //     emailController.text.trim(),
  //       //   ),
  //       // );
  //     } catch (e) {
  //       showSnackBar(e.toString(), context);
  //     }
  //   }
  // }

  void login() async {
    if (formKey.currentState!.validate()) {
      context.read<AuthCubit>().loginUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          // TODO: implement listener
          if (state is AuthLoginSuccess) {
            showSnackBar(state.message, context);
            // Navigator.push(context, ))
          } else if (state is AuthError) {
            showSnackBar(state.error, context);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return Center(child: CircularProgressIndicator.adaptive());
          }
          return Padding(
            padding: const EdgeInsets.all(15.0),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Login",
                    style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(hintText: 'Email'),
                    validator: (value) {
                      if (value != null && value.trim().isEmpty) {
                        return "Field cannot be empty!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    obscureText: true,
                    controller: passwordController,
                    decoration: const InputDecoration(hintText: 'Password'),
                    validator: (value) {
                      if (value != null && value.trim().isEmpty) {
                        return "Field cannot be empty!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: login,
                    child: const Text(
                      "LOGIN",
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        SignupPage.route(
                          widget.isDarkMode,
                          widget.onThemeToggle,
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ",
                        style: Theme.of(context).textTheme.titleMedium,
                        children: [
                          TextSpan(
                            text: "Sign Up",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:frontend/pages/auth/signup_page.dart';

// class LoginPage extends StatelessWidget {
//   final VoidCallback onToggleTheme;
//   final bool isDarkMode;

//   const LoginPage({
//     super.key,
//     required this.onToggleTheme,
//     required this.isDarkMode,
//   });

//   static route(VoidCallback toggleTheme, bool isDarkMode) => MaterialPageRoute(
//     builder: (context) =>
//         SignupPage(onToggleTheme: toggleTheme, isDarkMode: isDarkMode),
//   );

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("X-Tube"),
//         actions: [
//           IconButton(
//             onPressed: onToggleTheme,
//             icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(15.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               "Login",
//               style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 30),
//             TextFormField(decoration: const InputDecoration(hintText: 'Email')),
//             const SizedBox(height: 20),
//             TextFormField(
//               decoration: const InputDecoration(hintText: 'Password'),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(
//                   context,
//                 ).push(SignupPage.route(onToggleTheme, isDarkMode));
//               },
//               child: const Text(
//                 "LOGIN",
//                 style: TextStyle(fontSize: 20, color: Colors.white),
//               ),
//             ),
//             const SizedBox(height: 20),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(
//                   context,
//                 ).push(SignupPage.route(onToggleTheme, isDarkMode));
//               },
//               child: RichText(
//                 text: TextSpan(
//                   text: "Don't have an account? ",
//                   style: Theme.of(context).textTheme.titleMedium,
//                   children: [
//                     TextSpan(
//                       text: "Sign Up",
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
