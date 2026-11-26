import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medinfo/features/ai_assistant/domain/entities/ai_response_entity.dart';
import 'package:medinfo/features/ai_assistant/domain/usecases/ask_ai_assistant_usecase.dart';
import 'package:medinfo/features/ai_assistant/presentation/widgets/ai_response_card.dart';

class AiAssistantScreen extends StatefulWidget {
  final AskAiAssistantUseCase askAiAssistantUseCase;
  final Uint8List? initialImageBytes;
  final String? initialMimeType;

  const AiAssistantScreen({
    super.key,
    required this.askAiAssistantUseCase,
    this.initialImageBytes,
    this.initialMimeType,
  });

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _medicamentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedImageBytes;
  String? _selectedMimeType;
  bool _isLoading = false;
  String? _errorMessage;
  AiResponseEntity? _response;

  @override
  void initState() {
    super.initState();
    _selectedImageBytes = widget.initialImageBytes;
    _selectedMimeType = widget.initialMimeType;
  }

  @override
  void dispose() {
    _questionController.dispose();
    _medicamentController.dispose();
    super.dispose();
  }

  String _guessMimeType(String? pathOrName) {
    final lower = (pathOrName ?? '').toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() {
        _selectedImageBytes = bytes;
        _selectedMimeType = file.mimeType ?? _guessMimeType(file.name);
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "Impossible d'accéder à la galerie ou à la caméra.";
      });
    }
  }

  Future<void> _submit() async {
    final hasQuestion = _questionController.text.trim().isNotEmpty;
    final hasImage =
        _selectedImageBytes != null && _selectedImageBytes!.isNotEmpty;

    if (!hasQuestion && !hasImage) {
      setState(() {
        _errorMessage = 'Saisissez une question ou ajoutez une image.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await widget.askAiAssistantUseCase(
      question: _questionController.text,
      medicament: _medicamentController.text,
      imageBytes: _selectedImageBytes,
      mimeType: _selectedMimeType,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.failure != null) {
        _errorMessage = result.failure!.message;
        _response = null;
      } else {
        _response = result.response;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assistant IA MEDINFO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _medicamentController,
                decoration: InputDecoration(
                  labelText: 'Médicament ciblé (optionnel)',
                  hintText: 'Ex: Doliprane, Amoxicilline...',
                  prefixIcon: const Icon(Icons.medication_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _questionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Votre question (optionnelle si image fournie)',
                  hintText:
                      'Ex: Identifie cette boîte et donne sa posologie.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galerie'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Photo'),
                    ),
                  ),
                ],
              ),
              if (_selectedImageBytes != null) ...[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    _selectedImageBytes!,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedImageBytes = null;
                        _selectedMimeType = null;
                      });
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text("Retirer l'image"),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isLoading ? null : _submit,
                icon: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.smart_toy_outlined),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    _isLoading ? 'Analyse en cours...' : "Demander à l'IA",
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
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
              if (_response != null) ...[
                const SizedBox(height: 20),
                AiResponseCard(response: _response!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}