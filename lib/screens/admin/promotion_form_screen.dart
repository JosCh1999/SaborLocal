import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/promotion_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/custom_button.dart';

class PromotionFormScreen extends StatefulWidget {
  final PromotionModel? promotion;

  const PromotionFormScreen({super.key, this.promotion});

  @override
  State<PromotionFormScreen> createState() => _PromotionFormScreenState();
}

class _PromotionFormScreenState extends State<PromotionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  bool _isLoading = false;

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _discountController;
  late TextEditingController _imageUrlController;

  late DateTime _startDate;
  late DateTime _endDate;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.promotion?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.promotion?.description ?? '',
    );
    _discountController = TextEditingController(
      text: widget.promotion?.discountPercent.toString() ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.promotion?.imageUrl ?? '',
    );

    _startDate = widget.promotion?.startDate ?? DateTime.now();
    _endDate =
        widget.promotion?.endDate ??
        DateTime.now().add(const Duration(days: 7));
    _isActive = widget.promotion?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _discountController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _savePromotion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final promotionData = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'discountPercent': double.parse(_discountController.text.trim()),
        'imageUrl': _imageUrlController.text.trim(),
        'startDate': _startDate,
        'endDate': _endDate,
        'isActive': _isActive,
        'applicableDishes':
            widget.promotion?.applicableDishes ?? [], // Keep existing or empty
      };

      if (widget.promotion == null) {
        // Create new
        await _firestoreService.addPromotion(
          PromotionModel(
            id: '',
            title: promotionData['title'] as String,
            description: promotionData['description'] as String,
            discountPercent: promotionData['discountPercent'] as double,
            applicableDishes: promotionData['applicableDishes'] as List<String>,
            startDate: promotionData['startDate'] as DateTime,
            endDate: promotionData['endDate'] as DateTime,
            imageUrl: promotionData['imageUrl'] as String,
            isActive: promotionData['isActive'] as bool,
          ),
        );
      } else {
        // Update existing
        await _firestoreService.updatePromotion(
          widget.promotion!.id,
          promotionData,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promoción guardada exitosamente')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: const Color(AppColors.errorColor),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.promotion == null ? 'Nueva Promoción' : 'Editar Promoción',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Título de la Promoción',
                      ),
                      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                      ),
                      maxLines: 3,
                      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _discountController,
                      decoration: const InputDecoration(
                        labelText: 'Porcentaje de Descuento',
                        suffixText: '%',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v!.isEmpty) return 'Requerido';
                        final n = double.tryParse(v);
                        if (n == null || n < 0 || n > 100)
                          return 'Inválido (0-100)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Fecha Inicio',
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(dateFormat.format(_startDate)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Fecha Fin',
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(dateFormat.format(_endDate)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        labelText: 'URL de Imagen',
                        hintText: 'https://...',
                      ),
                    ),
                    const SizedBox(height: 24),
                    SwitchListTile(
                      title: const Text('Promoción Activa'),
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: 'Guardar Promoción',
                      onPressed: _savePromotion,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
