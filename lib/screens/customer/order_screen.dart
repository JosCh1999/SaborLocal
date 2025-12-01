import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/order_model.dart';
import '../../models/cart_model.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/custom_button.dart';

class OrderScreen extends StatefulWidget {
  final List<OrderItem> items;
  final double discountAmount;

  const OrderScreen({
    super.key,
    required this.items,
    this.discountAmount = 0.0,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specialInstructionsController = TextEditingController();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  String _orderType = OrderType.takeaway;
  DateTime? _scheduledTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _specialInstructionsController.dispose();
    super.dispose();
  }

  double get _subtotal {
    return widget.items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  double get _totalAmount {
    return _subtotal - widget.discountAmount;
  }

  Future<void> _selectScheduledTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    setState(() {
      _scheduledTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw 'Usuario no autenticado';

      final userData = await _authService.getUserData(user.uid);
      if (userData == null) throw 'Datos de usuario no encontrados';

      final order = OrderModel(
        id: const Uuid().v4(),
        userId: user.uid,
        userName: userData.name,
        userPhone: userData.phone,
        items: widget.items,
        totalAmount: _totalAmount,
        type: _orderType,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
        scheduledTime: _scheduledTime,
        specialInstructions:
            _specialInstructionsController.text.trim().isNotEmpty
            ? _specialInstructionsController.text.trim()
            : null,
        discountAmount: widget.discountAmount,
      );

      await _firestoreService.createOrder(order);

      if (!mounted) return;

      // Clear cart
      Provider.of<CartModel>(context, listen: false).clear();

      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(AppColors.successColor)),
              SizedBox(width: 8),
              Text('¡Pedido Realizado!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tu pedido ha sido recibido exitosamente.'),
              const SizedBox(height: 8),
              Text(
                'Total: ${currencyFormat.format(_totalAmount)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (_scheduledTime != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Hora programada: ${DateFormat('dd/MM/yyyy HH:mm').format(_scheduledTime!)}',
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to previous screen
                Navigator.of(context).pop(); // Go back to home
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear pedido: $e'),
          backgroundColor: const Color(AppColors.errorColor),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Realizar Pedido')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Items
              const Text(
                'Resumen del Pedido',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    return ListTile(
                      title: Text(item.dishName),
                      subtitle: Text('Cantidad: ${item.quantity}'),
                      trailing: Text(
                        currencyFormat.format(item.totalPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Order Type Selection
              const Text(
                'Tipo de Pedido',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Para Llevar'),
                      value: OrderType.takeaway,
                      groupValue: _orderType,
                      onChanged: (value) {
                        setState(() => _orderType = value!);
                      },
                      activeColor: const Color(AppColors.primaryColor),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text('Comer Aquí'),
                      value: OrderType.dineIn,
                      groupValue: _orderType,
                      onChanged: (value) {
                        setState(() => _orderType = value!);
                      },
                      activeColor: const Color(AppColors.primaryColor),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Scheduled Time
              const Text(
                'Hora de Entrega (Opcional)',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _selectScheduledTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Color(AppColors.primaryColor),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _scheduledTime == null
                            ? 'Seleccionar hora'
                            : DateFormat(
                                'dd/MM/yyyy HH:mm',
                              ).format(_scheduledTime!),
                        style: TextStyle(
                          fontSize: 16,
                          color: _scheduledTime == null
                              ? const Color(AppColors.textSecondary)
                              : const Color(AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Special Instructions
              const Text(
                'Instrucciones Especiales',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _specialInstructionsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ej: Sin cebolla, extra picante, etc.',
                ),
              ),

              const SizedBox(height: 32),

              // Total
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(AppColors.primaryColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (widget.discountAmount > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Subtotal:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            currencyFormat.format(_subtotal),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Descuento:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(AppColors.successColor),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '-${currencyFormat.format(widget.discountAmount)}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(AppColors.successColor),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total a Pagar:',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          currencyFormat.format(_totalAmount),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(AppColors.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Place Order Button
              CustomButton(
                text: 'Confirmar Pedido',
                onPressed: _placeOrder,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
