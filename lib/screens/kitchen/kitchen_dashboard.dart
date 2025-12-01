import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../models/reservation_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/loading_indicator.dart';
import '../auth/login_screen.dart';

// HU-E2: Kitchen - Unified queue for orders and reservations
class KitchenDashboard extends StatefulWidget {
  const KitchenDashboard({super.key});

  @override
  State<KitchenDashboard> createState() => _KitchenDashboardState();
}

class _KitchenDashboardState extends State<KitchenDashboard> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  String _filter = 'all'; // 'all', 'orders', 'reservations'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Cocina'),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
            onSelected: (value) async {
              if (value == 'logout') {
                await _authService.signOut();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Todos'),
                  selected: _filter == 'all',
                  onSelected: (selected) {
                    setState(() => _filter = 'all');
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Pedidos'),
                  selected: _filter == 'orders',
                  onSelected: (selected) {
                    setState(() => _filter = 'orders');
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Reservas'),
                  selected: _filter == 'reservations',
                  onSelected: (selected) {
                    setState(() => _filter = 'reservations');
                  },
                ),
              ],
            ),
          ),

          // Unified Queue
          Expanded(child: _buildUnifiedQueue()),
        ],
      ),
    );
  }

  Widget _buildUnifiedQueue() {
    return StreamBuilder<List<OrderModel>>(
      stream: _firestoreService.getPendingOrders(),
      builder: (context, ordersSnapshot) {
        return StreamBuilder<List<ReservationModel>>(
          stream: _firestoreService.getPendingReservations(),
          builder: (context, reservationsSnapshot) {
            if (ordersSnapshot.connectionState == ConnectionState.waiting ||
                reservationsSnapshot.connectionState ==
                    ConnectionState.waiting) {
              return const LoadingIndicator(message: 'Cargando...');
            }

            final orders = ordersSnapshot.data ?? [];
            final reservations = reservationsSnapshot.data ?? [];

            // Filter based on selection
            final filteredOrders = _filter == 'reservations'
                ? <OrderModel>[]
                : orders;
            final filteredReservations = _filter == 'orders'
                ? <ReservationModel>[]
                : reservations;

            if (filteredOrders.isEmpty && filteredReservations.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay pedidos pendientes',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Orders
                ...filteredOrders.map(
                  (order) => _OrderCard(
                    order: order,
                    firestoreService: _firestoreService,
                  ),
                ),

                // Reservations
                ...filteredReservations.map(
                  (reservation) => _ReservationCard(
                    reservation: reservation,
                    firestoreService: _firestoreService,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final FirestoreService firestoreService;

  const _OrderCard({required this.order, required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(AppColors.secondaryColor).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(AppColors.secondaryColor),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_bag,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido - ${order.type == OrderType.takeaway ? "Para Llevar" : "Comer Aquí"}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('HH:mm').format(order.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              order.userName,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ...order.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('• ${item.quantity}x ${item.dishName}'),
              ),
            ),
            if (order.specialInstructions != null) ...[
              const SizedBox(height: 8),
              Text(
                'Nota: ${order.specialInstructions}',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Color(AppColors.textSecondary),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      String newStatus;
                      if (order.status == OrderStatus.pending) {
                        newStatus = OrderStatus.preparing;
                      } else if (order.status == OrderStatus.preparing) {
                        newStatus = OrderStatus.ready;
                      } else {
                        newStatus = OrderStatus.completed;
                      }

                      await firestoreService.updateOrderStatus(
                        order.id,
                        newStatus,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getStatusColor(order.status),
                    ),
                    child: Text(_getStatusText(order.status)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.blue;
      case OrderStatus.preparing:
        return const Color(AppColors.warningColor);
      case OrderStatus.ready:
        return const Color(AppColors.successColor);
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Iniciar Preparación';
      case OrderStatus.preparing:
        return 'Marcar Listo';
      case OrderStatus.ready:
        return 'Completar Pedido';
      default:
        return 'Completado';
    }
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final FirestoreService firestoreService;

  const _ReservationCard({
    required this.reservation,
    required this.firestoreService,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(AppColors.accentColor).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(AppColors.accentColor),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.event_seat,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reserva',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM HH:mm').format(reservation.dateTime),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              reservation.userName,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Text('${reservation.numberOfPeople} personas'),
            if (reservation.specialRequests != null) ...[
              const SizedBox(height: 8),
              Text(
                'Solicitud: ${reservation.specialRequests}',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Color(AppColors.textSecondary),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await firestoreService.updateReservationStatus(
                        reservation.id,
                        reservation.status == ReservationStatus.pending
                            ? ReservationStatus.confirmed
                            : ReservationStatus.seated,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          reservation.status == ReservationStatus.pending
                          ? Colors.blue
                          : const Color(AppColors.successColor),
                    ),
                    child: Text(
                      reservation.status == ReservationStatus.pending
                          ? 'Confirmar'
                          : 'Marcar Sentado',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
