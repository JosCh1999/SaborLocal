import 'package:flutter/material.dart';
import '../../models/dish_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/loading_indicator.dart';
import 'dish_form_screen.dart';

// HU-E1: Admin CRUD for dishes
class DishManagementScreen extends StatelessWidget {
  const DishManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Platos')),
      body: StreamBuilder<List<DishModel>>(
        stream: firestoreService.getDishes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(message: 'Cargando platos...');
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay platos registrados'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final dish = snapshot.data![index];
              return _DishManagementCard(
                dish: dish,
                firestoreService: firestoreService,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DishFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Agregar Plato'),
      ),
    );
  }
}

class _DishManagementCard extends StatelessWidget {
  final DishModel dish;
  final FirestoreService firestoreService;

  const _DishManagementCard({
    required this.dish,
    required this.firestoreService,
  });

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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dish.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dish.category,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${dish.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(AppColors.primaryColor),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    // Toggle Availability
                    Switch(
                      value: dish.isAvailable,
                      onChanged: (value) async {
                        await firestoreService.updateDish(dish.id, {
                          'isAvailable': value,
                        });
                      },
                      activeColor: const Color(AppColors.successColor),
                    ),
                    Text(
                      dish.isAvailable ? 'Disponible' : 'No disponible',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Toggle Daily Special
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await firestoreService.updateDish(dish.id, {
                        'isDailySpecial': !dish.isDailySpecial,
                      });
                    },
                    icon: Icon(
                      dish.isDailySpecial ? Icons.star : Icons.star_border,
                      size: 18,
                    ),
                    label: Text(
                      dish.isDailySpecial ? 'Es Especial' : 'Marcar Especial',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dish.isDailySpecial
                          ? const Color(AppColors.secondaryColor)
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Edit Button
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DishFormScreen(dish: dish),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  color: const Color(AppColors.primaryColor),
                ),
                // Delete Button
                IconButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirmar'),
                        content: Text('¿Eliminar "${dish.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Eliminar'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      await firestoreService.deleteDish(dish.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Plato eliminado')),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete),
                  color: const Color(AppColors.errorColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
