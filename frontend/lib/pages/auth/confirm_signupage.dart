import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/cubits/auth/auth_cubit.dart';
import 'package:frontend/pages/auth/login_page.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/utils/utils.dart';

class ConfirmSignupage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const ConfirmSignupage({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
    required this.email,
  });

  final String email;
  static route(bool isDarkMode, VoidCallback onThemeToggle, String email) =>
      MaterialPageRoute(
        builder: (context) => ConfirmSignupage(
          isDarkMode: isDarkMode,
          onThemeToggle: onThemeToggle,
          email: email,
        ),
      );

  @override
  State<ConfirmSignupage> createState() => _ConfirmSignupageState();
}

class _ConfirmSignupageState extends State<ConfirmSignupage> {
  bool _canResend = true;
  int _remainingSeconds = 0;

  void startResendTimer() {
    setState(() {
      _canResend = false;
      _remainingSeconds = 30;
    });
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_remainingSeconds > 1) {
        setState(() {
          _remainingSeconds--;
        });
        return true;
      } else {
        setState(() {
          _canResend = true;
        });
        return false;
      }
    });
  }

  void resendOtp() async {
    try {
      final res = await authService.resendOtp(
        email: emailController.text.trim(),
      );
      showSnackBar(res, context);
      startResendTimer();
    } catch (e) {
      showSnackBar(e.toString(), context);
    }
  }

  late TextEditingController emailController;
  final otpController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    super.dispose();
  }

  // void confirmsignup() async {
  //   if (formKey.currentState!.validate()) {
  //     try {
  //       final res = await authService.confirmSignUpUser(
  //         email: emailController.text.trim(),
  //         otp: otpController.text.trim(),
  //       );
        // if (res.contains("already confirmed")) {
        //   showSnackBar(
        //     "Your account is already verified. Please log in.",
        //     context,
        //   );
        //   Navigator.push(
        //     context,
        //     LoginPage.route(widget.isDarkMode, widget.onThemeToggle),
        //   );
  //       } else {
  //         showSnackBar(res, context);
  //       }
  //     } catch (e) {
  //       showSnackBar(e.toString(), context);
  //     }
  //   }
  // }

  void confirmsignup() async {
    if (formKey.currentState!.validate()) {
      context.read<AuthCubit>().confirmSignUpUser(
        email: emailController.text.trim(),
        otp: otpController.text.trim(),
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
            Navigator.push(context, LoginPage.route(widget.isDarkMode, widget.onThemeToggle));
          }else if(state is AuthError){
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
                    "Confirm Sign Up",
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
                    controller: otpController,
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
                    onPressed: confirmsignup,
                    child: const Text(
                      "CONFIRM SIGN UP",
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _canResend ? resendOtp : null,
                    child: Text(
                      _canResend
                          ? "Didn’t receive OTP? Resend"
                          : "Resend OTP in $_remainingSeconds s",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: _canResend ? Colors.blue : Colors.grey,
                        fontWeight: FontWeight.bold,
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
