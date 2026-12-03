// // import 'package:flutter/material.dart';
// // import 'package:frontend/pages/auth/login_page.dart';

// // class SignupPage extends StatefulWidget {
// //   static route() => MaterialPageRoute(builder: (context) => const SignupPage());
// //   const SignupPage({super.key});

// //   @override
// //   State<SignupPage> createState() => _SignupPageState();
// // }

// // class _SignupPageState extends State<SignupPage> {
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
// //               "Sign Up",
// //               style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
// //             ),
// //             const SizedBox(height: 30),
// //             TextFormField(decoration: const InputDecoration(hintText: 'Name')),
// //             const SizedBox(height: 20),
// //             TextFormField(decoration: const InputDecoration(hintText: 'Email')),
// //             const SizedBox(height: 20),
// //             TextFormField(
// //               decoration: const InputDecoration(hintText: 'Password'),
// //             ),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: () {
// //                 // handle signup
// //               },
// //               child: const Text(
// //                 "SIGN UP",
// //                 style: TextStyle(fontSize: 20, color: Colors.white),
// //               ),
// //             ),
// //             const SizedBox(height: 20),
// //             GestureDetector(
// //               onTap: () {
// //                 // Navigate to login page
// //                 Navigator.of(context).push(LoginPage.route());
// //               },
// //               child: RichText(
// //                 text: TextSpan(
// //                   text: "Already have an account? ",
// //                   style: Theme.of(context).textTheme.titleMedium,
// //                   children: [
// //                     TextSpan(
// //                       text: "Sign In",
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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/auth/auth_cubit.dart';
import 'package:frontend/pages/auth/confirm_signupage.dart';
import 'package:frontend/pages/auth/login_page.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/utils/utils.dart';

class SignupPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const SignupPage({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  static route(bool isDarkMode, VoidCallback onThemeToggle) =>
      MaterialPageRoute(
        builder: (context) =>
            SignupPage(isDarkMode: isDarkMode, onThemeToggle: onThemeToggle),
      );

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  // final AuthService authService = AuthService();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // void signup() async {
  //   if (formKey.currentState!.validate()) {
  //     try {
  //       final res = await authService.signUpUser(
  //         name: nameController.text.trim(),
  //         email: emailController.text.trim(),
  //         password: passwordController.text.trim(),
  //       );
  //       showSnackBar(res, context);
  //       Navigator.push(
  //         context,
  //         ConfirmSignupage.route(
  //           widget.isDarkMode,
  //           widget.onThemeToggle,
  //           emailController.text.trim(),
  //         ),
  //       );
  //     } catch (e) {
  //       showSnackBar(e.toString(), context);
  //     }
  //   }
  // }

  void signup() async {
    if (formKey.currentState!.validate()) {
      context.read<AuthCubit>().signUpUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign Up"),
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
          if (state is AuthSignupSuccess) {
            showSnackBar(state.message, context);
            Navigator.push(
              context,
              ConfirmSignupage.route(
                widget.isDarkMode,
                widget.onThemeToggle,
                emailController.text.trim(),
              ),
            );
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
                    "Sign Up",
                    style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(hintText: 'Name'),
                    validator: (value) {
                      if (value != null && value.trim().isEmpty) {
                        return "Field cannot be empty!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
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
                    onPressed: signup,
                    child: const Text(
                      "SIGN UP",
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        LoginPage.route(
                          widget.isDarkMode,
                          widget.onThemeToggle,
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: Theme.of(context).textTheme.titleMedium,
                        children: [
                          TextSpan(
                            text: "Sign In",
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        ConfirmSignupage.route(
                          widget.isDarkMode,
                          widget.onThemeToggle,
                          emailController.text.trim(),
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: "Did'nt verfied an account? ",
                        style: Theme.of(context).textTheme.titleMedium,
                        children: [
                          TextSpan(
                            text: "Confirm Signup",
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
// import 'package:frontend/pages/auth/login_page.dart';

// class SignupPage extends StatelessWidget {
//   final VoidCallback onToggleTheme;
//   final bool isDarkMode;

//   const SignupPage({super.key, required this.onToggleTheme, required this.isDarkMode});

//   static route(VoidCallback toggleTheme, bool isDarkMode) =>
//       MaterialPageRoute(builder: (context) => LoginPage(onToggleTheme: toggleTheme, isDarkMode: isDarkMode));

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
//               "Sign Up",
//               style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 30),
//             TextFormField(decoration: const InputDecoration(hintText: 'Name')),
//             const SizedBox(height: 20),
//             TextFormField(decoration: const InputDecoration(hintText: 'Email')),
//             const SizedBox(height: 20),
//             TextFormField(decoration: const InputDecoration(hintText: 'Password')),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {},
//               child: const Text(
//                 "SIGN UP",
//                 style: TextStyle(fontSize: 20, color: Colors.white),
//               ),
//             ),
//             const SizedBox(height: 20),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(context).push(LoginPage.route(onToggleTheme, isDarkMode));
//               },
//               child: RichText(
//                 text: TextSpan(
//                   text: "Already have an account? ",
//                   style: Theme.of(context).textTheme.titleMedium,
//                   children: [
//                     TextSpan(
//                       text: "Sign In",
//                       style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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
