import 'package:flutter/material.dart';
import '../../models/dish_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/common/custom_button.dart';

class DishFormScreen extends StatefulWidget {
  final DishModel? dish;

  const DishFormScreen({super.key, this.dish});

  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  bool _isLoading = false;

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _categoryController;
  late TextEditingController _originController;
  late TextEditingController _imageUrlController;
  late TextEditingController _ingredientsController; // Comma separated

  bool _isAvailable = true;
  bool _isDailySpecial = false;

  final List<String> _categories = [
    'Entrada',
    'Plato Fuerte',
    'Bebida',
    'Postre',
    'Acompañamiento',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dish?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.dish?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.dish?.price.toString() ?? '',
    );
    _categoryController = TextEditingController(
      text: widget.dish?.category ?? _categories[0],
    );
    _originController = TextEditingController(text: widget.dish?.origin ?? '');
    _imageUrlController = TextEditingController(
      text: widget.dish?.imageUrl ?? '',
    );
    _ingredientsController = TextEditingController(
      text: widget.dish?.ingredients.join(', ') ?? '',
    );

    _isAvailable = widget.dish?.isAvailable ?? true;
    _isDailySpecial = widget.dish?.isDailySpecial ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _originController.dispose();
    _imageUrlController.dispose();
    _ingredientsController.dispose();
    super.dispose();
  }

  Future<void> _saveDish() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final ingredients = _ingredientsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final dishData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'category': _categoryController.text.trim(),
        'origin': _originController.text.trim(),
        'imageUrl': _imageUrlController.text.trim(),
        'ingredients': ingredients,
        'isAvailable': _isAvailable,
        'isDailySpecial': _isDailySpecial,
        'nutritionalInfo': widget.dish?.nutritionalInfo, // Preserve if exists
      };

      if (widget.dish == null) {
        // Create new
        await _firestoreService.addDish(
          DishModel(
            id: '', // Will be ignored by addDish/toMap usually, or generated
            name: dishData['name'] as String,
            description: dishData['description'] as String,
            price: dishData['price'] as double,
            category: dishData['category'] as String,
            ingredients: ingredients,
            origin: dishData['origin'] as String,
            imageUrl: dishData['imageUrl'] as String,
            isAvailable: _isAvailable,
            isDailySpecial: _isDailySpecial,
          ),
        );
      } else {
        // Update existing
        await _firestoreService.updateDish(widget.dish!.id, dishData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plato guardado exitosamente')),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dish == null ? 'Nuevo Plato' : 'Editar Plato'),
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
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Plato',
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
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            decoration: const InputDecoration(
                              labelText: 'Precio',
                              prefixText: '\$ ',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v!.isEmpty) return 'Requerido';
                              if (double.tryParse(v) == null) return 'Inválido';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value:
                                _categories.contains(_categoryController.text)
                                ? _categoryController.text
                                : _categories[0],
                            decoration: const InputDecoration(
                              labelText: 'Categoría',
                            ),
                            items: _categories.map((c) {
                              return DropdownMenuItem(value: c, child: Text(c));
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _categoryController.text = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _originController,
                      decoration: const InputDecoration(
                        labelText: 'Origen / Historia',
                      ),
                      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ingredientsController,
                      decoration: const InputDecoration(
                        labelText: 'Ingredientes (separados por coma)',
                        hintText: 'Ej: Arroz, Frijoles, Carne',
                      ),
                      validator: (v) => v!.isEmpty ? 'Campo requerido' : null,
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
                      title: const Text('Disponible'),
                      value: _isAvailable,
                      onChanged: (v) => setState(() => _isAvailable = v),
                    ),
                    SwitchListTile(
                      title: const Text('Plato del Día (Especial)'),
                      value: _isDailySpecial,
                      onChanged: (v) => setState(() => _isDailySpecial = v),
                    ),
                    const SizedBox(height: 32),
                    CustomButton(text: 'Guardar Plato', onPressed: _saveDish),
                  ],
                ),
              ),
            ),
    );
  }
}
