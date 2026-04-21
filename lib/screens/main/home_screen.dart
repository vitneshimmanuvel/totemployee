import 'dart:async';
import 'package:flutter/material.dart';
import '../../widgets/safe_lottie.dart';
import '../../config/theme.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import 'order_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isOnline = false;

  bool _loading = true;
  List<Order> _availableOrders = [];
  
  // Refill timer
  int _refillTimerMinutes = 120; // default, fetched from admin settings
  DateTime? _shiftStartTime;
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  bool _timerExpired = false;

  @override
  void initState() {
    super.initState();
    _checkShiftStatus();
    _loadAvailableOrders();
    _fetchRefillTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchRefillTimer() async {
    final minutes = await ApiService.getRefillTimerMinutes();
    if (mounted) {
      setState(() => _refillTimerMinutes = minutes);
      // Recalculate remaining time if already online
      if (_isOnline && _shiftStartTime != null) {
        _startCountdown(_shiftStartTime!);
      }
    }
  }

  Future<void> _checkShiftStatus() async {
    try {
      final res = await ApiService.getShiftInfo();
      if (res['success'] == true && mounted) {
        final isOnline = res['data']['isOnline'] ?? false;
        DateTime? shiftStart;
        if (res['data']['shiftStart'] != null) {
          shiftStart = DateTime.parse(res['data']['shiftStart']);
        }
        setState(() {
          _isOnline = isOnline;
          _shiftStartTime = shiftStart;
        });
        if (isOnline && shiftStart != null) {
          _startCountdown(shiftStart);
        }
      }
    } catch (_) {}
  }

  void _startCountdown(DateTime shiftStart) {
    _countdownTimer?.cancel();
    _shiftStartTime = shiftStart;
    
    final totalSeconds = _refillTimerMinutes * 60;
    final elapsedSeconds = DateTime.now().difference(shiftStart).inSeconds;
    _remainingSeconds = totalSeconds - elapsedSeconds;
    
    if (_remainingSeconds <= 0) {
      setState(() {
        _remainingSeconds = 0;
        _timerExpired = true;
      });
      _showRefillAlert();
      return;
    }

    setState(() => _timerExpired = false);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _remainingSeconds--;
        if (_remainingSeconds <= 0) {
          _remainingSeconds = 0;
          _timerExpired = true;
          timer.cancel();
          _showRefillAlert();
        }
      });
    });
  }

  String _formatCountdown(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }

  double get _timerProgress {
    final total = _refillTimerMinutes * 60;
    if (total == 0) return 0;
    return (_remainingSeconds / total).clamp(0.0, 1.0);
  }

  Color get _timerColor {
    if (_timerExpired) return Colors.red;
    if (_remainingSeconds < 300) return Colors.red; // < 5 min
    if (_remainingSeconds < 900) return Colors.orange; // < 15 min
    return Colors.green;
  }

  void _showRefillAlert() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 28),
            const SizedBox(width: 8),
            const Text('Time to Refill!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Your shift timer has expired. Please return to headquarters to refill your tea supplies.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _returnToHQ();
              },
              icon: const Icon(Icons.store),
              label: const Text('Return to HQ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadAvailableOrders() async {
    setState(() => _loading = true);
    try {
      final orders = await ApiService.getActiveOrders(); 
      if (mounted) {
        setState(() {
          // Show ALL pending orders (not yet accepted by anyone)
          // Plus orders already accepted by THIS employee
          _availableOrders = orders;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _acceptOrder(Order order) async {
    final res = await ApiService.acceptOrder(order.id);
    if (mounted) {
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order Accepted! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
        _loadAvailableOrders(); // Refresh — accepted order disappears for others
        Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Order already taken by another employee'),
            backgroundColor: Colors.orange,
          ),
        );
        _loadAvailableOrders(); // Refresh to remove taken order
      }
    }
  }

  Future<void> toggleOnline(bool val) async {
    setState(() => _isOnline = val);
    final statusStr = val ? 'online' : 'offline';
    final res = await ApiService.updateStatus(statusStr);
    
    if (val && res['success'] == true && res['data']['shiftStartTime'] != null) {
      final shiftStart = DateTime.parse(res['data']['shiftStartTime']);
      _startCountdown(shiftStart);
      _loadAvailableOrders();
    } else {
      _countdownTimer?.cancel();
      setState(() {
        _remainingSeconds = 0;
        _timerExpired = false;
        _shiftStartTime = null;
      });
    }
  }

  Future<void> _returnToHQ() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Return to HQ', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to end your shift and return to headquarters for refilling?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('End Shift & Return'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final res = await ApiService.returnToHQ();
    if (res['success'] == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Returning to HQ. Good work! 🍵'),
          backgroundColor: Colors.green,
        ),
      );
      _countdownTimer?.cancel();
      setState(() {
        _isOnline = false;
        _shiftStartTime = null;
        _remainingSeconds = 0;
        _timerExpired = false;
        _availableOrders = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Employee Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Row(
            children: [
              Text(_isOnline ? 'Online' : 'Offline', 
                style: TextStyle(fontWeight: FontWeight.bold, color: _isOnline ? Colors.green : Colors.red),
              ),
              Switch(
                value: _isOnline,
                activeThumbColor: Colors.green,
                onChanged: _timerExpired ? null : toggleOnline,
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAvailableOrders,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ═══ Refill Timer Card ═══
              if (_isOnline)
                _buildTimerCard(),

              if (_isOnline) const SizedBox(height: 16),

              // ═══ Orders Section ═══
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('All Pending Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  if (_isOnline)
                    Text('${_availableOrders.where((o) => o.status == 'pending').length} available',
                      style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 12),

              if (!_isOnline)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.location_off, size: 60, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text('You are offline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        const Text('Go online to receive orders', style: TextStyle(color: AppColors.mediumGray)),
                      ],
                    ),
                  ),
                )
              else if (_loading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ))
              else if (_availableOrders.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const SafeLottie(asset: 'assets/animations/tea-preparing.json', width: 150, height: 150),
                        const SizedBox(height: 16),
                        const Text('No orders right now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        const Text('New orders will appear here automatically', style: TextStyle(color: AppColors.mediumGray)),
                      ],
                    ),
                  ),
                )
              else
                ..._availableOrders.map((order) => _buildOrderRequestCard(order)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _timerExpired 
              ? [Colors.red.shade700, Colors.red.shade900]
              : [AppColors.primary, AppColors.darkBg],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: mediumShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Timer circle
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: _timerProgress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        color: _timerExpired ? Colors.red.shade300 : Colors.white,
                      ),
                    ),
                    Icon(
                      _timerExpired ? Icons.warning_rounded : Icons.local_cafe,
                      color: Colors.white,
                      size: 28,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Timer text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _timerExpired ? 'REFILL NEEDED!' : 'Refill Timer',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _timerExpired 
                          ? 'Time expired'
                          : _formatCountdown(_remainingSeconds),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Total: ${_refillTimerMinutes}min shift',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Return button
              ElevatedButton.icon(
                onPressed: _returnToHQ,
                icon: const Icon(Icons.store, size: 16),
                label: Text(_timerExpired ? 'Return Now' : 'Return HQ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _timerExpired ? Colors.red : AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          
          // Progress bar
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _timerProgress,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              color: _timerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderRequestCard(Order order) {
    final isPending = order.status == 'pending';
    final isMyOrder = !isPending; // If not pending, it's already accepted by this employee
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: smallShadow,
        border: Border.all(
          color: isMyOrder 
              ? Colors.green.withValues(alpha: 0.5)
              : AppColors.secondary.withValues(alpha: 0.5),
          width: isMyOrder ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber.isNotEmpty 
                        ? 'Order #${order.orderNumber}' 
                        : 'Order #${order.id.substring(0, 8)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  if (order.customerName != null)
                    Text(order.customerName!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPending 
                      ? Colors.orange.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPending ? 'NEW' : order.statusDisplay,
                  style: TextStyle(
                    color: isPending ? Colors.orange : Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Expanded(child: Text(
                order.deliveryAddress ?? 'Location not set', 
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: order.items.map((i) => Text(
                    '${i.quantity}x ${i.name}', 
                    style: const TextStyle(fontSize: 14),
                  )).toList(),
                ),
              ),
              Text(
                '₹${order.totalAmount.toStringAsFixed(0)}', 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isPending && !_timerExpired)
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => _acceptOrder(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Accept Order', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          else if (isMyOrder)
            SizedBox(
              width: double.infinity,
              height: 45,
              child: OutlinedButton(
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)));
                  if (mounted) _loadAvailableOrders();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green,
                  side: const BorderSide(color: Colors.green),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Manage Order →', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          else if (_timerExpired)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Return to HQ to accept orders',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }
}
