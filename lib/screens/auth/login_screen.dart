import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  String _error = '';
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _error = '');

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Please enter a valid email address');
      return;
    }
    if (password.isEmpty || password.length < 4) {
      setState(() => _error = 'Password must be at least 4 characters');
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = context.read<AuthProvider>();
      final result = await auth.loginWithEmail(email, password);
      if (result['success'] != true && mounted) {
        setState(() => _error = result['message'] ?? 'Login failed. Please try again.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://i.pinimg.com/736x/28/d1/2c/28d12cccc6b6744d2727296abe3f032e.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.darkBg),
          ),
          Container(color: Colors.black.withValues(alpha: 0.55)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo
                                Container(
                                  width: 130, height: 130,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(25),
                                    boxShadow: mediumShadow,
                                  ),
                                  child: Center(
                                    child: Image.asset('assets/images/logo.png', width: 100, height: 100),
                                  ),
                                ),
                                const SizedBox(height: 40),
                                // Title
                                RichText(
                                  textAlign: TextAlign.center,
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontSize: 38, fontWeight: FontWeight.w900, color: AppColors.white,
                                      letterSpacing: 1.5,
                                      shadows: [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 10)],
                                    ),
                                    children: [
                                      TextSpan(text: 'THAMBI '),
                                      TextSpan(text: 'ORU TEA', style: TextStyle(color: AppColors.secondary)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(width: 60, height: 3, decoration: BoxDecoration(
                                  color: AppColors.secondary, borderRadius: BorderRadius.circular(2),
                                )),
                                const SizedBox(height: 8),
                                Text(
                                  'EMPLOYEE',
                                  style: TextStyle(fontSize: 14, color: AppColors.secondary.withValues(alpha: 0.9), fontWeight: FontWeight.w800, letterSpacing: 4),
                                ),
                                const SizedBox(height: 30),
                                Text(
                                  'Login with your email and password',
                                  style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 30),
                                // Email input
                                Container(
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    border: Border.all(
                                      color: _error.isNotEmpty && _emailController.text.isEmpty
                                          ? AppColors.error
                                          : Colors.white.withValues(alpha: 0.25),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Row(
                                    children: [
                                      const SizedBox(width: 18),
                                      Icon(Icons.email_outlined, color: Colors.white.withValues(alpha: 0.7), size: 22),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _emailController,
                                          keyboardType: TextInputType.emailAddress,
                                          style: const TextStyle(fontSize: 16, color: AppColors.white, fontWeight: FontWeight.w500),
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            hintText: 'Email Address',
                                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                                          ),
                                          onChanged: (_) => setState(() => _error = ''),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                // Password input
                                Container(
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    border: Border.all(
                                      color: _error.isNotEmpty && _passwordController.text.isEmpty
                                          ? AppColors.error
                                          : Colors.white.withValues(alpha: 0.25),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Row(
                                    children: [
                                      const SizedBox(width: 18),
                                      Icon(Icons.lock_outline, color: Colors.white.withValues(alpha: 0.7), size: 22),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          controller: _passwordController,
                                          obscureText: _obscurePassword,
                                          style: const TextStyle(fontSize: 16, color: AppColors.white, fontWeight: FontWeight.w500),
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            hintText: 'Password',
                                            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                                          ),
                                          onChanged: (_) => setState(() => _error = ''),
                                          onSubmitted: (_) => _handleLogin(),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                                        child: Padding(
                                          padding: const EdgeInsets.only(right: 15),
                                          child: Icon(
                                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                            color: Colors.white.withValues(alpha: 0.6),
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_error.isNotEmpty) Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(_error, style: const TextStyle(color: Color(0xFFFFCDD2), fontSize: 13, fontWeight: FontWeight.w600)),
                                ),
                                const SizedBox(height: 20),
                                // Login button
                                SizedBox(
                                  width: double.infinity, height: 60,
                                  child: ElevatedButton.icon(
                                    onPressed: _loading ? null : _handleLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: AppColors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                      elevation: 6,
                                    ),
                                    icon: _loading
                                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                                        : const Icon(Icons.login, size: 22),
                                    label: Text(_loading ? 'Logging in...' : 'Login',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Footer
                  Padding(
                    padding: const EdgeInsets.only(bottom: 25),
                    child: Column(
                      children: [
                        Text('By continuing, you agree to our',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              child: const Text('Terms of Service', style: TextStyle(color: AppColors.secondary, fontSize: 14, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: AppColors.secondary)),
                            ),
                            Text(' & ', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                            GestureDetector(
                              child: const Text('Privacy Policy', style: TextStyle(color: AppColors.secondary, fontSize: 14, fontWeight: FontWeight.w700, decoration: TextDecoration.underline, decorationColor: AppColors.secondary)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
