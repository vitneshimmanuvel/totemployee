import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';

class OTPScreen extends StatefulWidget {
  const OTPScreen({super.key});
  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  bool _loading = false;
  int _timer = 30;
  bool _canResend = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  String _phoneNumber = '';
  String? _mockOTP;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _phoneNumber = args['phoneNumber'] ?? '';
      _mockOTP = args['mockOTP']?.toString();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _timer--;
        if (_timer <= 0) _canResend = true;
      });
      return _timer > 0;
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    for (var c in _controllers) { c.dispose(); }
    for (var f in _focusNodes) { f.dispose(); }
    super.dispose();
  }

  void _onOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    }
    if (index == 3 && value.isNotEmpty) {
      final otp = _controllers.map((c) => c.text).join();
      if (otp.length == 4) _verifyOTP(otp);
    }
  }

  void _onKeyPress(int index, KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  Future<void> _verifyOTP([String? otpStr]) async {
    final otp = otpStr ?? _controllers.map((c) => c.text).join();
    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter complete OTP')));
      return;
    }
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final success = await auth.verifyOTP(_phoneNumber, otp);
    if (mounted) {
      if (success) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid OTP')));
        for (var c in _controllers) { c.clear(); }
        _focusNodes[0].requestFocus();
      }
      setState(() => _loading = false);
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
          Container(color: Colors.black.withValues(alpha: 0.65)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 45, height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back, color: AppColors.white, size: 24),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Shield icon
                              Container(
                                width: 80, height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.1),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                                ),
                                child: const Icon(Icons.verified_user, size: 40, color: AppColors.white),
                              ),
                              const SizedBox(height: 20),
                              const Text('Verification', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.white)),
                              const SizedBox(height: 10),
                              Text('Enter the 4-digit code sent to', style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8))),
                              const SizedBox(height: 5),
                              Text('+91 $_phoneNumber', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE2F400))),
                              const SizedBox(height: 20),
                              // Mock OTP badge
                              if (_mockOTP != null) Container(
                                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                                  border: Border.all(color: const Color(0xFF4CAF50)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.info, size: 16, color: AppColors.white),
                                    const SizedBox(width: 8),
                                    Text('Test OTP: $_mockOTP', style: const TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.bold, fontSize: 14)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),
                              // OTP inputs
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(4, (i) => Container(
                                  width: 65, height: 65,
                                  margin: const EdgeInsets.symmetric(horizontal: 7),
                                  decoration: BoxDecoration(
                                    color: _controllers[i].text.isNotEmpty
                                        ? const Color(0xFFE2F400).withValues(alpha: 0.1)
                                        : Colors.white.withValues(alpha: 0.1),
                                    border: Border.all(
                                      color: _controllers[i].text.isNotEmpty
                                          ? const Color(0xFFE2F400)
                                          : Colors.white.withValues(alpha: 0.3),
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: KeyboardListener(
                                    focusNode: FocusNode(),
                                    onKeyEvent: (event) => _onKeyPress(i, event),
                                    child: TextField(
                                      controller: _controllers[i],
                                      focusNode: _focusNodes[i],
                                      keyboardType: TextInputType.number,
                                      maxLength: 1,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.white),
                                      decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                                      onChanged: (v) {
                                        setState(() {});
                                        _onOtpChanged(v, i);
                                      },
                                    ),
                                  ),
                                )),
                              ),
                              const SizedBox(height: 40),
                              // Verify button
                              SizedBox(
                                width: double.infinity, height: 65,
                                child: ElevatedButton.icon(
                                  onPressed: _loading ? null : () => _verifyOTP(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                    elevation: 3,
                                  ),
                                  icon: _loading
                                      ? Lottie.asset('assets/animations/Time.json', width: 40, height: 40, fit: BoxFit.contain)
                                      : const Icon(Icons.check_circle, size: 22),
                                  label: const Text('Verify & Continue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 25),
                              // Resend
                              if (!_canResend)
                                RichText(text: TextSpan(
                                  style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.7)),
                                  children: [
                                    const TextSpan(text: 'Resend code in '),
                                    TextSpan(text: '${_timer}s', style: const TextStyle(color: Color(0xFFE2F400), fontWeight: FontWeight.bold)),
                                  ],
                                ))
                              else
                                GestureDetector(
                                  onTap: () {
                                    for (var c in _controllers) { c.clear(); }
                                    setState(() { _timer = 30; _canResend = false; });
                                    _startTimer();
                                    _focusNodes[0].requestFocus();
                                  },
                                  child: RichText(text: const TextSpan(
                                    children: [
                                      TextSpan(text: "Didn't receive code? ", style: TextStyle(color: Colors.white70, fontSize: 15)),
                                      TextSpan(text: 'Resend OTP', style: TextStyle(color: Color(0xFFE2F400), fontWeight: FontWeight.bold, fontSize: 15, decoration: TextDecoration.underline, decorationColor: Color(0xFFE2F400))),
                                    ],
                                  )),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Security footer
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock, size: 14, color: Colors.white.withValues(alpha: 0.6)),
                        const SizedBox(width: 6),
                        Text('Secure 256-bit SSL encrypted connection', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5))),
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
