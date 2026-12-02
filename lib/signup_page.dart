import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth_service.dart';
import 'backend_sync_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  int _signupType = 0;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isLoading = false;
  bool _otpSent = false;
  bool _phoneVerified = false;
  bool _isAuthBusy = false;
  // FIX: track OTP text length in state so button reacts reactively
  int _otpLength = 0;

  String? _verificationId;

  bool isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  void _handleEmailSignup() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar("All fields are required");
      return;
    }

    if (!isValidEmail(email)) {
      _showSnackBar("Invalid email address");
      return;
    }

    if (password.length < 6) {
      _showSnackBar("Password must be at least 6 characters");
      return;
    }

    setState(() {
      _isLoading = true;
      _isAuthBusy = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);

      await authService.signUpWithEmailPassword(
        email: email,
        password: password,
        name: name,
      );

      final user = authService.currentUser;
      if (user != null) {
        // FIX: null-safe token fetch without force unwrap
        final token = await user.getIdToken();
        if (token != null) await BackendSyncService.sendToken(token, name);
      }

      await authService.sendEmailVerification();

      if (!mounted) return;
      _showSnackBar("Account created! Verification link sent to $email");
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      // FIX: cleaner error message (strip Firebase prefix)
      _showSnackBar(e.toString().split('] ').last);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isAuthBusy = false;
        });
      }
    }
  }

  void _sendOtp() async {
    final phoneText = _phoneController.text.trim();

    if (phoneText.length != 10) {
      _showSnackBar("Enter valid 10-digit phone number");
      return;
    }

    final phone = "+91$phoneText";
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.sendOtp(phone, (verificationId) {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _otpSent = true;
        });
      });
      if (!mounted) return;
      _showSnackBar("OTP Sent");
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Failed to send OTP");
    }
  }

  void _verifyOtp() async {
    final otp = _otpController.text.trim();
    if (_verificationId == null || otp.length != 6) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    try {
      await authService.verifyOtp(_verificationId!, otp);
      if (!mounted) return;
      setState(() => _phoneVerified = true);
      _showSnackBar("Phone Verified Successfully");
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Invalid OTP");
    }
  }

  void _phoneSignup() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showSnackBar("Enter your name");
      return;
    }

    if (!_phoneVerified) {
      _showSnackBar("Please verify your phone number first");
      return;
    }

    setState(() {
      _isLoading = true;
      _isAuthBusy = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final user = authService.currentUser;
      if (user != null) {
        // FIX: null-safe token fetch
        final token = await user.getIdToken();
        if (token != null) await BackendSyncService.sendToken(token, name);
      }

      if (!mounted) return;
      _showSnackBar("Signup Successful");
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar("Signup failed. Try again.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isAuthBusy = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Icon(
                    Icons.person_add_alt_1,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Join Us Today",
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Continue your learning journey with us.",
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Toggle Email / Phone
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ToggleButtons(
                      isSelected: [_signupType == 0, _signupType == 1],
                      onPressed: (index) {
                        setState(() {
                          _signupType = index;
                          _otpSent = false;
                          _phoneVerified = false;
                          _otpLength = 0;
                        });
                      },
                      borderRadius: BorderRadius.circular(30),
                      selectedColor: Colors.white,
                      fillColor: const Color(0xFFFF4D6D),
                      color: Colors.white70,
                      constraints: const BoxConstraints(
                        minWidth: 120,
                        minHeight: 40,
                      ),
                      children: const [Text("Email"), Text("Phone")],
                    ),
                  ),

                  const SizedBox(height: 20),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: SizedBox(
                      key: ValueKey(_signupType),
                      height: 260,
                      child: _signupType == 0
                          ? Column(
                        children: [
                          _buildField(
                            _nameController,
                            "Full Name",
                            Icons.person_outline,
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            _emailController,
                            "Email Address",
                            Icons.email_outlined,
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            _passwordController,
                            "Password",
                            Icons.lock_outline,
                            obscure: true,
                          ),
                        ],
                      )
                          : Column(
                        children: [
                          _buildField(
                            _nameController,
                            "Full Name",
                            Icons.person_outline,
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            _phoneController,
                            "Phone Number",
                            Icons.phone,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),
                          _otpSent
                              ? Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _otpController,
                                  keyboardType:
                                  TextInputType.number,
                                  maxLength: 6,
                                  // FIX: update _otpLength in state so
                                  // Verify button enables reactively
                                  onChanged: (val) => setState(
                                        () => _otpLength = val.length,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                  ),
                                  decoration: const InputDecoration(
                                    counterText: "",
                                    labelText: "OTP",
                                    labelStyle: TextStyle(
                                      color: Colors.white70,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white10,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.all(
                                        Radius.circular(15),
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                // FIX: now uses _otpLength from state
                                onPressed: _otpLength == 6
                                    ? _verifyOtp
                                    : null,
                                child: const Text("Verify"),
                              ),
                            ],
                          )
                              : ElevatedButton(
                            onPressed: _sendOtp,
                            child: const Text("Send OTP"),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isLoading
                          ? null
                          : (_signupType == 0
                          ? _handleEmailSignup
                          : (_phoneVerified ? _phoneSignup : null)),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                        _signupType == 0
                            ? "Verify Email & Sign Up"
                            : "OTP Verify and Sign Up",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(color: Colors.white),
                      ),
                      TextButton(
                        onPressed: _isAuthBusy
                            ? null
                            : () {
                          Navigator.pushReplacementNamed(
                            context,
                            '/login',
                          );
                        },
                        child: Text(
                          "Login",
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
      TextEditingController c,
      String label,
      IconData icon, {
        bool obscure = false,
        TextInputType? keyboardType,
      }) {
    return TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}