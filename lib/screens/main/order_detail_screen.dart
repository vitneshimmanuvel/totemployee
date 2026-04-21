import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/user.dart';  
import '../../services/api_service.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late String _currentStatus;
  bool _loading = false;
  bool _showPaymentModal = false;
  bool _showQRModal = false;

  final List<String> statusFlow = ['pending', 'accepted', 'preparing', 'on_the_way', 'delivered'];

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.grey;
      case 'accepted': return Colors.blue;
      case 'preparing': return Colors.orange;
      case 'on_the_way': return Colors.indigo;
      case 'delivered': return Colors.green;
      default: return Colors.grey;
    }
  }

  String getStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'Pending';
      case 'accepted': return 'Accepted';
      case 'preparing': return 'Preparing';
      case 'on_the_way': return 'On The Way';
      case 'delivered': return 'Delivered';
      default: return status;
    }
  }

  Map<String, dynamic>? getNextStatusAction() {
    switch (_currentStatus) {
      case 'pending': return {'label': 'Accept Order', 'icon': Icons.check};
      case 'accepted': return {'label': 'Start Preparing', 'icon': Icons.local_cafe};
      case 'preparing': return {'label': 'Start Delivery', 'icon': Icons.pedal_bike};
      case 'on_the_way': return {'label': 'Mark Delivered', 'icon': Icons.done_all};
      default: return null;
    }
  }

  void handleUpdateStatus() async {
    final currentIndex = statusFlow.indexOf(_currentStatus);
    if (currentIndex >= statusFlow.length - 1) return;

    final nextStatus = statusFlow[currentIndex + 1];
    setState(() => _loading = true);

    Map<String, dynamic> res;
    if (nextStatus == 'accepted') {
      res = await ApiService.acceptOrder(widget.order.id);
    } else {
      res = await ApiService.updateOrderStatus(widget.order.id, nextStatus);
    }

    if (mounted) {
      setState(() {
        _loading = false;
        if (res['success'] == true) {
          _currentStatus = nextStatus;
          if (nextStatus == 'delivered') {
            _showPaymentModal = true;
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to update status. It may have been accepted by someone else.')));
          if (nextStatus == 'accepted') {
            // Already taken, so go back
            Navigator.pop(context, true); 
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextAction = getNextStatusAction();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.order.orderNumber.isNotEmpty ? 'Order #${widget.order.orderNumber}' : 'Order #${widget.order.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.white)),
        backgroundColor: AppColors.darkBg,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               
                _buildTimelineCard(),
                const SizedBox(height: 16),
               
                _buildCustomerCard(),
                const SizedBox(height: 16),
                
                _buildOrderItemsCard(),
                const SizedBox(height: 100), 
              ],
            ),
          ),
          
          if (nextAction != null && _currentStatus != 'delivered')
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : handleUpdateStatus,
                icon: _loading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : Icon(nextAction['icon'], color: Colors.white),
                label: Text(nextAction['label'], style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          
        
          if (_showPaymentModal) _buildPaymentModal(),
          if (_showQRModal) _buildQRModal(),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    double progress = statusFlow.indexOf(_currentStatus) / (statusFlow.length - 1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: smallShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Order Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${(progress * 100).toInt()}%', style: TextStyle(fontWeight: FontWeight.bold, color: getStatusColor(_currentStatus))),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              color: getStatusColor(_currentStatus),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: statusFlow.map((status) {
              bool isCompleted = statusFlow.indexOf(_currentStatus) >= statusFlow.indexOf(status);
              bool isCurrent = _currentStatus == status;
              return Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? getStatusColor(status) : Colors.grey.shade300,
                      border: isCurrent ? Border.all(color: Colors.black, width: 2) : null,
                    ),
                    child: isCompleted ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    getStatusLabel(status),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCompleted ? Colors.black : Colors.grey,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard() {
    final name = widget.order.customerName ?? 'Customer';
    final phone = widget.order.customerPhone ?? '';
    final address = widget.order.deliveryAddress ?? 'No address provided';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'C';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: smallShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Customer Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(backgroundColor: AppColors.primary, child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    if (phone.isNotEmpty) Text('+91 $phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              if (phone.isNotEmpty)
                IconButton(onPressed: () {}, icon: const Icon(Icons.call, color: Colors.green)),
            ],
          ),
          const Divider(height: 32),
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(address, style: const TextStyle(color: Colors.grey, fontSize: 14))),
            ],
          ),
          if (widget.order.paymentType != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.payment, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text('Payment: ${widget.order.paymentType}', style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderItemsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: smallShadow),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          ...widget.order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                  child: Text('${item.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(item.name, style: const TextStyle(fontSize: 16))),
                Text('₹${item.price * item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          )),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.grey)),
              Text('₹${widget.order.totalAmount}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppColors.primary)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPaymentModal() {
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet, size: 48, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('Collect Payment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Select payment method for ₹${widget.order.totalAmount}', style: const TextStyle(color: Colors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: AppColors.secondary), padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: () {
                      setState(() {
                        _showPaymentModal = false;
                        _showQRModal = true;
                      });
                    },
                    icon: const Icon(Icons.qr_code, color: AppColors.secondary),
                    label: const Text('UPI', style: TextStyle(color: Colors.black)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: Colors.green), padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: () {
                      setState(() => _showPaymentModal = false);
                      Navigator.pop(context); 
                    },
                    icon: const Icon(Icons.attach_money, color: Colors.green),
                    label: const Text('Cash', style: TextStyle(color: Colors.black)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQRModal() {
     return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Scan to Pay via UPI', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            
            Container(
              width: 200, height: 200, color: Colors.grey.shade200,
              alignment: Alignment.center,
              child: const Icon(Icons.qr_code_2, size: 100, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() => _showQRModal = false);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
              child: const Text('Payment Received', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
