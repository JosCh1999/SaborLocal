import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/reservation_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/loading_indicator.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _numberOfPeopleController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  DateTime? _selectedDateTime;
  bool _isLoading = false;
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = _authService.currentUser;
    if (user != null) {
      final userData = await _authService.getUserData(user.uid);
      if (userData != null && mounted) {
        _nameController.text = userData.name;
        _phoneController.text = userData.phone;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _numberOfPeopleController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null || !mounted) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _createReservation() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor seleccione fecha y hora'),
          backgroundColor: Color(AppColors.warningColor),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw 'Usuario no autenticado';

      final reservation = ReservationModel(
        id: const Uuid().v4(),
        userId: user.uid,
        userName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        numberOfPeople: int.parse(_numberOfPeopleController.text),
        dateTime: _selectedDateTime!,
        status: ReservationStatus.pending,
        specialRequests: _specialRequestsController.text.trim().isNotEmpty
            ? _specialRequestsController.text.trim()
            : null,
      );

      await _firestoreService.createReservation(reservation);

      if (!mounted) return;

      // Reset form
      _formKey.currentState!.reset();
      _numberOfPeopleController.clear();
      _specialRequestsController.clear();
      setState(() {
        _selectedDateTime = null;
        _showForm = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva creada exitosamente'),
          backgroundColor: Color(AppColors.successColor),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear reserva: $e'),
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
    final user = _authService.currentUser;
    if (user == null) {
      return const Center(child: Text('Usuario no autenticado'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mis Reservas',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => _showForm = !_showForm);
                },
                icon: Icon(_showForm ? Icons.close : Icons.add),
                label: Text(_showForm ? 'Cancelar' : 'Nueva'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // New Reservation Form
          if (_showForm) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nueva Reserva',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name
                      TextFormField(
                        controller: _nameController,
                        validator: Validators.validateName,
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                          prefixIcon: Icon(Icons.phone),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Number of People
                      TextFormField(
                        controller: _numberOfPeopleController,
                        keyboardType: TextInputType.number,
                        validator: (value) => Validators.validatePositiveNumber(
                          value,
                          'Número de personas',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Número de Personas',
                          prefixIcon: Icon(Icons.people),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date and Time
                      InkWell(
                        onTap: _selectDateTime,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Color(AppColors.primaryColor),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _selectedDateTime == null
                                    ? 'Seleccionar fecha y hora'
                                    : DateFormat(
                                        'dd/MM/yyyy HH:mm',
                                      ).format(_selectedDateTime!),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _selectedDateTime == null
                                      ? const Color(AppColors.textSecondary)
                                      : const Color(AppColors.textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Special Requests
                      TextFormField(
                        controller: _specialRequestsController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Solicitudes Especiales (Opcional)',
                          hintText:
                              'Ej: Mesa junto a la ventana, silla para bebé, etc.',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      CustomButton(
                        text: 'Crear Reserva',
                        onPressed: _createReservation,
                        isLoading: _isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Reservations List
          const Text(
            'Historial',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 12),

          StreamBuilder<List<ReservationModel>>(
            stream: _firestoreService.getUserReservations(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingIndicator(message: 'Cargando reservas...');
              }

              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_seat,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes reservas',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final reservation = snapshot.data![index];
                  return _ReservationCard(reservation: reservation);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;

  const _ReservationCard({required this.reservation});

  Color _getStatusColor() {
    switch (reservation.status) {
      case ReservationStatus.pending:
        return const Color(AppColors.warningColor);
      case ReservationStatus.confirmed:
        return Colors.blue;
      case ReservationStatus.seated:
        return const Color(AppColors.successColor);
      case ReservationStatus.completed:
        return Colors.green.shade700;
      case ReservationStatus.cancelled:
        return const Color(AppColors.errorColor);
      default:
        return Colors.grey;
    }
  }

  String _getStatusText() {
    switch (reservation.status) {
      case ReservationStatus.pending:
        return 'Pendiente';
      case ReservationStatus.confirmed:
        return 'Confirmada';
      case ReservationStatus.seated:
        return 'En Mesa';
      case ReservationStatus.completed:
        return 'Completada';
      case ReservationStatus.cancelled:
        return 'Cancelada';
      default:
        return reservation.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(reservation.dateTime),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.people,
                  size: 16,
                  color: Color(AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
                Text(
                  '${reservation.numberOfPeople} personas',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            if (reservation.tableNumber != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.table_bar,
                    size: 16,
                    color: Color(AppColors.textSecondary),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Mesa ${reservation.tableNumber}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
            if (reservation.specialRequests != null) ...[
              const SizedBox(height: 8),
              Text(
                'Solicitudes: ${reservation.specialRequests}',
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Color(AppColors.textSecondary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
