import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:todolist/common/common.dart';
import 'package:todolist/config/app_theme.dart';
import 'package:todolist/config/validator.dart';
import 'package:todolist/pages/auth/sign_up.dart';
import 'package:todolist/pages/notes/home_screen.dart';
import 'package:todolist/utils/auth_service.dart';

import '../../utils/helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String route = "/login";

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool busy = false;
  bool obscurePassword = true;
  String? error;

  final authService = AuthService();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Widget _chakraButton(
    BuildContext ctx, {
    required String label,
    required String emoji,
    required List<Color> aura,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.edge),
          gradient: LinearGradient(
            colors: [aura.first.withOpacity(.18), aura.last.withOpacity(.10)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: aura.last.withOpacity(.18),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.gold),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Welcome back!',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),

                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey.shade500),
                      ),
                      hintText: 'example@domain.com',
                      hintStyle: TextStyle(color: Colors.grey.shade700),
                    ),
                    validator: Validator.validateEmail,
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey.shade500),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      /*  if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }*/
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),

                  SizedBox(
                    width: MediaQuery.sizeOf(context).width,
                    child: ElevatedButton(
                      onPressed: busy
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }

                              setState(() {
                                busy = true;
                                error = null;
                              });

                              try {
                                Helper().hideKeyBoard(context);

                                await authService.signInWithEmail(
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );

                                nextRoute(
                                  HomeScreen.route,
                                  isClearBackRoutes: true,
                                );
                              } on FirebaseAuthException catch (e) {
                                String errorMessage;
                                switch (e.code) {
                                  case 'user-not-found':
                                    errorMessage =
                                        'No account found with this email.';
                                    break;
                                  case 'wrong-password':
                                    errorMessage =
                                        'Incorrect password. Please try again.';
                                    break;
                                  case 'invalid-email':
                                    errorMessage =
                                        'Please enter a valid email address.';
                                    break;
                                  case 'user-disabled':
                                    errorMessage =
                                        'This account has been disabled.';
                                    break;
                                  case 'too-many-requests':
                                    errorMessage =
                                        'Too many attempts. Please try again later.';
                                    break;
                                  case 'operation-not-allowed':
                                    errorMessage =
                                        'Sign-in with email is not enabled.';
                                    break;
                                  case 'invalid-credential':
                                    errorMessage =
                                        'The email or password is incorrect.';
                                    break;
                                  default:
                                    errorMessage =
                                        'Something went wrong. Please try again.';
                                }
                                setState(() => error = errorMessage);
                              } catch (e) {
                                setState(() {
                                  error =
                                      'An unexpected error occurred. Please check your connection.';
                                });
                              } finally {
                                setState(() => busy = false);
                              }
                            },
                      child: busy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Sign in',
                              style: TextStyle(color: AppTheme.bg),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    icon: const Icon(Icons.g_mobiledata),
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() {
                              busy = true;
                              error = null;
                            });
                            try {
                              Helper().hideKeyBoard(context);

                              await authService.signInWithGoogle();
                              nextRoute(
                                HomeScreen.route,
                                isClearBackRoutes: true,
                              );
                            } catch (e) {
                              setState(() => error = e.toString());
                            } finally {
                              setState(() => busy = false);
                            }
                          },
                    label: const Text('Continue with Google'),
                  ),
                  const SizedBox(height: 18),

                  TextButton(
                    onPressed: () {
                      nextRoute(RegisterScreen.route);
                    },
                    child: const Text('Create an account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
