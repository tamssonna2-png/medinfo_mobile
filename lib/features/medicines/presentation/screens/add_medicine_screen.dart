import 'package:flutter/material.dart';
import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';
import 'package:medinfo/features/medicines/domain/usecases/add_medicine_usecase.dart';

class AddMedicineScreen extends StatefulWidget {
  final AddMedicineUseCase addMedicineUseCase;

  const AddMedicineScreen({
    super.key,
    required this.addMedicineUseCase,
  });

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _dciController = TextEditingController();
  final _dosageController = TextEditingController();
  final _formeController = TextEditingController();
  final _posologieController = TextEditingController();
  final _effetsController = TextEditingController();
  final _contreIndicationsController = TextEditingController();
  final _interactionsController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nomController.dispose();
    _dciController.dispose();
    _dosageController.dispose();
    _formeController.dispose();
    _posologieController.dispose();
    _effetsController.dispose();
    _contreIndicationsController.dispose();
    _interactionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await widget.addMedicineUseCase(
      nom: _nomController.text,
      dci: _dciController.text,
      dosage: _dosageController.text,
      forme: _formeController.text,
      posologie: _posologieController.text,
      effetsSecondaires: _effetsController.text,
      contreIndications: _contreIndicationsController.text,
      interactions: _interactionsController.text,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (result.failure != null) {
      setState(() {
        _errorMessage = result.failure!.message;
      });
      return;
    }

    final MedicineEntity? created = result.medicine;
    if (created != null) {
      Navigator.of(context).pop(created);
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un médicament')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                controller: _nomController,
                label: 'Nom commercial *',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nom requis.' : null,
              ),
              _field(controller: _dciController, label: 'DCI'),
              _field(controller: _dosageController, label: 'Dosage (ex: 500 mg)'),
              _field(controller: _formeController, label: 'Forme (ex: Comprimé)'),
              _field(
                controller: _posologieController,
                label: 'Posologie *',
                maxLines: 3,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Posologie requise.' : null,
              ),
              _field(
                controller: _effetsController,
                label: 'Effets secondaires',
                maxLines: 2,
              ),
              _field(
                controller: _contreIndicationsController,
                label: 'Contre-indications',
                maxLines: 2,
              ),
              _field(
                controller: _interactionsController,
                label: 'Interactions',
                maxLines: 2,
              ),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Enregistrer le médicament'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}