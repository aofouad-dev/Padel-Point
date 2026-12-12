import 'package:flutter/material.dart';

import '../models/court.dart';
import '../services/database_helper.dart';
import '../widgets/confirm_dialog.dart';

// Admin form to add a new court or edit an existing one
class CourtFormScreen extends StatefulWidget {
  final Court? court; // null = add, not null = edit

  const CourtFormScreen({super.key, this.court});

  @override
  State<CourtFormScreen> createState() => _CourtFormScreenState();
}

class _CourtFormScreenState extends State<CourtFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _priceController = TextEditingController();

  bool get _isEditing => widget.court != null;

  @override
  void initState() {
    super.initState();
    // When editing, fill the form with the court's values
    if (_isEditing) {
      _nameController.text = widget.court!.name;
      _cityController.text = widget.court!.city;
      _districtController.text = widget.court!.district;
      _priceController.text = widget.court!.pricePerHour.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // Shared rule for text fields that must not be empty
  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the $fieldName';
    }
    return null;
  }

  // true while the court is being saved (disables the button)
  bool _isSaving = false;

  Future<void> _saveCourt() async {
    if (!_formKey.currentState!.validate()) return;

    final court = Court(
      id: widget.court?.id,
      name: _nameController.text.trim(),
      city: _cityController.text.trim(),
      district: _districtController.text.trim(),
      pricePerHour: double.parse(_priceController.text.trim()),
    );

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await DatabaseHelper.instance.updateCourt(court);
      } else {
        await DatabaseHelper.instance.insertCourt(court);
      }
      if (!mounted) return;

      showMessage(context, _isEditing ? 'Court updated' : 'Court added');
      Navigator.pop(context, true); // true tells the list to refresh
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not save the court, please try again',
          isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Court' : 'Add Court')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Court name',
                  prefixIcon: Icon(Icons.sports_tennis),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the court name';
                  }
                  if (value.trim().length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) => _requiredValidator(value, 'city'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _districtController,
                decoration: const InputDecoration(
                  labelText: 'District',
                  prefixIcon: Icon(Icons.place),
                ),
                validator: (value) => _requiredValidator(value, 'district'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price per hour (EGP)',
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the price';
                  }
                  final price = double.tryParse(value.trim());
                  if (price == null) return 'Price must be a number';
                  if (price <= 0) return 'Price must be more than 0';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveCourt,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Add Court'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
