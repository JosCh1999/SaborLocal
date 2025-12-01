import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/promotion_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/loading_indicator.dart';
import 'promotion_form_screen.dart';

// HU-E1: Admin CRUD for promotions
class PromotionManagementScreen extends StatelessWidget {
  const PromotionManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Promociones')),
      body: StreamBuilder<List<PromotionModel>>(
        stream: firestoreService.getAllPromotions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(message: 'Cargando promociones...');
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay promociones registradas'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final promotion = snapshot.data![index];
              return _PromotionCard(
                promotion: promotion,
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
            MaterialPageRoute(builder: (_) => const PromotionFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Promoción'),
      ),
    );
  }
}

class _PromotionCard extends StatelessWidget {
  final PromotionModel promotion;
  final FirestoreService firestoreService;

  const _PromotionCard({
    required this.promotion,
    required this.firestoreService,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final isActive = promotion.isValid;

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
                        promotion.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${promotion.discountPercent.toInt()}% de descuento',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(AppColors.primaryColor),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(AppColors.successColor).withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive ? 'Activa' : 'Inactiva',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? const Color(AppColors.successColor)
                          : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              promotion.description,
              style: const TextStyle(
                fontSize: 14,
                color: Color(AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Color(AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
                Text(
                  '${dateFormat.format(promotion.startDate)} - ${dateFormat.format(promotion.endDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await firestoreService.updatePromotion(promotion.id, {
                        'isActive': !promotion.isActive,
                      });
                    },
                    icon: Icon(
                      promotion.isActive ? Icons.pause : Icons.play_arrow,
                      size: 18,
                    ),
                    label: Text(
                      promotion.isActive ? 'Desactivar' : 'Activar',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: promotion.isActive
                          ? Colors.orange
                          : const Color(AppColors.successColor),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            PromotionFormScreen(promotion: promotion),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  color: const Color(AppColors.primaryColor),
                ),
                IconButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirmar'),
                        content: Text('¿Eliminar "${promotion.title}"?'),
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
                      await firestoreService.deletePromotion(promotion.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Promoción eliminada')),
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
