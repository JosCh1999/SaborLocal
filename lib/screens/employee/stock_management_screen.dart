import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ingredient_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/common/loading_indicator.dart';
import '../auth/login_screen.dart';
import 'ingredient_form_screen.dart';

// HU-E3: Employee - Register ingredient availability
class StockManagementScreen extends StatelessWidget {
  const StockManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();
    final AuthService authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Inventario'),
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
                await authService.signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<IngredientModel>>(
        stream: firestoreService.getIngredients(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(message: 'Cargando inventario...');
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay ingredientes registrados'));
          }

          // Separate low stock items
          final lowStockItems = snapshot.data!
              .where((i) => i.isLowStock)
              .toList();
          final normalStockItems = snapshot.data!
              .where((i) => !i.isLowStock)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (lowStockItems.isNotEmpty) ...[
                const Text(
                  'Stock Bajo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(AppColors.errorColor),
                  ),
                ),
                const SizedBox(height: 12),
                ...lowStockItems.map(
                  (ingredient) => _IngredientCard(
                    ingredient: ingredient,
                    firestoreService: firestoreService,
                    authService: authService,
                  ),
                ),
                const SizedBox(height: 24),
              ],
              const Text(
                'Todos los Ingredientes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              ...normalStockItems.map(
                (ingredient) => _IngredientCard(
                  ingredient: ingredient,
                  firestoreService: firestoreService,
                  authService: authService,
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const IngredientFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}

class _IngredientCard extends StatelessWidget {
  final IngredientModel ingredient;
  final FirestoreService firestoreService;
  final AuthService authService;

  const _IngredientCard({
    required this.ingredient,
    required this.firestoreService,
    required this.authService,
  });

  Color _getStockColor() {
    if (ingredient.currentStock <= 0) return const Color(AppColors.errorColor);
    if (ingredient.isLowStock) return const Color(AppColors.warningColor);
    return const Color(AppColors.successColor);
  }

  void _showUpdateDialog(BuildContext context) {
    final controller = TextEditingController(
      text: ingredient.currentStock.toString(),
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Actualizar ${ingredient.name}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validateNumber(value, 'Stock'),
                decoration: InputDecoration(
                  labelText: 'Cantidad (${ingredient.unit})',
                  prefixIcon: const Icon(Icons.inventory),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Stock mínimo: ${ingredient.minimumStock} ${ingredient.unit}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final newStock = double.parse(controller.text);
              final user = authService.currentUser;

              if (user != null) {
                await firestoreService.updateIngredientStock(
                  ingredientId: ingredient.id,
                  newStock: newStock,
                  updatedBy: user.uid,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Stock actualizado')),
                  );
                }
              }
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _getStockColor().withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.inventory_2, color: _getStockColor()),
        ),
        title: Text(
          ingredient.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Stock: ${ingredient.currentStock} ${ingredient.unit}',
              style: TextStyle(
                color: _getStockColor(),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Mínimo: ${ingredient.minimumStock} ${ingredient.unit}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Actualizado: ${dateFormat.format(ingredient.lastUpdated)}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(AppColors.textSecondary),
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          color: const Color(AppColors.primaryColor),
          onPressed: () => _showUpdateDialog(context),
        ),
        isThreeLine: true,
      ),
    );
  }
}
